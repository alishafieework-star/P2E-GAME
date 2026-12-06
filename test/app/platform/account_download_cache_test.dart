import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/account_download_cache.dart';
import 'package:mygame_p2e/app/platform/android_game_installer.dart';
import 'package:mygame_p2e/app/platform/composite_managed_cache.dart';
import 'package:mygame_p2e/core/storage/account_json_store.dart';
import 'package:mygame_p2e/core/storage/file_json_store.dart';
import 'package:mygame_p2e/core/time/clock.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/shared/platform/managed_cache.dart';

class _LiveHttp extends HttpOverrides {}

class _FixedClock implements Clock {
  _FixedClock(this.value);
  final DateTime value;

  @override
  DateTime now() => value;
}

void main() {
  late Directory root;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('p2e-download-owner-');
  });
  tearDown(() => root.delete(recursive: true));

  test(
    'legacy cleanup recognizes only the old app-private archive layout',
    () async {
      final legacy = await Directory('${root.path}/mygame-apk-ABCDEF').create();
      final empty = await Directory('${root.path}/mygame-apk-BCDEFG').create();
      await File('${legacy.path}/game.apk').writeAsBytes([1, 2, 3]);
      final unknown = await Directory('${root.path}/mygame-apk-CDEFGH')
          .create();
      final settings = await File('${unknown.path}/settings.json')
          .writeAsString('protected');
      final unrelated = await Directory('${root.path}/mygame-apk-owner')
          .create();
      final archive = await File('${unrelated.path}/game.apk')
          .writeAsBytes([4]);
      await AccountDownloadCache.removeLegacyArchives(root);
      expect(await legacy.exists(), isFalse);
      expect(await empty.exists(), isFalse);
      expect(await settings.readAsString(), 'protected');
      expect(await archive.readAsBytes(), [4]);
    },
  );

  test('active archive is measured and protected; completed operation discards its lease', () async {
    final cache = AccountDownloadCache(() async => root, current: () => true);
    final file = await cache.createArchive();
    await file.writeAsBytes([1, 2, 3]);
    expect((await cache.measure()).measuredBytes, 3);
    final replacementOwner = AccountDownloadCache(
      () async => root,
      current: () => true,
    );
    await replacementOwner.discard(file.path);
    expect(await file.exists(), isTrue);
    final partial = await replacementOwner.clear({
      ManagedCacheCategory.gamesData,
    });
    expect(partial.complete, isFalse);
    expect(partial.deletedBytes, 0);
    expect(await file.exists(), isTrue);
    await cache.discard(file.path);
    expect(await file.exists(), isFalse);
    expect((await cache.measure()).measuredBytes, 0);
  });

  test('restart cleanup removes only owned orphan files and preserves unrelated data', () async {
    final abandoned = await Directory('${root.path}/transfer-before-crash')
        .create();
    final archive = File('${abandoned.path}/game.apk');
    await archive.writeAsBytes(List.filled(127, 5));
    final protected = await File('${root.path}/session-token')
        .writeAsString('essential');
    final savedGame = await Directory('${root.path}/game-saves').create();
    await File('${savedGame.path}/game.apk').writeAsString('protected save');
    final other = await Directory('${root.path}/other-account').create();
    final otherArchive = await File('${other.path}/game.apk')
        .writeAsString('other archive');
    final reopened = AccountDownloadCache(
      () async => root,
      current: () => true,
    );
    final result = await reopened.clear({ManagedCacheCategory.gamesData});
    expect(result.deletedFiles, 1);
    expect(result.deletedBytes, 127);
    expect(result.after.measuredBytes, 0);
    expect(await archive.exists(), isFalse);
    expect(await protected.readAsString(), 'essential');
    expect(await otherArchive.readAsString(), 'other archive');
    expect(
      await File('${savedGame.path}/game.apk').readAsString(),
      'protected save',
    );
  });

  test('account retirement rejects scans and cleanup while its active lease can finish', () async {
    var current = true;
    final cache = AccountDownloadCache(
      () async => root,
      current: () => current,
    );
    final file = await cache.createArchive();
    await file.writeAsBytes([9]);
    current = false;
    await expectLater(cache.measure(), throwsStateError);
    await expectLater(
      cache.clear({ManagedCacheCategory.gamesData}),
      throwsStateError,
    );
    expect(await file.exists(), isTrue);
    await cache.discard(file.path);
    expect(await file.exists(), isFalse);
  });

  test(
    'retention persists per account and prunes expired orphans only',
    () async {
      final now = DateTime.utc(2026, 12, 5, 12);
      final cutoff = now.subtract(const Duration(days: 7));
      final prefs = FileJsonStore(
        Future.value(Directory('${root.path}/preferences')),
      );
      AccountDownloadCache owner(String id) => AccountDownloadCache(
        () async => Directory('${root.path}/$id'),
        current: () => true,
        retentionStore: AccountJsonStore(prefs, id),
        clock: _FixedClock(now),
      );

      Future<File> archive(
        String account,
        String name,
        DateTime modified,
      ) async {
        final file = File('${root.path}/$account/transfer-$name/game.apk');
        await file.create(recursive: true);
        await file.writeAsBytes([1]);
        await file.setLastModified(modified);
        return file;
      }

      final first = owner('first');
      final expired = await archive('first', 'expired', cutoff);
      final recent = await archive(
        'first',
        'recent',
        cutoff.add(const Duration(minutes: 1)),
      );
      final other = await archive('second', 'expired', cutoff);
      final active = await first.createArchive();
      await active.writeAsBytes([2, 3]);
      await active.setLastModified(cutoff);

      expect(await first.readRetention(), CacheRetention.never);
      expect((await first.measure()).measuredBytes, 4);
      await first.saveRetention(CacheRetention.week);
      expect(await owner('first').readRetention(), CacheRetention.week);
      expect(await owner('second').readRetention(), CacheRetention.never);
      expect(await expired.exists(), isFalse);
      expect(await recent.exists(), isTrue);
      expect(await other.exists(), isTrue);
      expect(await active.exists(), isTrue);

      final orphanAfterExit = await archive('first', 'after-exit', cutoff);
      expect((await owner('first').measure()).measuredBytes, 3);
      expect(await orphanAfterExit.exists(), isFalse);
      await first.discard(active.path);
    },
  );

  test(
    'actual HTTP downloader uses the registered owner until install cleanup',
    () async {
      final cache = AccountDownloadCache(() async => root, current: () => true);
      final installer = PlatformAndroidGameInstaller(downloadCache: cache);
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final bytes = List.generate(256, (index) => index);
      server.listen((request) async {
        request.response.add(bytes);
        await request.response.close();
      });
      final release = AndroidRelease(
        packageName: 'example.fixture',
        versionCode: 1,
        versionName: '1',
        minSdk: 26,
        targetSdk: 35,
        supportedAbis: [],
        fileSize: bytes.length,
        sha256: sha256.convert(bytes).toString(),
        signingCertDigest: 'a' * 64,
        downloadUrl: Uri.parse('http://127.0.0.1:${server.port}/game.apk'),
      );
      final path = await HttpOverrides.runWithHttpOverrides(
        () => installer.download(release),
        _LiveHttp(),
      );
      expect(await File(path).readAsBytes(), bytes);
      final combined = CompositeManagedCache({
        ManagedCacheCategory.gamesData: cache,
      });
      expect((await combined.measure()).measuredBytes, 256);
      expect(
        (await combined.clear({ManagedCacheCategory.gamesData})).complete,
        isFalse,
      );
      await installer.discardDownload(path);
      expect((await combined.measure()).measuredBytes, 0);
    },
  );
}
