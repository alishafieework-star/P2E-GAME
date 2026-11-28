import 'dart:convert';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/platform/partner_web_app_page.dart';
import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/app/bootstrap.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/platform/dev_otp_transport.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/platform/transports.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_category_tile.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/preferences/device_preferences.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  testWidgets(
    'Mission authenticated live journey and source captures',
    (tester) => _journey(tester, binding, capture: true),
  );
  testWidgets(
    'Mission frame timings without screenshot surface conversion',
    (tester) => _journey(tester, binding, capture: false),
  );
  testWidgets('Mission games open details and return to the same list', (
    tester,
  ) async {
    final container = await _mountMission(tester);
    final router = container.read(appRouterProvider);
    final games = find.widgetWithText(MissionCategoryTile, 'Games');
    await tester.ensureVisible(games);
    await tester.tap(games);
    final allGames = find.text('All games');
    await _wait(tester, allGames);
    await tester.tap(allGames);

    final gameRow = find.text('Backgammon · 3 missions');
    final gameDetails = AppLocations.gameOn(
      AppLocations.missionGames,
      'backgammon',
    );
    for (var i = 0; i < 2; i++) {
      await _wait(tester, gameRow);
      await tester.ensureVisible(gameRow);
      await tester.tap(gameRow);
      await _wait(tester, find.byType(GameDetailsScreen));
      expect(router.state.uri.path, gameDetails);
      expect(tester.takeException(), isNull);
      router.pop();
      await _wait(tester, gameRow);
      expect(router.state.uri.path, AppLocations.missionGames);
    }
    expect(tester.takeException(), isNull);
  });
}

Future<ProviderContainer> _mountMission(WidgetTester tester) async {
  const config = AppConfig(
    environment: AppEnvironment.dev,
    backendMode: BackendMode.fake,
  );
  await startDevFakeStack(config);
  DevMissionsApi.debugReset();
  final transport = IoJsonTransport(cookies: MemorySessionCookieStore());
  addTearDown(transport.close);
  // Development test identity is issued by the actual mock auth endpoint.
  final auth = await IoDevOtpTransport.shared(transport).post(
    Uri.parse(config.fakeApiBase).resolve('auth/otp/verify'),
    jsonEncode({
      'challengeId': 'dev-challenge-1',
      'code': DevOtpApi.acceptedCode,
    }),
    null,
  );
  expect(auth.status, 200);
  await tester.pumpWidget(
    composeApp(
      config: config,
      providerOverrides: [
        jsonHttpTransportProvider.overrideWithValue(transport),
        sessionControllerProvider.overrideWith(_SignedInSession.new),
        devicePreferencesRepositoryProvider.overrideWithValue(
          EphemeralDevicePreferences(),
        ),
      ],
    ),
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(P2EApp)),
  );
  for (var i = 0; i < 60; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  final router = container.read(appRouterProvider);
  router.go(AppLocations.missions);
  await _wait(tester, find.text('QA Testing'));
  expect(find.byType(MissionCategoryTile), findsNWidgets(5));
  expect(tester.takeException(), isNull);
  return container;
}

