import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  testWidgets('platform actions follow the server and leave Share off', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(402, 2200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final launch = _RecordingLaunch();
    final router = GoRouter(
      initialLocation: '/missions/platform',
      routes: [
        GoRoute(
          path: '/missions/platform',
          builder: (_, _) => const UiIdentityScope(
            routeName: 'missions.platform',
            child: PlatformScreen(),
          ),
        ),
        GoRoute(
          path: '/quest/:id',
          builder: (_, state) => Text('Quest ${state.pathParameters['id']}'),
        ),
        GoRoute(path: '/shop', builder: (_, _) => const Text('Shop page')),
        GoRoute(
          path: '/profile',
          builder: (_, _) => const Text('Profile page'),
        ),
      ],
    );
    await tester.pumpWidget(_host(router, _PlatformRepo(), launch));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, 'Profile'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/profile');
    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, 'Play'));
    await tester.pump();
    expect(launch.targetId, 'clash_royal');
    expect(router.state.uri.path, '/missions/platform');
    await tester.tap(find.widgetWithText(AppButton, 'Quest'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/quest/clash_royal');
    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, 'Invite'));
    await tester.pumpAndSettle();
    expect(find.text('MILLER'), findsOneWidget);
    expect(find.text('7 days'), findsOneWidget);
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Share'))
          .onPressed,
      isNull,
    );
    await tester.tap(find.text('Copy code'));
    await tester.pump();
    Navigator.of(tester.element(find.text('Copy code'))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Claim').last);
    await tester.pump();
    await tester.pump();
    expect(find.text('+25 pts added to your account'), findsOneWidget);
    expect(find.text("Couldn't claim reward"), findsNothing);
  });

  testWidgets('the platform filter uses only its own options', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 2200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = _PlatformRepo();
    final router = GoRouter(
      initialLocation: '/missions/platform',
      routes: [
        GoRoute(
          path: '/missions/platform',
          builder: (_, _) => const UiIdentityScope(
            routeName: 'missions.platform',
            child: PlatformScreen(),
          ),
        ),
      ],
    );
    await tester.pumpWidget(_host(router, repository, _RecordingLaunch()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    expect(find.text('Apps'), findsNothing);
    expect(find.text('soon'), findsNothing);
    Navigator.of(tester.element(find.text('Apply'))).pop();
    await tester.pumpAndSettle();
    expect(repository.applies, 0);
    expect(find.widgetWithText(AppButton, 'Play'), findsOneWidget);
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Invite').last);
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(repository.applies, 1);
    expect(find.widgetWithText(AppButton, 'Invite'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Play'), findsNothing);
  });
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

final class _PlatformRepo implements MissionsRepository {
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
  Future<Result<MissionPage>> page({String placement = 'mission'}) async =>
      const Success(
        MissionPage(
          accountId: 'acc',
          placement: 'platform',
          wallet: MissionWallet(points: 1, coins: 2),
          modules: [
            MissionPlatformModule('platform', 'hero', 'Platform', [
              PlatformEntry(
                id: 'task-play',
                title: 'Play',
                intent: PlatformIntent.launch,
                targetId: 'clash_royal',
              ),
              PlatformEntry(
                id: 'task-invite',
                title: 'Invite',
                intent: PlatformIntent.invite,
                targetId: 'invite-1',
              ),
              PlatformEntry(
                id: 'task-quest',
                title: 'Quest',
                intent: PlatformIntent.open,
                targetId: 'quest:clash_royal',
              ),
              PlatformEntry(
                id: 'task-profile',
                title: 'Profile',
                intent: PlatformIntent.open,
                targetId: 'profile',
              ),
              PlatformEntry(
                id: 'task-claim',
                title: 'Claim',
                intent: PlatformIntent.claim,
                targetId: 'reward-platform',
              ),
            ]),
          ],
        ),
      );

  @override
  Future<Result<InviteDetail>> invite(String id) async => const Success(
    InviteDetail(
      code: 'MILLER',
      description: 'Invite a friend',
      progressLabel: '1 of 3',
      timing: '7 days',
    ),
  );

  @override
  Future<Result<MissionFilterSchema>> filter(String surface) async =>
      const Success(
        MissionFilterSchema(
          surface: 'platform',
          groups: [
            MissionFilterGroup(
              id: 'action',
              title: 'Action',
              mode: MissionSelectionMode.multiple,
              defaultOptionIds: [],
              options: [
                MissionFilterOption(id: 'play', title: 'Play'),
                MissionFilterOption(id: 'invite', title: 'Invite'),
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
    final invite = selection['action']?.contains('invite') ?? false;
    return Success(
      MissionFilterResult(
        surface: surface,
        selection: selection,
        itemIds: invite
            ? const ['task-invite']
            : const ['task-play', 'task-invite'],
      ),
    );
  }

  @override
  Future<Result<MissionOperation>> claim({
    required String rewardId,
    required String requestId,
  }) async => const Success(
    MissionOperation(
      requestId: 'claim-reward-platform',
      status: MissionOperationStatus.succeeded,
      fresh: true,
      wallet: MissionWallet(points: 26, coins: 2),
      rewardPoints: 25,
    ),
  );

  @override
  Future<Result<MissionQuestDetail>> quest(String id) => _unused();

  @override
  Future<Result<MissionTaskDetail>> task(String id) => _unused();

  @override
  Future<Result<PartnerApp>> app(String id) => _unused();

  @override
  Future<Result<PartnerApp>> startDownload(String id) => _unused();

  @override
  Future<Result<PartnerApp>> cancelDownload(String id) => _unused();

  @override
  Future<Result<QaDetail>> qa(String id) => _unused();

  @override
  Future<Result<CampaignDetail>> campaign(String id) => _unused();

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
  Future<Result<SurveyAttempt>> surveyAttempt(String id) => _unused();

  Future<Result<T>> _unused<T>() async =>
      const Failure(BusinessFailure('unused'));
}
