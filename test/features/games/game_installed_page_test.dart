import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/app/platform/dev_games_server.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/games/games_data.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  for (final language in ['en', 'fa']) {
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'Installed opens game and Play Level $language ${brightness.name} $scale×',
          (tester) => _checkInstalled(tester, language, brightness, scale),
        );
      }
    }
  }
}

Future<void> _checkInstalled(
  WidgetTester tester,
  String language,
  Brightness brightness,
  double scale,
) async {
  final errors = <String>[];
  final reportError = FlutterError.onError!;
  FlutterError.onError = (details) {
    errors.add(details.toString());
    reportError(details);
  };
  addTearDown(() => FlutterError.onError = reportError);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 874);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  const gameId = 'sifu';
  final details = parseGameDetails(
    File('tool/fake_backend/fixtures/games/$gameId.json')
        .readAsStringSync()
        .replaceAll('{{media}}', 'https://assets.example.test'),
  );
  final release = details.androidRelease!;
  final cancelUpdate =
      language == 'en' && brightness == Brightness.dark && scale == 1;
  final installer = _Installer(
    cancelUpdate ? release.versionCode - 1 : release.versionCode,
  );
  final repository = _Progress();
  final container = ProviderContainer(
    overrides: [
      gameDetailsRepositoryProvider.overrideWithValue(_Details(details)),
      gameBookmarksProvider.overrideWith(_Bookmarks.new),
      questsRepositoryProvider.overrideWithValue(const _Quests()),
      gamePlayProgressRepositoryProvider.overrideWithValue(repository),
      gameLeaderboardRepositoryProvider.overrideWithValue(const _Leaderboard()),
      androidGameInstallerProvider.overrideWithValue(installer),
    ],
  );
  addTearDown(container.dispose);
  container
      .read(sessionControllerProvider.notifier)
      .update(SessionStatus.signedIn);
  container
      .read(profileSelectionProvider.notifier)
      .apply(const Profile(displayName: 'Player'));
  final router = GoRouter(
    initialLocation: '/games/game/$gameId',
    routes: [
      GoRoute(
        path: '/games/game/:id',
        builder: (_, _) => const UiIdentityScope(
          routeName: 'game.details',
          child: GameDetailsScreen(id: gameId),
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
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        theme: AppThemeFactory.build(
          brightness: brightness,
          skin: productSkin,
        ).copyWith(splashFactory: InkRipple.splashFactory),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  final strings = AppLocalizations.of(
    tester.element(find.byType(GameDetailsScreen)),
  );
  await tester.pump();
  await tester.pumpAndSettle();

  AndroidInstallView install() =>
      container.read(androidInstallsProvider)[gameId]!;
  expect(install().isInstalled, isTrue);
  if (cancelUpdate) {
    await tester.tap(find.text(strings.gameInstallUpdate));
    await tester.pumpAndSettle();
    expect(install().phase, AndroidInstallPhase.installing);
    expect(install().isInstalled, isTrue);
    installer.commitResult.completeError(
      const AndroidInstallException(AndroidInstallFault.cancelled),
    );
    await tester.pumpAndSettle();
    expect(install().phase, AndroidInstallPhase.cancelled);
    expect(install().isInstalled, isTrue);
    expect(install().updateAvailable, isTrue);
  } else {
    await tester.tap(find.text(strings.gameInstallOpen));
    expect(installer.launched, [release.packageName]);
  }

  final level = find.text(strings.gamePlayLevel);
  final scrollable = find
      .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
      .first;
  await tester.scrollUntilVisible(level, 160, scrollable: scrollable);
  await tester.pumpAndSettle();
  expect(repository.queries, [(gameId, language)]);
  expect(find.text(strings.gameProgressAchievements), findsOneWidget);
  await tester.tap(level);
  await tester.pumpAndSettle();
  final sheet = find.byType(AppSheet);
  final progress = find.byKey(const ValueKey('game.play-level.progress'));
  expect(tester.getSize(progress).height, 8);
  expect(
    tester.widget<LinearProgressIndicator>(progress).value,
    closeTo(59 / 60, 0.001),
  );
  final minutes = formatCount(59, languageCode: language);
  expect(
    find.descendant(of: sheet, matching: find.text(minutes)),
    findsOneWidget,
  );
  expect(
    find.descendant(
      of: sheet,
      matching: find.text(strings.gameProgressHours(20)),
    ),
    findsOneWidget,
  );
  final close = find.descendant(
    of: sheet,
    matching: find.text(strings.missionClose),
  );
  await tester.ensureVisible(close);
  await tester.tap(close);
  await tester.pumpAndSettle();
  expect(sheet, findsNothing);
  await tester.scrollUntilVisible(
    find.text(strings.gameLeaderboard),
    140,
    scrollable: scrollable,
  );
  expect(find.text(strings.gameLeaderboard), findsOneWidget);
  expect(install().isInstalled, isTrue);
  expect(tester.takeException(), isNull, reason: errors.join('\n'));
}

final class _Installer implements AndroidGameInstaller {
  _Installer(this.version);
  final int version;
  final launched = <String>[];
  final commitResult = Completer<void>();

  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<InstalledAndroidPackage?> installed(String packageName) async =>
      InstalledAndroidPackage(versionCode: version);
  @override
  Future<AndroidDeviceFacts> deviceFacts(String packageName) async =>
      AndroidDeviceFacts(
        sdk: 34,
        abis: const ['arm64-v8a'],
        freeBytes: 1000000,
        canInstallPackages: true,
        installedVersionCode: version,
      );
  @override
  Future<void> launch(String packageName) async => launched.add(packageName);
  @override
  Future<String> download(AndroidRelease release) async => 'fixture.apk';
  @override
  Future<void> verifyArchive(String path, AndroidRelease release) async {}
  @override
  Future<void> commit(String path, AndroidRelease release) =>
      commitResult.future;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _Details implements GameDetailsRepository {
  const _Details(this.value);
  final GameDetails value;
  @override
  Future<Result<GameDetailsSnapshot>> details(
    String id, {
    required String languageCode,
  }) async => Success(GameDetailsSnapshot(details: value, offline: false));
  @override
  Future<void> clear() async {}
}

final class _Bookmarks extends GameBookmarks {
  @override
  Future<Set<String>> build() async => const {};
}

final class _Quests implements QuestsRepository {
  const _Quests();
  @override
  Future<Result<QuestBoard>> board() async =>
      const Success(QuestBoard(attentionCount: 0, quests: []));
}

final class _Progress implements GamePlayProgressRepository {
  final queries = <(String, String)>[];
  @override
  Future<GamePlayProgress> load({
    required String gameId,
    required String language,
  }) async {
    queries.add((gameId, language));
    return decodeGamePlayProgress(
      buildDevGamePlayProgress(gameId, language),
      gameId: gameId,
    );
  }
}

final class _Leaderboard implements GameLeaderboardRepository {
  const _Leaderboard();
  @override
  Future<GameLeaderboard> load({
    required String gameId,
    required String filter,
    required String language,
  }) async => GameLeaderboard(
    filters: [],
    selectedFilter: filter,
    rows: [],
    position: null,
  );
}