Future<void> _journey(
  WidgetTester tester,
  IntegrationTestWidgetsFlutterBinding binding, {
  required bool capture,
}) async {
  final container = await _mountMission(tester);
  final router = container.read(appRouterProvider);
  final webFlight = container
      .read(missionLaunchPortProvider)
      .launch(targetId: 'app-fitsteps', kind: 'web');
  unawaited(webFlight);
  await _wait(tester, find.byType(PartnerWebAppPage));
  final web = tester.widget<PartnerWebAppPage>(find.byType(PartnerWebAppPage));
  expect(web.url.path, '/partner-apps/app-fitsteps.html');
  await tester.pump(const Duration(seconds: 2));
  // Android platform views are captured separately by the host via ADB.
  // Flutter's converted-surface screenshot channel stalls on this WebView.
  Navigator.of(tester.element(find.byType(PartnerWebAppPage))).pop();
  await webFlight;
  await tester.pump(const Duration(milliseconds: 600));

  // Warm the complete lazy page and finish one-time source sequences.
  for (var i = 0; i < 4; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -450));
    await tester.pump(const Duration(milliseconds: 300));
  }
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  for (var i = 0; i < 4; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, 450));
    await tester.pump(const Duration(milliseconds: 300));
  }
  await _performance(binding, capture, () async {
    for (var i = 0; i < 3; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -350));
      await tester.pump(const Duration(milliseconds: 600));
    }
    for (var i = 0; i < 3; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, 350));
      await tester.pump(const Duration(milliseconds: 600));
    }
  }, 'mission_scroll_profile');
  if (capture) await binding.convertFlutterSurfaceToImage();
  await tester.pump();
  if (capture) await binding.takeScreenshot('mission-root');

  final games = find.widgetWithText(MissionCategoryTile, 'Games');
  await tester.ensureVisible(games);
  await tester.pump();
  await tester.tap(games);
  await _wait(tester, find.text('All games'));
  if (capture) await binding.takeScreenshot('games');
  await tester.tap(find.text('All games'));
  await tester.pump(const Duration(milliseconds: 600));
  expect(router.state.uri.path, AppLocations.missionGames);
  if (capture) await binding.takeScreenshot('games-all');
  router.pop();
  await tester.pump(const Duration(milliseconds: 600));

  router.push(AppLocations.quest('railway_canyon'));
  await _wait(tester, find.text('Railway Canyon Master'));
  await tester.pump(const Duration(seconds: 3));
  if (capture) await binding.takeScreenshot('quest-active');
  router.pop();
  await tester.pump(const Duration(milliseconds: 600));
  router.push(AppLocations.quest('railway_canyon-completed'));
  await _wait(tester, find.text('Quest completed'));
  if (capture) await binding.takeScreenshot('quest-completed');
  router.pop();
  await tester.pump(const Duration(milliseconds: 600));
  router.push(AppLocations.missionWaiting);
  await _wait(tester, find.text('Waiting for Confirmation'));
  if (capture) await binding.takeScreenshot('waiting');
  router.pop();
  await tester.pump(const Duration(milliseconds: 600));

  router.push(AppLocations.missionReady);
  await _wait(
    tester,
    find.descendant(
      of: find.byWidgetPredicate(
        (w) => w is MissionScreen && w.placement == 'ready',
      ),
      matching: find.text('Claim Reward'),
    ),
  );
  for (var i = 0; i < 35; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  if (capture) await binding.takeScreenshot('ready');
  await tester.ensureVisible(find.text('Claim Reward').first);
  await tester.pump();
  await tester.tap(find.text('Claim Reward').first);
  await _wait(tester, find.text('+1,750 pts added to your account'));
  expect(DevMissionsApi.appliedClaims, 1);
  if (capture) await binding.takeScreenshot('claim');
  for (var i = 0; i < 50; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  router.pop();
  await tester.pump(const Duration(milliseconds: 600));

  router.push(AppLocations.missionApps);
  await _wait(tester, find.text('Your apps'));
  if (capture) await binding.takeScreenshot('apps');
  router.push(AppLocations.missionApp('app-installed'));
  await _wait(tester, find.text('About this app'));
  if (capture) await binding.takeScreenshot('app-detail');
  await _scrollTo(
    tester,
    find.byType(AppDetailScreen),
    find.text('How it works'),
  );
  if (capture) await binding.takeScreenshot('app-instructions');
  router.pop();
  await tester.pump(const Duration(milliseconds: 600));
  await container
      .read(missionsRepositoryProvider)
      .startDownload('app-downloading');
  router.push(AppLocations.missionApp('app-downloading'));
  await _wait(tester, find.text('Cancel'));
  if (capture) await binding.takeScreenshot('app-downloading');
  await _scrollTo(
    tester,
    find.byType(AppDetailScreen),
    find.widgetWithText(AppButton, 'Cancel'),
  );
  await tester.tap(find.widgetWithText(AppButton, 'Cancel'));
  await _wait(tester, find.text('Download'));
  expect(
    (await container.read(missionsRepositoryProvider).app('app-downloading')
            as Success<PartnerApp>)
        .value
        .state,
    PartnerAppState.cancelled,
  );
  if (capture) await binding.takeScreenshot('app-cancelled');
  router.pop();
  await tester.pump(const Duration(milliseconds: 600));
  router.pop();
  await tester.pump(const Duration(milliseconds: 600));

  router.push(AppLocations.missionQa);
  await _wait(tester, find.text('Grabby Crab beta'));
  if (capture) await binding.takeScreenshot('qa');
  await tester.tap(find.text('View Test').first);
  await _wait(tester, find.text('What to test'));
  if (capture) await binding.takeScreenshot('qa-detail');
  router.pop();
  await tester.pump(const Duration(milliseconds: 600));
  router.push(AppLocations.missionQaItem('qa-full'));
  await _wait(tester, find.text('Guaranteed max'));
  if (capture) await binding.takeScreenshot('qa-full');
  router.pop();
  await tester.pump(const Duration(milliseconds: 600));
  router.pop();
  await tester.pump(const Duration(milliseconds: 600));

  router.push(AppLocations.missionSurveys);
  await _wait(tester, find.text('In progress'));
  if (capture) await binding.takeScreenshot('surveys');
  router.push(AppLocations.missionSurveyIntro('survey-short'));
  await _wait(tester, find.text('Before you start'));
  if (capture) await binding.takeScreenshot('survey-intro');
  final start = find.widgetWithText(AppButton, 'Start Survey');
  await tester.ensureVisible(start);
  await tester.pump();
  await tester.tap(start);
  await _wait(tester, find.text('Often'));
  if (capture) await binding.takeScreenshot('survey-question');
  await tester.tap(find.text('Often'));
  await tester.pump();
  await tester.tap(find.text('Next'));
  await _wait(tester, find.text('Thanks for your answers'));
  expect(find.text('Claim Reward'), findsNothing);
  if (capture) await binding.takeScreenshot('survey-result');
  router.go(AppLocations.missions);
  await tester.pump(const Duration(milliseconds: 600));

  router.push(AppLocations.missionPlatform);
  await _wait(tester, find.text('New player journey'));
  for (var i = 0; i < 35; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  if (capture) await binding.takeScreenshot('platform');
  final profileLink = find.text('Complete your profile');
  await _scrollTo(tester, find.byType(PlatformScreen), profileLink);
  await tester.tap(profileLink);
  await _wait(tester, find.text('@Alex'));
  expect(find.byType(PlayerHubScreen), findsOneWidget);
  if (capture) await binding.takeScreenshot('profile');
  final playtime = find.text('On your way');
  await _scrollTo(tester, find.byType(PlayerHubScreen), playtime);
  await tester.tap(playtime);
  await _wait(tester, find.text('Grandmaster'));
  if (capture) await binding.takeScreenshot('profile-playtime');
  Navigator.of(
    tester.element(find.text('Grandmaster')),
    rootNavigator: true,
  ).pop();
  await tester.pump(const Duration(milliseconds: 600));
  final fourStars = find.bySemanticsLabel('4 stars');
  await _scrollTo(tester, find.byType(PlayerHubScreen), fourStars);
  await tester.tap(fourStars);
  await _wait(tester, find.text('Thanks for your review!!'));
  if (capture) await binding.takeScreenshot('profile-reviewed');
  await _scrollTo(
    tester,
    find.byType(PlayerHubScreen),
    find.text('Recently installed'),
  );
  await tester.drag(
    find
        .descendant(
          of: find.byType(PlayerHubScreen),
          matching: find.byType(ListView),
        )
        .first,
    const Offset(0, -300),
  );
  await tester.pump(const Duration(milliseconds: 900));
  if (capture) await binding.takeScreenshot('profile-installed');
  router.pop();
  await tester.pump(const Duration(milliseconds: 600));
  router.pop();
  await tester.pump(const Duration(milliseconds: 600));
  router.push(AppLocations.campaign('campaign-1'));
  await _wait(tester, find.text('Campaign steps'));
  if (capture) await binding.takeScreenshot('campaign');
  final join = find.widgetWithText(AppButton, 'Join Campaign');
  await _scrollTo(tester, find.byType(CampaignScreen), join);
  await tester.pump();
  await _performance(binding, capture, () async {
    await tester.tap(join);
    for (var i = 0; i < 55; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }, 'mission_confetti_profile');
  await _wait(tester, find.text('Continue campaign'));
  if (capture) await binding.takeScreenshot('campaign-joined');
  expect(DevMissionsApi.appliedClaims, 1);
  expect(tester.takeException(), isNull);
}

Future<void> _scrollTo(WidgetTester tester, Finder scope, Finder target) async {
  final scrollable = find
      .descendant(
        of: scope,
        matching: find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        ),
      )
      .first;
  await tester.scrollUntilVisible(target, 300, scrollable: scrollable);
  await tester.pump(const Duration(milliseconds: 600));
  await tester.ensureVisible(target);
  await tester.pump(const Duration(milliseconds: 600));
  expect(target.hitTestable(), findsWidgets);
}

Future<void> _wait(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) {
      await tester.pump(const Duration(milliseconds: 900));
      return;
    }
  }
  expect(finder, findsWidgets);
}

class _SignedInSession extends SessionController {
  @override
  SessionStatus build() => SessionStatus.signedIn;
}

Future<void> _performance(
  IntegrationTestWidgetsFlutterBinding binding,
  bool capture,
  Future<void> Function() body,
  String key,
) async {
  if (capture) {
    await body();
  } else {
    await binding.watchPerformance(body, reportKey: key);
  }
}
