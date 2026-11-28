import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/app/platform/android_game_installer.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/games/games_data.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../tool/fake_backend/games_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final cancel in [false, true]) {
    test(
      'APK transport ${cancel ? 'cleans an aborted file' : 'verifies a complete file'}',
      () async {
        final temp = await Directory('.dart_tool').createTemp('download-test-');
        const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(
          pathProvider,
          (_) async => temp.path,
        );
        addTearDown(() async {
          messenger.setMockMethodCallHandler(pathProvider, null);
          await temp.delete(recursive: true);
        });

        final transport = _ApkTransfer();
        final progress = <int>[];
        final control = AndroidDownloadControl()..onProgress = progress.add;
        const installer = PlatformAndroidGameInstaller();
        final apk = [1, 2, 3];
        final release = AndroidRelease(
          packageName: 'com.example.fixture',
          versionCode: 2,
          versionName: '2',
          minSdk: 26,
          targetSdk: 35,
          supportedAbis: const [],
          fileSize: apk.length,
          sha256: sha256.convert(apk).toString(),
          signingCertDigest: 'b' * 64,
          downloadUrl: Uri.parse('https://example.test/game.apk'),
        );
        final result = HttpOverrides.runZoned(
          () => installer.downloadControlled(release, control),
          createHttpClient: (_) => transport,
        );
        if (cancel) {
          final rejected = expectLater(
            result,
            throwsA(
              isA<AndroidInstallException>().having(
                (error) => error.fault,
                'fault',
                AndroidInstallFault.cancelled,
              ),
            ),
          );
          await transport.listening.future;
          expect(await temp.list().length, 1);
          control.cancel();
          await rejected;
          expect(progress, [0]);
        } else {
          for (final byte in apk) {
            transport.bytes.add([byte]);
          }
          unawaited(transport.bytes.close());
          final path = await result;
          expect(await File(path).readAsBytes(), apk);
          expect(progress, [0, 33, 66, 100]);
          await installer.discardDownload(path);
        }
        expect(await temp.list().isEmpty, isTrue);
      },
    );
  }

  for (final cancel in [false, true]) {
    test('Paused APK transfer can ${cancel ? 'cancel' : 'resume'}', () async {
      final installer = _ControlledInstaller()
        ..version.complete(1)
        ..confirmation.complete(true);
      final container = ProviderContainer.test(
        overrides: [androidGameInstallerProvider.overrideWithValue(installer)],
      );
      final installs = container.read(androidInstallsProvider.notifier);
      final snapshot = await _Details().details('sifu', languageCode: 'en');
      final release = (snapshot as Success<GameDetailsSnapshot>)
          .value
          .details
          .androidRelease!;
      AndroidInstallView view() =>
          container.read(androidInstallsProvider)['sifu']!;

      final install = installs.start(
        'sifu',
        release,
        permissionTitle: '',
        permissionBody: '',
      );
      await installer.transferStarted.future;
      expect(view().downloadPercent, 25);
      installs.setDownloadPaused('sifu', paused: true);
      expect(view().isDownloadPaused, isTrue);
      expect(view().downloadPercent, 25);
      installer.bytesReady.complete();
      await installer.bytesReached.future;
      expect(installer.commits, 0);
      if (cancel) {
        installs.cancelDownload('sifu');
      } else {
        installs.setDownloadPaused('sifu', paused: false);
      }
      await install;
      expect(view().isDownloadPaused, isFalse);
      expect(view().downloadPercent, isNull);
      expect(
        view().phase,
        cancel ? AndroidInstallPhase.cancelled : AndroidInstallPhase.installed,
      );
      expect(installer.commits, cancel ? 0 : 1);
      expect(installer.discarded, cancel ? isEmpty : ['fixture.apk']);
    });
  }

  test(
    'Queue skips paused entries and cancels waiting entries in isolation',
    () async {
      final installer = _QueueInstaller()..version.complete(null);
      final container = ProviderContainer.test(
        overrides: [androidGameInstallerProvider.overrideWithValue(installer)],
      );
      final installs = container.read(androidInstallsProvider.notifier);
      final sifu = await _releaseFor('sifu');
      final dome = await _releaseFor('dome_keeper');
      Future<void> start(String id, AndroidRelease release) =>
          installs.start(id, release, permissionTitle: '', permissionBody: '');
      AndroidInstallView view(String id) =>
          container.read(androidInstallsProvider)[id]!;

      final first = start('sifu', sifu);
      await installer.reachedCommit.future;
      final paused = start('dome', dome);
      final dropped = start('drop', dome);
      final third = start('third', sifu);
      expect(view('dome').phase, AndroidInstallPhase.queued);
      expect(view('dome').queueOrder, lessThan(view('third').queueOrder));
      installs.setDownloadPaused('dome', paused: true);
      installs.cancelDownload('drop');
      await dropped;
      expect(view('drop').phase, AndroidInstallPhase.cancelled);
      expect(installer.downloads, [sifu.packageName]);
      installer.confirmation.complete(true);
      await first;
      await third;
      expect(view('dome').phase, AndroidInstallPhase.queued);
      expect(view('dome').isDownloadPaused, isTrue);
      expect(view('third').phase, AndroidInstallPhase.installed);
      installs.setDownloadPaused('dome', paused: false);
      await paused;
      expect(installer.downloads, [sifu.packageName, dome.packageName]);
    },
  );

  test('Switching accounts drops waiting jobs before they start', () async {
    final installer = _QueueInstaller()..version.complete(null);
    final container = ProviderContainer.test(
      overrides: [androidGameInstallerProvider.overrideWithValue(installer)],
    );
    final installs = container.read(androidInstallsProvider.notifier);
    final sifu = await _releaseFor('sifu');
    final dome = await _releaseFor('dome_keeper');
    final first = installs.start(
      'sifu',
      sifu,
      permissionTitle: '',
      permissionBody: '',
    );
    await installer.reachedCommit.future;
    final waiting = installs.start(
      'dome',
      dome,
      permissionTitle: '',
      permissionBody: '',
    );
    container.read(gamesAccountEpochProvider.notifier).advance();
    await waiting;
    installer.confirmation.complete(true);
    await first;
    expect(installer.downloads, [sifu.packageName]);
    expect(
      container.read(androidInstallsProvider)['dome']?.phase,
      AndroidInstallPhase.cancelled,
    );
  });

  for (final language in ['en', 'fa']) {
    testWidgets(
      'Downloads Wi-Fi preference confirms server state and preserves it on failure ($language)',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(402, 874);
        addTearDown(tester.view.reset);
        final raw = await tester.runAsync(
          () => buildGamesCatalog(
            Directory('tool/fake_backend/fixtures/games'),
            'https://assets.example.test',
            language,
          ),
        );
        final installer = _InventoryInstaller()..version.complete(null);
        final accountValues = <String, bool>{};
        var account = 'alice';
        var pending = Completer<void>();
        final writes = <bool>[];
        final container = ProviderContainer(
          overrides: [
            gamesCatalogRepositoryProvider.overrideWithValue(
              _Catalog(
                decodeGamesCatalog(jsonDecode(raw!) as Map<String, dynamic>),
              ),
            ),
            androidGameInstallerProvider.overrideWithValue(installer),
            gamesAccountRequestProvider.overrideWithValue((
              group, {
              id,
              enabled,
            }) async {
              expect(group, 'download-preferences');
              final requestedAccount = account;
              if (id != null) {
                expect(id, 'auto_update_wifi');
                writes.add(enabled!);
                await pending.future;
                accountValues[requestedAccount] = enabled;
              }
              return {
                if (accountValues[requestedAccount] == true) 'auto_update_wifi',
              };
            }),
          ],
        );
        addTearDown(container.dispose);
        container
            .read(sessionControllerProvider.notifier)
            .update(SessionStatus.signedIn);
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const UiIdentityScope(
                routeName: 'games.downloads',
                child: GamesDownloadsScreen(),
              ),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              routerConfig: router,
              locale: Locale(language),
              theme: AppThemeFactory.build(
                brightness: Brightness.dark,
                skin: productSkin,
              ),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final control = find.byType(AppSwitch);
        await tester.ensureVisible(control);
        expect(tester.widget<AppSwitch>(control).state, AppSwitchState.off);
        await tester.tap(control);
        await tester.pumpAndSettle();
        expect(writes, [true]);
        expect(tester.widget<AppSwitch>(control).state, AppSwitchState.off);
        expect(tester.widget<AppSwitch>(control).onChanged, isNull);
        pending.complete();
        await tester.pumpAndSettle();
        expect(tester.widget<AppSwitch>(control).state, AppSwitchState.on);
        pending = Completer<void>();
        await tester.tap(control);
        await tester.pumpAndSettle();
        pending.completeError(const NetworkFailure());
        await tester.pumpAndSettle();
        expect(writes, [true, false]);
        expect(tester.widget<AppSwitch>(control).state, AppSwitchState.on);
        expect(accountValues['alice'], true);
        expect(find.byType(AppSheet), findsOneWidget);
        Navigator.of(tester.element(find.byType(AppSheet))).pop();
        await tester.pumpAndSettle();
        account = 'bob';
        container.read(gamesAccountEpochProvider.notifier).advance();
        await tester.pump();
        await tester.pump();
        await tester.pumpAndSettle();
        expect(tester.widget<AppSwitch>(control).state, AppSwitchState.off);
        pending = Completer<void>();
        await tester.tap(control);
        await tester.pumpAndSettle();
        expect(tester.widget<AppSwitch>(control).onChanged, isNull);
        account = 'charlie';
        container.read(gamesAccountEpochProvider.notifier).advance();
        await tester.pump();
        await tester.pump();
        await tester.pumpAndSettle();
        expect(tester.widget<AppSwitch>(control).state, AppSwitchState.off);
        expect(tester.widget<AppSwitch>(control).onChanged, isNotNull);
        pending.complete();
        await tester.pumpAndSettle();
        expect(accountValues['bob'], true);
        expect(tester.widget<AppSwitch>(control).state, AppSwitchState.off);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final (version, language, batch) in [
    (null, 'en', false),
    (1, 'en', false),
    (2, 'en', false),
    (null, 'fa', false),
    (1, 'en', true),
  ]) {
    testWidgets(
      batch
          ? 'Update all confirms packages in order and stops on cancellation'
          : 'Downloads checks device version $version on first open ($language)',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(402, 874);
        addTearDown(tester.view.reset);
        final raw = await tester.runAsync(
          () => buildGamesCatalog(
            Directory('tool/fake_backend/fixtures/games'),
            'https://assets.example.test',
            language,
          ),
        );
        final payload = jsonDecode(raw!) as Map<String, dynamic>;
        if (batch) {
          final domeKeeper = (payload['games'] as List)
              .cast<Map<String, dynamic>>()
              .singleWhere((game) => game['id'] == 'dome_keeper');
          domeKeeper['androidPackage'] = {
            'name': 'com.example.domekeeper',
            'versionCode': 2,
          };
        }
        final catalog = decodeGamesCatalog(payload);
        final transfer = version == 1 && !batch ? _ControlledInstaller() : null;
        final installer = transfer ?? _InventoryInstaller();
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const UiIdentityScope(
                routeName: 'games.downloads',
                child: GamesDownloadsScreen(),
              ),
            ),
            for (final (path, label) in [
              ('/games', 'Games destination'),
              ('/shop/history', 'History destination'),
              ('/shop/coins', 'Coins destination'),
            ])
              GoRoute(
                path: path,
                builder: (_, _) => Scaffold(body: Text(label)),
              ),
          ],
        );
        addTearDown(router.dispose);
        final container = ProviderContainer(
          overrides: [
            gamesCatalogRepositoryProvider.overrideWithValue(_Catalog(catalog)),
            androidGameInstallerProvider.overrideWithValue(installer),
            gameDetailsRepositoryProvider.overrideWithValue(_Details()),
          ],
        );
        addTearDown(container.dispose);
        expect(container.read(androidInstallsProvider), isEmpty);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              routerConfig: router,
              locale: Locale(language),
              theme: AppThemeFactory.build(
                brightness: Brightness.dark,
                skin: productSkin,
              ).copyWith(splashFactory: InkRipple.splashFactory),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final strings = AppLocalizations.of(
          tester.element(find.byType(GamesDownloadsScreen)),
        );
        final (used, total, available) = language == 'fa'
            ? ('۲ GB', '۳۲ GB', '۳۰ GB')
            : ('2 GB', '32 GB', '30 GB');
        expect(
          find.text(strings.gamesDownloadsStorageUsed(used, total)),
          findsOneWidget,
        );
        expect(
          find.text(strings.gamesDownloadsStorageFree(available)),
          findsOneWidget,
        );
        expect(find.text(strings.accountReferenceNoInstalled), findsNothing);
        expect(find.text(strings.gamesDownloadsLoading), findsOneWidget);
        expect(
          installer.probed,
          unorderedEquals([
            'com.example.p2esample',
            if (batch) 'com.example.domekeeper',
          ]),
        );

        installer.version.complete(version);
        await tester.pump();
        await tester.pump();
        await tester.pumpAndSettle();
        if (batch) {
          expect(find.text(strings.gamesDownloadUpdateReady), findsOneWidget);
          await tester.tap(find.text(strings.gamesDownloadsUpdateAll));
          await tester.pumpAndSettle();
          expect(installer.commits, 1);
          final current = container.read(androidInstallsProvider);
          final queuedId =
              current['dome_keeper']?.phase == AndroidInstallPhase.installing
              ? 'sifu'
              : 'dome_keeper';
          final release = await _releaseFor(queuedId);
          final queued = container
              .read(androidInstallsProvider.notifier)
              .start(
                queuedId,
                release,
                permissionTitle: '',
                permissionBody: '',
              );
          await tester.pumpAndSettle();
          expect(
            container.read(androidInstallsProvider)[queuedId]?.phase,
            AndroidInstallPhase.queued,
          );
          final queuedRow = find.byKey(ValueKey(queuedId));
          await tester.scrollUntilVisible(queuedRow, 120);
          expect(find.text(strings.gameInstallQueued), findsOneWidget);
          final pause = find.bySemanticsLabel(strings.gamePauseDownload);
          await tester.ensureVisible(pause);
          await tester.tap(pause);
          await tester.pumpAndSettle();
          expect(find.text(strings.gameInstallPaused), findsOneWidget);
          await tester.tap(find.bySemanticsLabel(strings.gameResumeDownload));
          await tester.pumpAndSettle();
          expect(find.text(strings.gameInstallQueued), findsOneWidget);
          await tester.tap(find.bySemanticsLabel(strings.gameCancelDownload));
          await queued;
          await tester.pumpAndSettle();
          expect(find.text(strings.gameInstallQueued), findsNothing);
          expect(installer.commits, 1);
          final first = installer.confirmation;
          installer.confirmation = Completer<bool>();
          first.complete(true);
          await tester.pumpAndSettle();
          expect(installer.commits, 2);
          installer.confirmation.complete(false);
          await tester.pumpAndSettle();
          expect(
            find.text(strings.gamesDownloadCounts('0', '1', '2')),
            findsOneWidget,
          );
          expect(find.text(strings.gameInstallUpdate), findsOneWidget);
          expect(find.text(strings.gameInstallOpen), findsOneWidget);
          expect(tester.takeException(), isNull);
          return;
        }
        final zero = language == 'fa' ? '۰' : '0';
        expect(
          find.text(
            strings.gamesDownloadCounts(
              zero,
              version == 1 ? '1' : zero,
              version == null ? zero : '1',
            ),
          ),
          findsOneWidget,
        );
        if (version == null) {
          // Returning from an external installer must refresh device facts.
          installer.updatedVersions['com.example.p2esample'] = 2;
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.paused,
          );
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );
          await tester.pumpAndSettle();
          expect(find.text('Sifu'), findsOneWidget);
          expect(find.text(strings.accountReferenceNoInstalled), findsNothing);
          expect(
            find.text(
              strings.gamesDownloadCounts(
                zero,
                zero,
                language == 'fa' ? '۱' : '1',
              ),
            ),
            findsOneWidget,
          );

          // An external uninstall must remove the stale installed entry too.
          installer.updatedVersions.clear();
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.paused,
          );
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );
          await tester.pumpAndSettle();
          expect(find.text('Sifu'), findsNothing);
          expect(
            find.text(strings.accountReferenceNoInstalled),
            findsOneWidget,
          );
          expect(find.text('Sifu'), findsNothing);
          if (language == 'en') {
            expect(
              tester
                  .getSize(
                    find.byKey(
                      const ValueKey('games.downloads.app-bar.content'),
                    ),
                  )
                  .height,
              64,
            );
            final help = find.byWidgetPredicate(
              (widget) => widget is AssetAppIcon && widget.id == AppIconId.help,
            );
            expect(tester.getCenter(help).dx, 362);
            await tester.tap(
              find.byKey(const ValueKey('games.downloads.app-bar.help.hit')),
            );
            await tester.pumpAndSettle();
            expect(find.text('History destination'), findsOneWidget);
            router.pop();
            await tester.pumpAndSettle();
            await tester.tap(
              find.byKey(
                const ValueKey('games.downloads.app-bar.addCoins.hit'),
              ),
            );
            await tester.pumpAndSettle();
            expect(find.text('Coins destination'), findsOneWidget);
            router.pop();
            await tester.pumpAndSettle();
            await tester.tap(
              find.byKey(const ValueKey('games.downloads.app-bar.profile.hit')),
            );
            await tester.pumpAndSettle();
            expect(find.text('Games destination'), findsOneWidget);
          }
        } else {
          expect(find.text(strings.accountReferenceNoInstalled), findsNothing);
          expect(find.text('Sifu'), findsOneWidget);
          expect(
            tester.getSize(find.byKey(const ValueKey('sifu'))),
            const Size(370, 78),
          );
          expect(
            find.text(
              strings.gamesDownloadGroupCount(
                version == 1
                    ? strings.gamesDownloadsUpdates
                    : strings.accountDetailInstalled,
                '1',
              ),
            ),
            findsOneWidget,
          );
          expect(
            container.read(androidInstallsProvider)['sifu']?.phase,
            AndroidInstallPhase.installed,
          );
          if (version == 2) {
            await tester.tap(find.text(strings.gameInstallOpen));
            expect(installer.launched, ['com.example.p2esample']);
          }
          if (version == 1) {
            expect(
              catalog.games['sifu']?.androidPackage?.fileSize,
              File('tool/fake_backend/fixtures/games/sifu.apk').lengthSync(),
            );
            expect(
              find.text(strings.gamesDownloadUpdateSize('8', 'KB')),
              findsOneWidget,
            );
            await tester.tap(find.text('Sifu'));
            await tester.pump();
            expect(installer.commits, 0);
            await tester.tap(find.text(strings.gameInstallUpdate));
            await tester.pumpAndSettle();
            final progress = find.byWidgetPredicate(
              (widget) => widget is AppProgressBar && widget.value == .25,
            );
            expect(progress, findsOneWidget);
            await tester.tap(find.bySemanticsLabel(strings.gamePauseDownload));
            await tester.pumpAndSettle();
            expect(progress, findsOneWidget);
            expect(find.text(strings.gameInstallPaused), findsOneWidget);
            await tester.tap(find.bySemanticsLabel(strings.gameResumeDownload));
            transfer!.bytesReady.complete();
            await tester.pumpAndSettle();
            expect(progress, findsNothing);
            expect(installer.commits, 1);
            expect(
              find.text(
                strings.gamesDownloadGroupCount(
                  strings.gameInstallDownloading,
                  '1',
                ),
              ),
              findsOneWidget,
            );
            expect(
              find.text(strings.gamesDownloadCounts('1', '0', '1')),
              findsOneWidget,
            );
            installer.confirmation.complete(false);
            await tester.pumpAndSettle();
            final updates = find.text(
              strings.gamesDownloadGroupCount(
                strings.gamesDownloadsUpdates,
                '1',
              ),
            );
            expect(updates, findsOneWidget);
            expect(
              find.text(strings.gamesDownloadCounts('0', '1', '1')),
              findsOneWidget,
            );
            expect(router.state.uri.path, '/');

            installer.confirmation = Completer<bool>();
            await tester.tap(find.text(strings.gamesDownloadsUpdateAll));
            await tester.pumpAndSettle();
            expect(installer.commits, 2);
            installer.confirmation.complete(true);
            await tester.pumpAndSettle();
            expect(
              find.text(
                strings.gamesDownloadGroupCount(
                  strings.accountDetailInstalled,
                  '1',
                ),
              ),
              findsOneWidget,
            );
            expect(
              find.text(strings.gamesDownloadCounts('0', '0', '1')),
              findsOneWidget,
            );
            expect(updates, findsNothing);
            expect(installer.launched, isEmpty);
          }
        }
        expect(tester.takeException(), isNull);
      },
    );
  }
}

