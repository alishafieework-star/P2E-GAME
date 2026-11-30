import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  testWidgets('app header, launch, download and claim stay separate', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(402, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = _AppsRepo();
    final launch = _RecordingLaunch();
    final router = GoRouter(
      initialLocation: '/missions/apps',
      routes: [
        GoRoute(
          path: '/missions/apps',
          builder: (_, _) => const UiIdentityScope(
            routeName: 'missions.apps',
            child: AppsScreen(),
          ),
          routes: [
            GoRoute(
              path: ':id',
              builder: (_, state) => UiIdentityScope(
                routeName: 'missions.app',
                child: AppDetailScreen(id: state.pathParameters['id']!),
              ),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(_host(router, repository, launch));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Installed')).dy,
      lessThan(tester.getTopLeft(find.text('Available')).dy),
    );
    await tester.tap(find.text('Letter Burp'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/missions/apps/app-installed');
    expect(launch.targetId, isNull);
    expect(find.text('Support'), findsNothing);
    router.pop();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Open app'));
    await tester.tap(find.text('Open app'));
    await tester.pump();
    expect(launch.targetId, 'app-installed');
    expect(launch.kind, 'app');
    expect(router.state.uri.path, '/missions/apps');
    await tester.ensureVisible(find.text('Sign up'));
    await tester.tap(find.text('Sign up'));
    await tester.pump();
    expect(launch.targetId, 'app-web');
    expect(launch.kind, 'web');
    await tester.ensureVisible(find.text('Download'));
    await tester.tap(find.text('Download'));
    await tester.pump();
    await tester.pump();
    expect(repository.apps['app-downloadable']!.progress, 0);
    expect(find.text('Cancel'), findsOneWidget);
    await tester.ensureVisible(find.text('Cancel'));
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump();
    expect(
      repository.apps['app-downloadable']!.state,
      PartnerAppState.cancelled,
    );
    await tester.ensureVisible(find.text('Claim Reward'));
    await tester.tap(find.text('Claim Reward'));
    await tester.pump();
    await tester.pump();
    expect(repository.claims, 1);
    expect(find.text('+40 pts added to your account'), findsOneWidget);
    expect(find.text("Couldn't claim reward"), findsNothing);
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
  String? kind;

  @override
  Future<void> launch({required String targetId, required String kind}) async {
    this.targetId = targetId;
    this.kind = kind;
  }
}

final class _AppsRepo implements MissionsRepository {
  final apps = <String, PartnerApp>{
    'app-installed': const PartnerApp(
      id: 'app-installed',
      title: 'Letter Burp',
      state: PartnerAppState.installed,
      rewardId: 'reward-app',
      rewardPoints: 40,
    ),
    'app-web': const PartnerApp(
      id: 'app-web',
      title: 'Music Box',
      state: PartnerAppState.web,
    ),
    'app-downloadable': const PartnerApp(
      id: 'app-downloadable',
      title: 'Fit Steps',
      state: PartnerAppState.downloadable,
    ),
  };
  var claims = 0;

  MissionPage get _page => MissionPage(
    accountId: 'acc',
    placement: 'apps',
    wallet: const MissionWallet(points: 1, coins: 2),
    modules: [
      MissionAppModule('installed', 'hero', 'Installed', [
        apps['app-installed']!,
        apps['app-web']!,
      ]),
      MissionAppModule('available', 'hero', 'Available', [
        apps['app-downloadable']!,
      ]),
    ],
  );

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
      Success(_page);

  @override
  Future<Result<PartnerApp>> app(String id) async => Success(apps[id]!);

  @override
  Future<Result<PartnerApp>> startDownload(String id) async {
    final next = PartnerApp(
      id: id,
      title: apps[id]!.title,
      state: PartnerAppState.downloading,
      progress: 0,
    );
    apps[id] = next;
    return Success(next);
  }

  @override
  Future<Result<PartnerApp>> cancelDownload(String id) async {
    final next = PartnerApp(
      id: id,
      title: apps[id]!.title,
      state: PartnerAppState.cancelled,
    );
    apps[id] = next;
    return Success(next);
  }

  @override
  Future<Result<MissionOperation>> claim({
    required String rewardId,
    required String requestId,
  }) async {
    claims++;
    return const Success(
      MissionOperation(
        requestId: 'claim-reward-app',
        status: MissionOperationStatus.succeeded,
        fresh: true,
        wallet: MissionWallet(points: 41, coins: 2),
        rewardPoints: 40,
      ),
    );
  }

  @override
  Future<Result<MissionQuestDetail>> quest(String id) => _unused();

  @override
  Future<Result<MissionTaskDetail>> task(String id) => _unused();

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
  Future<Result<InviteDetail>> invite(String id) => _unused();

  @override
  Future<Result<SurveyAttempt>> surveyAttempt(String id) => _unused();

  Future<Result<T>> _unused<T>() async =>
      const Failure(BusinessFailure('unused'));
}
