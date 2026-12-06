import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/bounded_account_cache.dart';
import 'package:mygame_p2e/core/storage/account_json_store.dart';
import 'package:mygame_p2e/core/storage/file_json_store.dart';
import 'package:mygame_p2e/core/storage/json_store.dart';
import 'package:mygame_p2e/shared/platform/managed_cache.dart';

// Files are real. Only large budget-test sizes and their age are simulated.
final class _LargeFileFixture implements MeasuredJsonStore {
  _LargeFileFixture(this.disk);
  final MeasuredJsonStore disk;
  final sizes = <String, JsonFileInfo>{};

  @override
  Future<String?> read(String key) => disk.read(key);

  @override
  Future<void> write(String key, String value) => disk.write(key, value);

  @override
  Future<void> delete(String key) => disk.delete(key);

  @override
  Future<List<String>> keys() => disk.keys();

  @override
  Future<bool> deleteIfUnchanged(String key, String expected) =>
      disk.deleteIfUnchanged(key, expected);

  @override
  Future<JsonFileInfo?> fileInfo(String key) async {
    final info = await disk.fileInfo(key);
    return info == null ? null : sizes[key] ?? info;
  }

  @override
  Future<bool> deleteIfFileUnchanged(String key, JsonFileInfo expected) async {
    if ((await fileInfo(key)) != expected) return false;
    await disk.delete(key);
    return true;
  }
}

void main() {
  late FileJsonStore disk;

  setUp(() async {
    final dir = await Directory.systemTemp.createTemp('p2e-bounded-cache-');
    addTearDown(() => dir.delete(recursive: true));
    disk = FileJsonStore(Future.value(dir));
  });

  test('file metadata measures the published UTF-8 bytes and rejects an outdated stamp', () async {
    await disk.write('entry', 'é');
    final first = (await disk.fileInfo('entry'))!;
    expect(first.bytes, 2);
    await disk.write('entry', 'new');
    expect(await disk.deleteIfFileUnchanged('entry', first), isFalse);
    expect(await disk.read('entry'), 'new');
    expect(
      await disk.deleteIfFileUnchanged(
        'entry',
        (await disk.fileInfo('entry'))!,
      ),
      isTrue,
    );
  });

  test('Save trims oldest registered files and stores the preference only for that account', () async {
    final fixture = _LargeFileFixture(disk);
    final first = MeasuredAccountJsonStore(fixture, 'player-a');
    final second = MeasuredAccountJsonStore(fixture, 'player-b');
    await first.write('game/en/older__release', 'old game details');
    await first.write(cachedAvatarKey, 'recent photo');
    await first.write('wallet/history', 'keep Wallet');
    await second.write('game/en/another', 'keep another account');
    for (final key in await disk.keys()) {
      final canonical = key.replaceFirst('/older/release', '/older__release');
      fixture.sizes[canonical] = (
        bytes: 400000000,
        modified: DateTime.utc(
          2026,
          12,
          key.endsWith('/older/release') ? 1 : 2,
        ),
      );
    }
    final cache = BoundedAccountCache(first, current: () => true);
    expect(await cache.readLimit(), CacheSizeLimit.gigabyte);
    await cache.saveLimit(CacheSizeLimit.halfGigabyte);
    expect(await first.read('game/en/older__release'), isNull);
    expect(await first.read(cachedAvatarKey), 'recent photo');
    expect(await first.read('wallet/history'), 'keep Wallet');
    expect(await second.read('game/en/another'), 'keep another account');
    expect(
      await BoundedAccountCache(first, current: () => true).readLimit(),
      CacheSizeLimit.halfGigabyte,
    );
    expect(
      await BoundedAccountCache(second, current: () => true).readLimit(),
      CacheSizeLimit.gigabyte,
    );
  });

  test(
    'concurrent admission serializes cache writes and protects a replacement',
    () async {
      final fixture = _LargeFileFixture(disk);
      final store = MeasuredAccountJsonStore(fixture, 'player');
      final cache = BoundedAccountCache(store, current: () => true);
      await cache.saveLimit(CacheSizeLimit.halfGigabyte);
      await store.write('game/en/large', 'old');
      final key = (await disk.keys()).singleWhere(
        (key) => key.endsWith('/large'),
      );
      fixture.sizes[key] = (
        bytes: 499999998,
        modified: DateTime.utc(2026, 12, 1),
      );
      await Future.wait([
        cache.write('game/en/large', 'new'),
        cache.write(cachedInviteKey, 'a'),
        cache.write('game/en/other', 'b'),
      ]);
      expect(await cache.read('game/en/large'), 'new');
      expect(await cache.read(cachedInviteKey), 'a');
      expect(await cache.read('game/en/other'), 'b');
      await cache.write('game/en/last', 'additional bytes');
      expect(await cache.read('game/en/large'), isNull);
      expect(await cache.read(cachedInviteKey), 'a');
      expect(await cache.read('game/en/other'), 'b');
    },
  );
}