Future<AndroidRelease> _releaseFor(String id) async {
  final result = await _Details().details(id, languageCode: 'en');
  return (result as Success<GameDetailsSnapshot>).value.details.androidRelease!;
}

final class _QueueInstaller extends _InventoryInstaller {
  final reachedCommit = Completer<void>();
  final downloads = <String>[];

  @override
  Future<String> download(AndroidRelease release) async {
    downloads.add(release.packageName);
    return super.download(release);
  }

  @override
  Future<void> commit(String path, AndroidRelease release) async {
    if (!reachedCommit.isCompleted) reachedCommit.complete();
    await super.commit(path, release);
  }
}

final class _ApkTransfer implements HttpClient {
  final listening = Completer<void>();
  late final bytes = StreamController<List<int>>(onListen: listening.complete);

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _ApkRequest(bytes.stream);

  @override
  void close({bool force = false}) {
    if (!bytes.isClosed) unawaited(bytes.close());
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _ApkRequest implements HttpClientRequest {
  const _ApkRequest(this.bytes);
  final Stream<List<int>> bytes;

  @override
  Future<HttpClientResponse> close() async => _ApkResponse(bytes);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _ApkResponse extends Stream<List<int>>
    implements HttpClientResponse {
  const _ApkResponse(this.bytes);
  final Stream<List<int>> bytes;

  @override
  int get statusCode => HttpStatus.ok;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => bytes.listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _Catalog implements GamesCatalogRepository {
  const _Catalog(this.catalog);
  final GamesCatalog catalog;

  @override
  Future<GamesCatalog> load(String language) async => catalog;
}

final class _InventoryInstaller
    implements AndroidGameInstaller, GameDownloadStorageReader {
  @override
  Future<GameDownloadStorage?> downloadStorage() async =>
      (totalBytes: 34359738368, availableBytes: 32212254720);

  final version = Completer<int?>();
  final probed = <String>[];
  final launched = <String>[];
  var confirmation = Completer<bool>();
  var commits = 0;
  final updatedVersions = <String, int>{};

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<InstalledAndroidPackage?> installed(String packageName) async {
    probed.add(packageName);
    final installed = updatedVersions[packageName] ?? await version.future;
    return installed == null
        ? null
        : InstalledAndroidPackage(versionCode: installed);
  }

  @override
  Future<void> launch(String packageName) async => launched.add(packageName);

  @override
  Future<AndroidDeviceFacts> deviceFacts(String packageName) async =>
      AndroidDeviceFacts(
        sdk: 34,
        abis: const [],
        freeBytes: 1000000,
        canInstallPackages: true,
        installedVersionCode:
            updatedVersions[packageName] ?? await version.future,
      );

  @override
  Future<String> download(AndroidRelease release) async => 'fixture.apk';

  @override
  Future<void> verifyArchive(String path, AndroidRelease release) async {}

  @override
  Future<void> commit(String path, AndroidRelease release) async {
    commits++;
    if (!await confirmation.future) {
      throw const AndroidInstallException(AndroidInstallFault.cancelled);
    }
    updatedVersions[release.packageName] = release.versionCode;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _ControlledInstaller extends _InventoryInstaller
    implements AndroidControlledDownloader {
  final transferStarted = Completer<void>();
  final bytesReady = Completer<void>();
  final bytesReached = Completer<void>();
  final discarded = <String>[];

  @override
  Future<String> downloadControlled(
    AndroidRelease release,
    AndroidDownloadControl control,
  ) async {
    if (transferStarted.isCompleted) return download(release);
    control.reportBytes(1, 4);
    transferStarted.complete();
    await bytesReady.future;
    bytesReached.complete();
    await control.waitUntilRunning();
    return 'fixture.apk';
  }

  @override
  Future<void> discardDownload(String path) async => discarded.add(path);
}

final class _Details implements GameDetailsRepository {
  @override
  Future<Result<GameDetailsSnapshot>> details(
    String id, {
    required String languageCode,
  }) async {
    String fixture(String gameId) =>
        File('tool/fake_backend/fixtures/games/$gameId.json')
            .readAsStringSync()
            .replaceAll('{{media}}', 'https://assets.example.test');
    var body = fixture(id);
    if (id == 'dome_keeper') {
      final payload = jsonDecode(body) as Map<String, dynamic>;
      final sifu = jsonDecode(fixture('sifu')) as Map<String, dynamic>;
      payload['androidRelease'] = {
        ...sifu['androidRelease'] as Map<String, dynamic>,
        'packageName': 'com.example.domekeeper',
      };
      body = jsonEncode(payload);
    }
    return Success(
      GameDetailsSnapshot(details: parseGameDetails(body), offline: false),
    );
  }

  @override
  Future<void> clear() async {}
}
