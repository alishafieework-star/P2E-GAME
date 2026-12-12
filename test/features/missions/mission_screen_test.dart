import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_ready_card.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/notifications/notification_bell_scope.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  testWidgets('Bell opens the inbox through the app scope', (tester) async {
    final repository = _ScriptedMissions(
      const Success(
        MissionPage(
          accountId: 'acc',
          placement: 'mission',
          wallet: MissionWallet(points: 1, coins: 2),
          modules: [],
        ),
      ),
    );
    var opened = 0;
    await tester.pumpWidget(
      _host(
        repository,
        nestedNavigator: true,
        bell: (hasUnread: true, onOpen: (_) => opened++),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pump();
    expect(opened, 1);
    expect(repository.claims, 0);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Bell stays disabled without an inbox destination', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        _ScriptedMissions(
          const Success(
            MissionPage(
              accountId: 'acc',
              placement: 'mission',
              wallet: MissionWallet(points: 1, coins: 2),
              modules: [],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pump();
    expect(find.byType(MissionScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'Sponsored quest launches its server game and explains its placement',
    (tester) async {
      final launch = _SponsoredLaunch();
      await tester.pumpWidget(
        _host(
          _ScriptedMissions(
            const Success(
              MissionPage(
                accountId: 'acc',
                placement: 'mission',
                wallet: MissionWallet(points: 1, coins: 2),
                modules: [
                  MissionSponsoredQuestModule(
                    'server-sponsor',
                    'hero',
                    title: 'Server sponsorship',
                    gameId: 'server-game',
                    content: MissionCardContent(
                      heading: 'Server game',
                      description: 'Play a round',
                    ),
                    action: MissionAction(
                      intent: MissionIntent.launch,
                      targetId: 'server-game',
                    ),
                    rewards: [
                      MissionReward(kind: MissionRewardKind.points, amount: 80),
                    ],
                    explanation: MissionAdExplanation(
                      title: 'Server explanation',
                      reasons: ['Server reason'],
                    ),
                  ),
                ],
              ),
            ),
          ),
          launch: launch,
          nestedNavigator: true,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start Quest'));
      await tester.pumpAndSettle();
      expect(launch.targets, ['server-game']);
      await tester.tap(find.text('Why this ad?'));
      await tester.pumpAndSettle();
      expect(find.text('Server explanation'), findsOneWidget);
      expect(find.text('Server reason'), findsOneWidget);
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(find.text('Server explanation'), findsNothing);
      expect(find.text('Server game'), findsOneWidget);
      expect(launch.targets, ['server-game']);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('Mission renders server module order', (tester) async {
    await tester.pumpWidget(
      _host(
        _ScriptedMissions(
          Success(
            MissionPage(
              accountId: 'acc',
              placement: 'mission',
              wallet: MissionWallet(points: 1, coins: 2),
              modules: [
                MissionTaskModule('waiting', 'hero', [
                  MissionTask(
                    id: 'wait',
                    title: 'Waiting row',
                    state: MissionTaskState.waiting,
                    rewardId: 'reward-wait',
                    rewardPoints: 60,
                    progress: 0.5,
                  ),
                ]),
                MissionSliderModule('slider', 'hero', [
                  MissionSlide(
                    id: 'slide',
                    title: 'Campaign slide',
                    imageUrl: Uri.parse('https://media.example/a.jpg'),
                    action: MissionAction(
                      intent: MissionIntent.open,
                      targetId: 'campaign-1',
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Waiting row')).dy,
      lessThan(tester.getTopLeft(find.text('Campaign slide')).dy),
    );
  });

  testWidgets('Mission shows a retry when the read fails', (tester) async {
    await tester.pumpWidget(
      _host(_ScriptedMissions(const Failure(OfflineFailure()))),
    );
    await tester.pumpAndSettle();
    expect(find.text("Couldn't load missions"), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('category and View All open their Mission routes', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/missions',
      routes: [
        GoRoute(
          path: '/missions',
          builder: (_, _) => const UiIdentityScope(
            routeName: 'mission',
            child: MissionScreen(),
          ),
          routes: [
            GoRoute(
              path: 'games',
              builder: (_, _) => const UiIdentityScope(
                routeName: 'missions.games',
                child: MissionScreen(placement: 'games'),
              ),
            ),
            GoRoute(
              path: 'ready',
              builder: (_, _) => const UiIdentityScope(
                routeName: 'missions.ready',
                child: MissionScreen(placement: 'ready'),
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/shop/history',
          builder: (_, _) => const Text('History page'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Test-root override in a host helper; not a nested product scope.

          // ignore: scoped_providers_should_specify_dependencies
          missionsRepositoryProvider.overrideWithValue(
            _ScriptedMissions(
              const Failure(BusinessFailure('unused')),
              byPlacement: _placementPage,
            ),
          ),
        ],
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
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Games'));
    await tester.pumpAndSettle();
    expect(find.text('Games list'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View All'));
    await tester.pumpAndSettle();
    expect(find.text('Ready list'), findsOneWidget);
    router.go('/missions');
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('History'));
    await tester.pumpAndSettle();
    expect(find.text('History page'), findsOneWidget);
  });

  testWidgets('a ready quest uses the existing quest card', (tester) async {
    final quest = Quest(
      id: 'clash_royal',
      started: false,
      deadline: DateTime.utc(2026, 12, 31),
      game: QuestGame(
        gameId: 'clash_royal',
        name: 'Clash Royal',
        creator: 'Supercell',
        icon: Uri.parse('https://media.example/icon.png'),
        access: QuestGameAccess.freeToPlay,
      ),
      steps: const [QuestStep(rewardPoints: 250, completed: false)],
    );
    await tester.pumpWidget(
      _host(
        _ScriptedMissions(
          Success(
            MissionPage(
              accountId: 'acc',
              placement: 'mission',
              wallet: const MissionWallet(points: 1, coins: 2),
              quests: QuestBoard(quests: [quest], attentionCount: 1),
              modules: const [
                MissionTaskModule('ready', 'hero', [
                  MissionTask(
                    id: 'task-ready',
                    title: 'Finish the crown quest',
                    state: MissionTaskState.ready,
                    rewardId: 'reward-clash',
                    rewardPoints: 1000,
                    progress: 1,
                    questId: 'clash_royal',
                    content: MissionCardContent(note: 'Completed 2 of 3'),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Clash Royal'), findsOneWidget);
    expect(find.text('Claim Reward'), findsOneWidget);
    final readyCard = tester.widget<MissionReadyQuestCard>(
      find.byType(MissionReadyQuestCard),
    );
    expect(readyCard.status, 'Completed 2 of 3');
    expect(readyCard.completed, 0);
  });

  testWidgets('Claim Reward asks the server once', (tester) async {
    final repository = _ScriptedMissions(
      const Success(
        MissionPage(
          accountId: 'acc',
          placement: 'mission',
          wallet: MissionWallet(points: 1, coins: 2),
          modules: [
            MissionTaskModule('ready', 'hero', [
              MissionTask(
                id: 'ready-task',
                title: 'Crown quest',
                state: MissionTaskState.ready,
                rewardId: 'reward-clash',
                rewardPoints: 1000,
                progress: 1,
              ),
            ]),
          ],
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
    await tester.pumpWidget(_host(repository));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Claim Reward'));
    await tester.pump();
    await tester.pump();
    expect(repository.claims, 1);
    expect(find.text('+1,000 pts added to your account'), findsOneWidget);
    expect(find.text("Couldn't claim reward"), findsNothing);
  });

  testWidgets('a repeated success does not play the reward again', (
    tester,
  ) async {
    final repository = _ScriptedMissions(
      const Success(
        MissionPage(
          accountId: 'acc',
          placement: 'mission',
          wallet: MissionWallet(points: 1001, coins: 2),
          modules: [
            MissionTaskModule('ready', 'hero', [
              MissionTask(
                id: 'ready-task',
                title: 'Crown quest',
                state: MissionTaskState.ready,
                rewardId: 'reward-clash',
                rewardPoints: 1000,
                progress: 1,
              ),
            ]),
          ],
        ),
      ),
      claimResult: const Success(
        MissionOperation(
          requestId: 'claim-reward-clash',
          status: MissionOperationStatus.succeeded,
          fresh: false,
          wallet: MissionWallet(points: 1001, coins: 2),
          rewardPoints: 1000,
        ),
      ),
    );
    await tester.pumpWidget(_host(repository));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Claim Reward'));
    await tester.pump();
    await tester.pump();
    expect(repository.claims, 1);
    expect(find.text('+1,000 pts added to your account'), findsNothing);
  });

  for (final language in ['en', 'fa']) {
    testWidgets('a task opens the detail stored for its id in $language', (
      tester,
    ) async {
      final locale = Locale(language);
      final strings = lookupAppLocalizations(locale);
      final repository = _ScriptedMissions(
        const Success(
          MissionPage(
            accountId: 'acc',
            placement: 'mission',
            wallet: MissionWallet(points: 1, coins: 2),
            modules: [
              MissionTaskModule('ready', 'hero', [
                MissionTask(
                  id: 'task-ready',
                  title: 'Crown quest',
                  state: MissionTaskState.ready,
                  rewardId: 'reward-clash',
                  rewardPoints: 60,
                  progress: 1,
                ),
              ]),
              MissionTaskModule('waiting', 'hero', [
                MissionTask(
                  id: 'task-wait',
                  title: 'Partner row',
                  state: MissionTaskState.waiting,
                  rewardId: 'reward-wait',
                  rewardPoints: 30,
                  progress: 0.5,
                ),
              ]),
            ],
          ),
        ),
        taskDetail: (id) {
          if (id == 'task-ready') {
            return const Success(
              MissionTaskDetail(
                id: 'task-ready',
                title: 'Finish 5 levels',
                state: MissionTaskState.ready,
                rewardId: 'reward-clash',
                rewardPoints: 60,
                rows: [MissionDetailRow(label: 'Type', value: 'Weekly')],
                steps: [],
              ),
            );
          }
          return const Success(
            MissionTaskDetail(
              id: 'task-wait',
              title: 'Install Partner App',
              state: MissionTaskState.waiting,
              rewardId: 'reward-wait',
              rewardPoints: 30,
              rows: [
                MissionDetailRow(label: 'Usually', value: 'A few minutes'),
              ],
              steps: [
                MissionStatusStep(title: 'Notify when confirmed', done: false),
              ],
            ),
          );
        },
      );
      await tester.pumpWidget(_host(repository, locale: locale));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Crown quest'));
      await tester.pumpAndSettle();
      expect(find.text('Finish 5 levels'), findsOneWidget);
      expect(find.text('Type'), findsOneWidget);
      expect(find.text('Weekly'), findsOneWidget);
      expect(find.text('Open Partner App'), findsNothing);
      await tester.tap(find.text(strings.missionClose));
      await tester.pumpAndSettle();
      expect(find.text('Finish 5 levels'), findsNothing);
      await tester.tap(find.text('Partner row'));
      await tester.pumpAndSettle();
      expect(find.text('Notify when confirmed'), findsOneWidget);
      expect(find.text(strings.missionGotIt), findsOneWidget);
      expect(find.text('Open Partner App'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}

Widget _host(
  MissionsRepository repository, {
  Locale locale = const Locale('en'),
  MissionLaunchPort? launch,
  bool nestedNavigator = false,
  ({bool hasUnread, void Function(BuildContext) onOpen})? bell,
}) {
  // This helper owns a root container, not a nested product ProviderScope.
  final container = ProviderContainer(
    overrides: [
      missionsRepositoryProvider.overrideWithValue(repository),
      if (launch != null) missionLaunchPortProvider.overrideWithValue(launch),
    ],
  );
  addTearDown(container.dispose);
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => bell == null
          ? child!
          : NotificationBellScope(
              hasUnread: bell.hasUnread,
              onOpen: bell.onOpen,
              child: child!,
            ),
      home: nestedNavigator
          ? Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => const UiIdentityScope(
                  routeName: 'mission',
                  child: MissionScreen(),
                ),
              ),
            )
          : const UiIdentityScope(routeName: 'mission', child: MissionScreen()),
    ),
  );
}

final class _SponsoredLaunch implements MissionLaunchPort {
  final targets = <String>[];

  @override
  Future<void> launch({required String targetId, required String kind}) async {
    targets.add(targetId);
  }
}

final class _ScriptedMissions implements MissionsRepository {
  _ScriptedMissions(
    this._page, {
    this.byPlacement,
    this.claimResult,
    this.taskDetail,
  });

  final Result<MissionPage> _page;
  final MissionPage Function(String placement)? byPlacement;
  final Result<MissionOperation>? claimResult;
  final Result<MissionTaskDetail> Function(String id)? taskDetail;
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
  Future<Result<MissionPage>> page({String placement = 'mission'}) async =>
      byPlacement == null ? _page : Success(byPlacement!(placement));

  @override
  Future<Result<MissionFilterResult>> applyFilter({
    required String surface,
    required Map<String, List<String>> selection,
  }) => _unused();

  @override
  Future<Result<PartnerApp>> app(String id) => _unused();

  @override
  Future<Result<SurveyAttempt>> answerSurvey({
    required String attemptId,
    required String questionId,
    required String optionId,
    required String requestId,
  }) => _unused();

  @override
  Future<Result<CampaignDetail>> campaign(String id) => _unused();

  @override
  Future<Result<MissionOperation>> claim({
    required String rewardId,
    required String requestId,
  }) async {
    claims++;
    return claimResult ?? const Failure(BusinessFailure('unused'));
  }

  @override
  Future<Result<MissionFilterSchema>> filter(String surface) => _unused();

  @override
  Future<Result<MissionOperation>> joinCampaign({
    required String campaignId,
    required String requestId,
  }) => _unused();

  @override
  Future<Result<QaDetail>> qa(String id) => _unused();

  @override
  Future<Result<MissionQuestDetail>> quest(String id) => _unused();

  @override
  Future<Result<MissionTaskDetail>> task(String id) async =>
      taskDetail?.call(id) ?? const Failure(BusinessFailure('unused'));

  @override
  Future<Result<SurveyAttempt>> startSurvey({
    required String surveyId,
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

MissionPage _placementPage(String placement) {
  if (placement == 'games') {
    return const MissionPage(
      accountId: 'acc',
      placement: 'games',
      wallet: MissionWallet(points: 1, coins: 2),
      modules: [
        MissionTaskModule('quests', 'compact', [
          MissionTask(
            id: 'games-task',
            title: 'Games list',
            state: MissionTaskState.ready,
            rewardId: 'reward-games',
            rewardPoints: 10,
            progress: 1,
          ),
        ]),
      ],
    );
  }
  if (placement == 'ready') {
    return const MissionPage(
      accountId: 'acc',
      placement: 'ready',
      wallet: MissionWallet(points: 1, coins: 2),
      modules: [
        MissionTaskModule('ready', 'hero', [
          MissionTask(
            id: 'ready-task',
            title: 'Ready list',
            state: MissionTaskState.ready,
            rewardId: 'reward-ready',
            rewardPoints: 10,
            progress: 1,
          ),
        ]),
      ],
    );
  }
  return const MissionPage(
    accountId: 'acc',
    placement: 'mission',
    wallet: MissionWallet(points: 1, coins: 2),
    modules: [
      MissionCategoryModule('categories', 'hero', [
        MissionCategory(id: 'games', title: 'Games', badge: 1, progress: 0),
      ]),
      MissionTaskModule('ready', 'hero', [
        MissionTask(
          id: 'ready-task',
          title: 'Ready row',
          state: MissionTaskState.ready,
          rewardId: 'reward-ready',
          rewardPoints: 10,
          progress: 1,
        ),
      ]),
    ],
  );
}
