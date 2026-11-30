import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  testWidgets('an active quest launches the game and does not claim', (
    tester,
  ) async {
    final launch = _RecordingLaunch();
    final repository = _QuestRepo(
      Success(
        MissionQuestDetail(
          quest: _active,
          state: MissionQuestState.active,
          rewardClaimed: false,
          rewardId: 'reward-clash',
        ),
      ),
    );
    await tester.pumpWidget(_host(repository, launch));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play Clash Royal'));
    await tester.pump();
    expect(launch.targetId, 'clash_royal');
    expect(launch.kind, 'html5');
    expect(repository.claims, 0);
    expect(find.text('Claim Reward'), findsNothing);
  });

  testWidgets('a completed quest claims only from its button', (tester) async {
    final repository = _QuestRepo(
      Success(
        MissionQuestDetail(
          quest: _completed,
          state: MissionQuestState.completed,
          rewardClaimed: false,
          rewardId: 'reward-clash',
        ),
      ),
      claimResult: const Success(
        MissionOperation(
          requestId: 'claim-reward-clash',
          status: MissionOperationStatus.succeeded,
          fresh: true,
          wallet: MissionWallet(points: 1001, coins: 2),
          rewardPoints: 1000,
        ),
      ),
    );
    await tester.pumpWidget(_host(repository, _RecordingLaunch()));
    await tester.pumpAndSettle();
    expect(repository.claims, 0);
    expect(find.text('Play Now'), findsNothing);
    expect(find.text('Quest completed'), findsOneWidget);
    expect(find.byType(AppBarContent), findsNothing);
    await tester.tap(find.text('View Quests'));
    await tester.pumpAndSettle();
    expect(find.text('Games list'), findsOneWidget);
    expect(repository.claims, 0);
  });

  testWidgets('Claim Reward on a completed quest asks the server', (
    tester,
  ) async {
    final repository = _QuestRepo(
      Success(
        MissionQuestDetail(
          quest: _completed,
          state: MissionQuestState.completed,
          rewardClaimed: false,
          rewardId: 'reward-clash',
        ),
      ),
      claimResult: const Success(
        MissionOperation(
          requestId: 'claim-reward-clash',
          status: MissionOperationStatus.succeeded,
          fresh: true,
          wallet: MissionWallet(points: 1001, coins: 2),
          rewardPoints: 1000,
        ),
      ),
    );
    await tester.pumpWidget(_host(repository, _RecordingLaunch()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Claim Reward'));
    await tester.pump();
    await tester.pump();
    expect(repository.claims, 1);
    expect(find.text('+1,000 pts added to your account'), findsOneWidget);
  });
}

final _active = Quest(
  id: 'clash_royal',
  game: QuestGame(
    gameId: 'clash_royal',
    name: 'Clash Royal',
    creator: 'Supercell',
    icon: Uri.parse('https://media.example/icon.png'),
    access: QuestGameAccess.freeToPlay,
  ),
  steps: [QuestStep(rewardPoints: 250, completed: false)],
  started: false,
  deadline: _deadline,
);

final _completed = Quest(
  id: 'clash_royal',
  game: QuestGame(
    gameId: 'clash_royal',
    name: 'Clash Royal',
    creator: 'Supercell',
    icon: Uri.parse('https://media.example/icon.png'),
    access: QuestGameAccess.freeToPlay,
  ),
  steps: [const QuestStep(rewardPoints: 1000, completed: true)],
  started: true,
  deadline: _deadline,
);

final _deadline = DateTime.utc(2026, 12, 31);

Widget _host(MissionsRepository repository, MissionLaunchPort launch) {
  final router = GoRouter(
    initialLocation: '/quest/clash_royal',
    routes: [
      GoRoute(
        path: '/quest/:id',
        builder: (_, state) => UiIdentityScope(
          routeName: 'quest.detail',
          child: QuestScreen(id: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/missions/games',
        builder: (_, _) => const Text('Games list'),
      ),
    ],
  );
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
  String? kind;

  @override
  Future<void> launch({required String targetId, required String kind}) async {
    this.targetId = targetId;
    this.kind = kind;
  }
}

final class _QuestRepo implements MissionsRepository {
  _QuestRepo(this._quest, {this.claimResult});

  final Result<MissionQuestDetail> _quest;
  final Result<MissionOperation>? claimResult;
  var claims = 0;

  @override
  MissionWallet? get accountBalance => null;

  @override
  QuestBoard? get accountQuests => null;

  @override
  int get accountEpoch => 0;

  @override
  void clearAccount() {}

  @override
  Future<Result<MissionPage>> page({String placement = 'mission'}) => _unused();

  @override
  Future<Result<MissionQuestDetail>> quest(String id) async => _quest;

  @override
  Future<Result<MissionOperation>> claim({
    required String rewardId,
    required String requestId,
  }) async {
    claims++;
    return claimResult ?? const Failure(BusinessFailure('unused'));
  }

  @override
  Future<Result<PartnerApp>> app(String id) => _unused();

  @override
  Future<Result<QaDetail>> qa(String id) => _unused();

  @override
  Future<Result<CampaignDetail>> campaign(String id) => _unused();

  @override
  Future<Result<MissionFilterSchema>> filter(String surface) => _unused();

  @override
  Future<Result<MissionFilterResult>> applyFilter({
    required String surface,
    required Map<String, List<String>> selection,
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
  Future<Result<MissionTaskDetail>> task(String id) => _unused();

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
