import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_games_tabs.dart';

void main() {
  testWidgets('rapid tab changes keep one scroll controller per fading list', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_router(), _GamesRepo(), _RecordingLaunch()));
    await tester.pumpAndSettle();
    for (var i = 0; i < 10; i++) {
      final tabs = tester
          .widgetList<MissionGamesTabs>(find.byType(MissionGamesTabs))
          .last;
      tabs.onChanged(i.isEven ? MissionGamesTab.all : MissionGamesTab.forYou);
      await tester.pump(const Duration(milliseconds: 40));
      expect(tester.takeException(), isNull);
    }
    await tester.pumpAndSettle();
    expect(find.byType(MissionGamesTabs), findsOneWidget);
    expect(find.text('For you 0'), findsOneWidget);
  });
  testWidgets('Games tabs stay on one route and keep their scroll', (
    tester,
  ) async {
    final repository = _GamesRepo();
    final router = _router();
    await tester.pumpWidget(_host(router, repository, _RecordingLaunch()));
    await tester.pumpAndSettle();
    expect(find.text('For you 0'), findsOneWidget);
    expect(find.text('Pool quest'), findsNothing);
    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    final before = scrollable.position.pixels;
    final tabs = tester.widget<MissionGamesTabs>(find.byType(MissionGamesTabs));
    await tester.drag(find.byType(ListView), const Offset(0, -280));
    await tester.pumpAndSettle();
    final scrolled = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position
        .pixels;
    expect(scrolled, greaterThan(before));
    tabs.onChanged(MissionGamesTab.all);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/missions/games');
    expect(find.text('Pool quest'), findsOneWidget);
    await tester.tap(find.text('For you'));
    await tester.pumpAndSettle();
    expect(
      tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels,
      scrolled,
    );
  });

  testWidgets('a game filter applies only from the server result', (
    tester,
  ) async {
    final repository = _GamesRepo();
    final launch = _RecordingLaunch();
    final router = _router();
    await tester.pumpWidget(_host(router, repository, launch));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All games'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Offer'));
    Navigator.of(tester.element(find.text('Offer'))).pop();
    await tester.pumpAndSettle();
    expect(repository.applies, 0);
    expect(find.text('Crown quest'), findsOneWidget);
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Offer'));
    await tester.tap(find.widgetWithText(AppButton, 'Filter').last);
    await tester.pumpAndSettle();
    expect(repository.applies, 1);
    expect(find.text('Pool quest'), findsOneWidget);
    expect(find.text('Crown quest'), findsNothing);
    await tester.tap(find.text('Play Now'));
    await tester.pump();
    expect(launch.targetId, 'eight_ball_pool');
    expect(router.state.uri.path, '/missions/games');
    await tester.tap(find.text('Pool quest'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/quest/eight_ball_pool');
  });
}

GoRouter _router() {
  return GoRouter(
    initialLocation: '/missions/games',
    routes: [
      GoRoute(
        path: '/missions/games',
        builder: (_, _) => const UiIdentityScope(
          routeName: 'missions.games',
          child: GamesScreen(),
        ),
      ),
      GoRoute(
        path: '/quest/:id',
        builder: (_, state) => Text('Quest ${state.pathParameters['id']}'),
      ),
    ],
  );
}

