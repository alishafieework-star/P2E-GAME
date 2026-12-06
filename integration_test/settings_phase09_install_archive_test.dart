import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/platform/account_download_cache.dart';
import 'package:mygame_p2e/app/platform/account_managed_cache.dart';
import 'package:mygame_p2e/app/platform/android_game_installer.dart';
import 'package:mygame_p2e/app/platform/game_details_store.dart';
import 'package:mygame_p2e/core/storage/memory_json_store.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_storage_controller.dart';
import 'package:mygame_p2e/shared/platform/managed_cache.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Storage cleanup protects a pending native APK install', (
    tester,
  ) async {
    const run = String.fromEnvironment('SETTINGS_INSTALL_ARCHIVE_RUN');
    const game = 'sifu';
    expect(run, matches(RegExp(r'^[a-f0-9]{32}$')));
    final support = await getApplicationSupportDirectory();
    final temporary = await getTemporaryDirectory();
    final legacyDirectory = await temporary.createTemp('mygame-apk-');
    await File('${legacyDirectory.path}/game.apk').writeAsBytes([1, 2, 3]);
    final unrelated = await temporary.createTemp('d350-unknown-');
    final preserved = await File('${unrelated.path}/game.apk')
        .writeAsBytes([4]);
    await retireLegacyDownloadArchives();
    expect(await legacyDirectory.exists(), isFalse);
    expect(await preserved.readAsBytes(), [4]);
    await preserved.delete();
    await unrelated.delete();
    final consentObserved = File('${support.path}/d350-$run-consent.ready');
    const account = 'install-archive-fixture-$run';
    final bytes = await rootBundle.load(
      'tool/fake_backend/fixtures/games/sifu.apk',
    );
    final fixture = jsonDecode(
      await rootBundle.loadString('tool/fake_backend/fixtures/games/sifu.json'),
    ) as Map;
    final spec = fixture['androidRelease'] as Map;
    final package = spec['packageName'] as String;
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      request.response.add(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      await request.response.close();
    });
    final release = AndroidRelease(
      packageName: package,
      versionCode: spec['versionCode'] as int,
      versionName: spec['versionName'] as String,
      minSdk: spec['minSdk'] as int,
      targetSdk: spec['targetSdk'] as int,
      supportedAbis: const [],
      fileSize: spec['fileSize'] as int,
      sha256: spec['sha256'] as String,
      signingCertDigest: spec['signingCertDigest'] as String,
      downloadUrl: Uri.parse('http://127.0.0.1:${server.port}/game.apk'),
    );
    final container = ProviderContainer(
      overrides: [
        accountDownloadDirectoryProvider.overrideWithValue(
          systemAccountDownloadDirectory,
        ),
        androidGameInstallerProvider.overrideWith(
          (ref) => PlatformAndroidGameInstaller(
            downloadCache: ref.watch(accountDownloadCacheProvider),
          ),
        ),
        gameDetailsCacheStoreProvider.overrideWithValue(MemoryJsonStore()),
        accountStoragePortProvider.overrideWith(
          (ref) => ref.watch(accountManagedCacheProvider),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(sessionScopeProvider.notifier).advance(account);
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
    final installer = container.read(
      androidGameInstallerProvider,
    ) as PlatformAndroidGameInstaller;
    if (!(await installer.deviceFacts(package)).canInstallPackages) {
      debugPrint('APK_ARCHIVE_PERMISSION_$run');
      await installer.openInstallPermissionSettings();
    }
    final permissionWait = Stopwatch()..start();
    while (!(await installer.deviceFacts(package)).canInstallPackages &&
        permissionWait.elapsed < const Duration(seconds: 90)) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    expect((await installer.deviceFacts(package)).canInstallPackages, isTrue);
    expect(await installer.installed(package), isNull);
    final root = await systemAccountDownloadDirectory(account);
    final unusedDirectory = await Directory('${root.path}/transfer-orphan')
        .create(recursive: true);
    final unused = await File('${unusedDirectory.path}/game.apk')
        .writeAsBytes(List.filled(37, 7));
    final listener = container.listen(
      accountStorageControllerProvider,
      (_, _) {},
    );
    addTearDown(listener.close);
    final storage = container.read(accountStorageControllerProvider.notifier);
    final installing = container
        .read(androidInstallsProvider.notifier)
        .start(
          game,
          release,
          permissionTitle: 'Install test package',
          permissionBody: 'Android installation permission',
          launchIfCurrent: false,
        );
    debugPrint('APK_ARCHIVE_WAITING_$run');

    final consentWait = Stopwatch()..start();
    while (!await consentObserved.exists() &&
        consentWait.elapsed < const Duration(seconds: 90)) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    expect(await consentObserved.exists(), isTrue);
    expect(
      container.read(androidInstallsProvider)[game]?.phase,
      AndroidInstallPhase.installing,
    );
    await storage.refresh();
    expect(listener.read().selectedBytes, release.fileSize + 37);
    await storage.clearSelected();
    expect(listener.read().problem, StorageProblem.partialCleanup);
    expect(await unused.exists(), isFalse);
    expect(listener.read().selectedBytes, release.fileSize);
    debugPrint('APK_ARCHIVE_PROTECTED_$run');

    await installing.timeout(const Duration(seconds: 75));
    final installed = await installer.installed(package);
    expect(installed?.versionCode, release.versionCode);
    expect(
      container.read(androidInstallsProvider)[game]?.phase,
      AndroidInstallPhase.installed,
    );
    await storage.refresh();
    final remaining = listener.read().inventory!.categories.singleWhere(
      (item) => item.category == ManagedCacheCategory.gamesData,
    );
    expect(remaining.bytes, 0);
    await unusedDirectory.create(recursive: true);
    await unused.writeAsBytes([1]);
    await storage.refresh();
    if (!listener.read().selected.contains(ManagedCacheCategory.gamesData)) {
      storage.toggle(ManagedCacheCategory.gamesData);
    }
    await storage.clearSelected();
    expect(await unused.exists(), isFalse);
    expect(
      (await installer.installed(package))?.versionCode,
      release.versionCode,
    );
    final result = <String, Object?>{
      'run': run,
      'package': package,
      'installedVersion': installed!.versionCode,
      'activeArchiveBytes': release.fileSize,
      'orphanRemovedBytes': 37,
      'remainingArchiveBytes': remaining.bytes,
      'protectedDuringNativeConsent': true,
      'installedPackageSurvivedCleanup': true,
      'legacyArchiveRemoved': true,
      'unrelatedArchivePreserved': true,
    };
    binding.reportData = result;
    debugPrint('APK_ARCHIVE_RESULT_$run:${jsonEncode(result)}');
  });
}
