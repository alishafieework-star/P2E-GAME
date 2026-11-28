import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/app/platform/dev_games_server.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/games/games_data.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  for (final language in ['en', 'fa']) {
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'Leaderboard filters and searches with keyboard '
          '$language ${brightness.name} $scale×',
          (tester) => _checkBoard(tester, language, brightness, scale),
        );
      }
    }
  }
}

Future<void> _checkBoard(
  WidgetTester tester,
  String language,
  Brightness brightness,
  double scale,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 874);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetViewInsets);

  const gameId = 'clash_of_clans';
  const overall = 'overall';
  final boards = (await tester.runAsync(
    () async => {
      for (final filter in [gameId, overall])
        filter: decodeGameLeaderboard(
          await buildDevGameLeaderboard(
            (path) async {
              final file = File(path);
              return await file.exists() ? file.readAsString() : null;
            },
            gameId: gameId,
            filter: filter,
            language: language,
          ),
          expectedFilter: filter,
        ),
    },
  ))!;
  final repository = _Boards(boards);
  final checkOffline =
      language == 'en' && brightness == Brightness.dark && scale == 1.0;
  repository.offline = checkOffline;
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const UiIdentityScope(
          routeName: 'game.leaderboard',
          child: GameLeaderboardScreen(gameId: gameId),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  final container = ProviderContainer(
    overrides: [
      gameLeaderboardRepositoryProvider.overrideWithValue(repository),
    ],
  );
  addTearDown(container.dispose);
  container
      .read(sessionControllerProvider.notifier)
      .update(SessionStatus.signedIn);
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
    tester.element(find.byType(GameLeaderboardScreen)),
  );
  if (checkOffline) {
    await _settleOffline(tester);
    expect(
      find.text(strings.gameLeaderboardUnavailableOffline),
      findsOneWidget,
    );
    repository.offline = false;
    await tester.tap(find.text(strings.homeRetry));
    await tester.pumpAndSettle();
  }
  expect(repository.queries.first, (gameId, gameId, language));
  expect(repository.queries.last, (gameId, gameId, language));

  final overallChip = find.byKey(const ValueKey(overall));
  if (checkOffline) {
    repository.offlineFilter = overall;
    await tester.tap(overallChip);
    await tester.pump();
    await _settleOffline(tester);
    expect(
      find.text(strings.gameLeaderboardUnavailableOffline),
      findsOneWidget,
    );
    expect(tester.widget<AppFilterChip>(overallChip).selected, isTrue);
    final gameChip = find.byKey(const ValueKey(gameId));
    await tester.tap(gameChip);
    await tester.pumpAndSettle();
    expect(find.text(strings.gameLeaderboardUnavailableOffline), findsNothing);
    expect(tester.widget<AppFilterChip>(gameChip).selected, isTrue);
    repository.offlineFilter = null;
  }
  await tester.tap(overallChip);
  await tester.pumpAndSettle();
  expect(repository.queries.last, (gameId, overall, language));
  expect(tester.widget<AppFilterChip>(overallChip).selected, isTrue);

  await tester.tap(find.text(strings.gameLeaderboardPosition));
  await tester.pumpAndSettle();
  final sheet = find.byType(AppSheet);
  final position = boards[overall]!.position!;
  Finder inSheet(Finder target) => find.descendant(of: sheet, matching: target);
  expect(
    inSheet(
      find.text(formatCount(position.player.points, languageCode: language)),
    ),
    findsWidgets,
  );
  expect(inSheet(find.text('Yasmin')), findsOneWidget);
  final search = inSheet(find.byType(EditableText));
  await tester.enterText(search, '  yAS  ');
  tester.view.viewInsets = const FakeViewPadding(bottom: 320);
  await tester.pumpAndSettle();
  expect(inSheet(find.text('Yasmin')), findsOneWidget);
  expect(inSheet(find.text('Reza')), findsNothing);

  if (checkOffline) {
    repository.offlineFilter = overall;
    container.invalidate(
      gameLeaderboardProvider((
        gameId: gameId,
        filter: overall,
        language: language,
      )),
    );
    await tester.pump();
    await _settleOffline(tester);
    expect(inSheet(find.text(strings.gameLeaderboardPosition)), findsOneWidget);
    expect(
      inSheet(find.text(strings.gameLeaderboardUnavailableOffline)),
      findsOneWidget,
    );
    expect(inSheet(find.text(strings.missionEmpty)), findsNothing);
    final retry = inSheet(find.text(strings.homeRetry));
    repository.offlineFilter = null;
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(search).controller.text, '  yAS  ');
    expect(inSheet(find.text('Yasmin')), findsOneWidget);
    expect(inSheet(find.text('Reza')), findsNothing);
  }

  await tester.enterText(search, 'missing player');
  await tester.pumpAndSettle();
  expect(inSheet(find.text(strings.missionEmpty)), findsOneWidget);
  await tester.enterText(search, '');
  await tester.pumpAndSettle();
  expect(inSheet(find.text('Reza')), findsOneWidget);
  router.pop();
  await tester.pumpAndSettle();
  expect(sheet, findsNothing);
  expect(tester.widget<AppFilterChip>(overallChip).selected, isTrue);
  if (checkOffline) {
    repository.offlineFilter = overall;
    container.read(gamesAccountEpochProvider.notifier).advance();
    await tester.pump();
    await _settleOffline(tester);
    expect(overallChip, findsNothing);
    expect(
      find.text(strings.gameLeaderboardUnavailableOffline),
      findsOneWidget,
    );
  }
  expect(tester.takeException(), isNull);
}

Future<void> _settleOffline(WidgetTester tester) async {
  for (final delay in [200, 400, 800, 1600]) {
    await tester.pump(Duration(milliseconds: delay));
    await tester.pump();
  }
}

final class _Boards implements GameLeaderboardRepository {
  _Boards(this.responses);

  final Map<String, GameLeaderboard> responses;
  final queries = <(String, String, String)>[];
  var offline = false;
  String? offlineFilter;

  @override
  Future<GameLeaderboard> load({
    required String gameId,
    required String filter,
    required String language,
  }) async {
    queries.add((gameId, filter, language));
    if (offline || offlineFilter == filter) throw const OfflineFailure();
    return responses[filter]!;
  }
}