Widget _host(
  GoRouter router,
  MissionsRepository repository,
  MissionLaunchPort launch,
) {
  // This helper owns a root container, not a nested product ProviderScope.
  final container = ProviderContainer(
    overrides: [
      missionsRepositoryProvider.overrideWithValue(repository),
      missionLaunchPortProvider.overrideWithValue(launch),
    ],
  );
  addTearDown(container.dispose);
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

final class _RecordingLaunch implements MissionLaunchPort {
  String? targetId;

  @override
  Future<void> launch({required String targetId, required String kind}) async {
    this.targetId = targetId;
  }
}

final class _GamesRepo implements MissionsRepository {
  var applies = 0;

  @override
  MissionWallet? get accountBalance => null;

  @override
  QuestBoard? get accountQuests => null;

  @override
  int get accountEpoch => 0;

  @override
  void clearAccount() {}

  @override
  Future<Result<MissionPage>> page({String placement = 'mission'}) async {
    final tasks = placement == 'games'
        ? [
            for (var i = 0; i < 12; i++)
              MissionTask(
                id: 'for-$i',
                title: 'For you $i',
                state: MissionTaskState.ready,
                rewardId: 'reward-$i',
                rewardPoints: 10,
                progress: 0.2,
                questId: 'clash_royal',
                gameId: 'clash_royal',
              ),
          ]
        : const [
            MissionTask(
              id: 'task-ready',
              title: 'Crown quest',
              state: MissionTaskState.ready,
              rewardId: 'reward-clash',
              rewardPoints: 1000,
              progress: 1,
              questId: 'clash_royal',
              gameId: 'clash_royal',
            ),
            MissionTask(
              id: 'task-offer',
              title: 'Pool quest',
              state: MissionTaskState.active,
              rewardId: 'reward-pool',
              rewardPoints: 250,
              progress: 0.2,
              questId: 'eight_ball_pool',
              gameId: 'eight_ball_pool',
            ),
          ];
    return Success(
      MissionPage(
        accountId: 'acc',
        placement: placement,
        wallet: const MissionWallet(points: 1, coins: 2),
        modules: [MissionTaskModule('quests', 'hero', tasks)],
      ),
    );
  }

  @override
  Future<Result<MissionFilterSchema>> filter(String surface) async =>
      const Success(
        MissionFilterSchema(
          surface: 'games',
          groups: [
            MissionFilterGroup(
              id: 'type',
              title: 'Type',
              mode: MissionSelectionMode.multiple,
              defaultOptionIds: [],
              options: [
                MissionFilterOption(id: 'quest', title: 'Quest'),
                MissionFilterOption(id: 'offer', title: 'Offer'),
              ],
            ),
          ],
        ),
      );

  @override
  Future<Result<MissionFilterResult>> applyFilter({
    required String surface,
    required Map<String, List<String>> selection,
  }) async {
    applies++;
    final offer = selection['type']?.contains('offer') ?? false;
    return Success(
      MissionFilterResult(
        surface: surface,
        selection: selection,
        itemIds: offer
            ? const ['task-offer']
            : const ['task-ready', 'task-offer'],
      ),
    );
  }

  @override
  Future<Result<MissionQuestDetail>> quest(String id) => _unused();

  @override
  Future<Result<MissionTaskDetail>> task(String id) => _unused();

  @override
  Future<Result<PartnerApp>> app(String id) => _unused();

  @override
  Future<Result<QaDetail>> qa(String id) => _unused();

  @override
  Future<Result<CampaignDetail>> campaign(String id) => _unused();

  @override
  Future<Result<MissionOperation>> claim({
    required String rewardId,
    required String requestId,
  }) => _unused();

  @override
  Future<Result<MissionOperation>> joinCampaign({
    required String campaignId,
    required String requestId,
  }) => _unused();

  @override
  Future<Result<SurveyAttempt>> startSurvey({
    required String surveyId,
    required String requestId,
  }) => _unused();

  @override
  Future<Result<SurveyAttempt>> answerSurvey({
    required String attemptId,
    required String questionId,
    required String optionId,
    required String requestId,
  }) => _unused();

  @override
  Future<Result<PartnerApp>> startDownload(String id) => _unused();

  @override
  Future<Result<PartnerApp>> cancelDownload(String id) => _unused();

  @override
  Future<Result<InviteDetail>> invite(String id) => _unused();

  @override
  Future<Result<SurveyAttempt>> surveyAttempt(String id) => _unused();

  Future<Result<T>> _unused<T>() async =>
      const Failure(BusinessFailure('unused'));
}
