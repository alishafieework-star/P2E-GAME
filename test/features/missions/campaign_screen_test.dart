import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/games/games_data.dart';
import 'package:mygame_p2e/features/games/src/presentation/details/game_events_section.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_panel.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_receipt.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  for (final language in ['en', 'fa']) {
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'Game event opens Campaign and returns $language ${brightness.name} $scale×',
          (tester) => _checkGameEvent(tester, language, brightness, scale),
        );
      }
    }
  }

  testWidgets('Join becomes a full-width Continue that launches the game', (
    tester,
  ) async {
    final launch = _RecordingLaunch();
    final repository = _CampaignRepo();
    await tester.pumpWidget(_host(repository, launch));
    await tester.pumpAndSettle();
    final join = tester.getSize(
      find.widgetWithText(AppButton, 'Join Campaign'),
    );
    expect(join.width, greaterThan(300));
    final header = tester.widget<AppBarContent>(find.byType(AppBarContent));
    expect((header.configuration as BackAppBar).help!.onPressed, isNotNull);
    await tester.tap(find.text('Join Campaign'));
    await tester.pump();
    await tester.pump();
    expect(repository.joins, 1);
    expect(find.text('You joined the campaign'), findsOneWidget);
    expect(find.text('Continue campaign'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Join Campaign'), findsNothing);
    final cont = tester.getSize(
      find.widgetWithText(AppButton, 'Continue campaign'),
    );
    expect(cont.width, join.width);
    await tester.tap(find.text('Continue campaign'));
    await tester.pump();
    expect(launch.targetId, 'clash_royal');
    expect(repository.joins, 1);
  });

  testWidgets('an already joined campaign does not play the join again', (
    tester,
  ) async {
    final repository = _CampaignRepo(joined: true);
    await tester.pumpWidget(_host(repository, _RecordingLaunch()));
    await tester.pumpAndSettle();
    expect(find.text('Continue campaign'), findsOneWidget);
    expect(find.text('You joined the campaign'), findsNothing);
    expect(repository.joins, 0);
  });

  testWidgets('a rejected campaign join keeps the action available for retry', (
    tester,
  ) async {
    final pending = Completer<void>();
    final repository = _CampaignRepo()..firstJoin = pending.future;
    await tester.pumpWidget(_host(repository, _RecordingLaunch()));
    await tester.pumpAndSettle();
    final join = find.widgetWithText(AppButton, 'Join Campaign');
    await tester.tap(join);
    await tester.pump();
    expect(
      tester.widget<AppButton>(join).loadingSemanticsLabel,
      'Joining campaign',
    );
    expect(tester.widget<AppButton>(join).loading, isTrue);
    expect(repository.joins, 1);

    pending.complete();
    await tester.pumpAndSettle();
    expect(find.text("Couldn't join"), findsOneWidget);
    expect(find.text('Continue campaign'), findsNothing);
    expect(repository.joined, isFalse);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't join"), findsNothing);
    expect(find.text('Continue campaign'), findsOneWidget);
    expect(repository.joins, 2);
    expect(repository.requestIds, ['join-campaign-1', 'join-campaign-1']);
  });

  testWidgets('Campaign steps and the receipt render both server rewards', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        _CampaignRepo(
          content: const MissionCardContent(
            panels: [
              MissionPanelContent(
                title: 'A campaign step',
                description: '0 of 3',
                progress: 0,
                rewardPoints: 300,
                rewardTokens: 5,
              ),
            ],
            sections: [
              MissionSectionContent(
                title: '',
                presentation: MissionSectionPresentation.receipt,
                rewardLabel: 'Total reward',
                reward: '1,500 pts',
                rewardCashIrr: 20000,
              ),
            ],
          ),
        ),
        _RecordingLaunch(),
      ),
    );
    await tester.pumpAndSettle();
    final step = tester.widget<MissionRewardRow>(
      find.descendant(
        of: find.byKey(const ValueKey('missions.campaign.step:0')),
        matching: find.byType(MissionRewardRow),
      ),
    );
    expect(step.tokens, '+5 T');
    expect(step.points, '+300 pts');
    final receipt = find.byType(MissionReceipt);
    await tester.ensureVisible(receipt);
    expect(find.text('20,000 IRR', findRichText: true), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _checkGameEvent(
  WidgetTester tester,
  String language,
  Brightness brightness,
  double scale,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 874);
  addTearDown(tester.view.reset);
  const origin = '/games/game/clash_of_clans';
  final details = parseGameDetails(
    File('tool/fake_backend/fixtures/games/clash_of_clans.json')
        .readAsStringSync()
        .replaceAll('{{media}}', 'https://assets.example.test'),
  );
  final event = details.events.firstWhere((event) => event.campaignId != null);
  final repository = _CampaignRepo(
    content: const MissionCardContent(
      rows: [MissionDetailRow(label: 'Game', value: 'Clash of Clans')],
      panels: [
        MissionPanelContent(title: 'A campaign step', rewardPoints: 300),
      ],
    ),
  );
  final launch = _RecordingLaunch();
  final router = GoRouter(
    initialLocation: origin,
    routes: [
      GoRoute(
        path: origin,
        builder: (_, _) => UiIdentityScope(
          routeName: 'game.details',
          child: Scaffold(
            body: GameEventsSection(gameId: details.id, events: [event]),
          ),
        ),
      ),
      GoRoute(
        path: '/campaign/:id',
        builder: (_, state) => UiIdentityScope(
          routeName: 'missions.campaign',
          child: CampaignScreen(id: state.pathParameters['id']!),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  final container = ProviderContainer(
    overrides: [
      missionsRepositoryProvider.overrideWithValue(repository),
      missionLaunchPortProvider.overrideWithValue(launch),
      questBoardProvider.overrideWith(
        (_) async => const QuestBoard(attentionCount: 0, quests: []),
      ),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        locale: Locale(language),
        theme: AppThemeFactory.build(
          brightness: brightness,
          skin: productSkin,
        ).copyWith(splashFactory: InkRipple.splashFactory),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text(event.title));
  await tester.pumpAndSettle();
  final page = find.byType(CampaignScreen);
  expect(page, findsOneWidget);
  expect(router.state.uri.path, '/campaign/${event.campaignId}');
  expect(repository.reads, [event.campaignId]);
  final strings = AppLocalizations.of(tester.element(page));
  final join = find.text(strings.missionJoinCampaign);
  await tester.scrollUntilVisible(join, 120);
  await tester.tap(join);
  await tester.pumpAndSettle();
  expect(repository.joins, 1);
  expect(repository.reads, [event.campaignId, event.campaignId]);
  final continueButton = find.text(strings.missionContinueCampaign);
  await tester.scrollUntilVisible(continueButton, 120);
  await tester.tap(continueButton);
  await tester.pumpAndSettle();
  expect(launch.targetId, 'clash_royal');
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
  expect(page, findsNothing);
  expect(router.state.uri.path, origin);
  expect(find.text(event.title), findsOneWidget);
  expect(tester.takeException(), isNull);
}

Widget _host(MissionsRepository repository, MissionLaunchPort launch) {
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
    child: MaterialApp(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const UiIdentityScope(
        routeName: 'missions.campaign',
        child: CampaignScreen(id: 'campaign-1'),
      ),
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

final class _CampaignRepo implements MissionsRepository {
  _CampaignRepo({
    this.joined = false,
    this.content = const MissionCardContent(),
  });

  final MissionCardContent content;

  bool joined;
  var joins = 0;
  final reads = <String>[];
  final requestIds = <String>[];
  Future<void>? firstJoin;

  @override
  MissionWallet? get accountBalance => null;

  @override
  QuestBoard? get accountQuests => null;

  @override
  int get accountEpoch => 0;

  @override
  void clearAccount() {}

  @override
  Future<Result<CampaignDetail>> campaign(String id) async {
    reads.add(id);
    return Success(
      CampaignDetail(
        id: id,
        title: 'Hero campaign',
        joined: joined,
        launchTargetId: 'clash_royal',
        content: content,
      ),
    );
  }

  @override
  Future<Result<MissionOperation>> joinCampaign({
    required String campaignId,
    required String requestId,
  }) async {
    joins++;
    requestIds.add(requestId);
    if (firstJoin case final pending?) {
      firstJoin = null;
      await pending;
      return const Failure(BusinessFailure('join_unavailable'));
    }
    joined = true;
    return const Success(
      MissionOperation(
        requestId: 'join-campaign-1',
        status: MissionOperationStatus.succeeded,
        fresh: true,
        wallet: MissionWallet(points: 1, coins: 2),
        rewardPoints: 0,
      ),
    );
  }

  @override
  Future<Result<MissionPage>> page({String placement = 'mission'}) => _unused();

  @override
  Future<Result<MissionQuestDetail>> quest(String id) => _unused();

  @override
  Future<Result<MissionTaskDetail>> task(String id) => _unused();

  @override
  Future<Result<PartnerApp>> app(String id) => _unused();

  @override
  Future<Result<QaDetail>> qa(String id) => _unused();

  @override
  Future<Result<MissionFilterSchema>> filter(String surface) => _unused();

  @override
  Future<Result<MissionFilterResult>> applyFilter({
    required String surface,
    required Map<String, List<String>> selection,
  }) => _unused();

  @override
  Future<Result<MissionOperation>> claim({
    required String rewardId,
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
