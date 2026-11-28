import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/games/games_data.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  testWidgets('Missions filters one game and opens the correct history entry', (
    tester,
  ) async {
    const gameId = 'clash_of_clans';
    final fixture = File('tool/fake_backend/fixtures/games/$gameId.json')
        .readAsStringSync()
        .replaceAll('{{media}}', 'https://assets.example.test');
    final details = parseGameDetails(fixture);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const UiIdentityScope(
            routeName: 'game.missions',
            child: GameFollowUpScreen(
              id: gameId,
              page: GameFollowUpPage.missions,
            ),
          ),
        ),
        GoRoute(
          path: '/quest/:id',
          builder: (_, state) =>
              Scaffold(body: Text(state.pathParameters['id']!)),
        ),
      ],
    );
    addTearDown(router.dispose);
    final container = ProviderContainer(
      overrides: [
        gameDetailsRepositoryProvider.overrideWithValue(_Details(details)),
        questsRepositoryProvider.overrideWithValue(_Board()),
        gamePlayProgressRepositoryProvider.overrideWithValue(const _Progress()),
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
    expect(find.text('Active quest'), findsOneWidget);
    expect(find.text('Finished quest'), findsNothing);
    expect(find.text('Other game'), findsNothing);
    await tester.tap(find.text('Play level'));
    await tester.pumpAndSettle();
    expect(find.text('minutes played'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('History'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Active quest'), findsNothing);
    expect(find.text('Finished quest'), findsOneWidget);
    await tester.ensureVisible(find.text('More'));
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('finished'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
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

final class _Board implements QuestsRepository {
  @override
  Future<Result<QuestBoard>> board() async {
    Quest entry(String id, String name, String gameId, bool completed) => Quest(
      id: id,
      game: QuestGame(
        gameId: gameId,
        name: name,
        creator: 'Studio',
        icon: Uri.parse('https://assets.example.test/quest.png'),
        access: QuestGameAccess.freeToPlay,
      ),
      steps: [QuestStep(rewardPoints: 25, completed: completed)],
      started: true,
      deadline: DateTime.utc(2027),
    );
    return Success(
      QuestBoard(
        attentionCount: 0,
        quests: [
          entry('active', 'Active quest', 'clash_of_clans', false),
          entry('finished', 'Finished quest', 'clash_of_clans', true),
          entry('other', 'Other game', 'sifu', false),
        ],
      ),
    );
  }
}

final class _Progress implements GamePlayProgressRepository {
  const _Progress();
  @override
  Future<GamePlayProgress?> load({
    required String gameId,
    required String language,
  }) async => const GamePlayProgress(
    minutesPlayed: 20,
    milestones: [(id: 'starter', title: 'Starter', minutes: 0)],
  );
}
