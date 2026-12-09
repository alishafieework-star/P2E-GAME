import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/features/tour/tour.dart';
import 'package:mygame_p2e/features/tour/src/presentation/widgets/games_tour_message.dart';
import 'package:mygame_p2e/features/tour/src/presentation/widgets/source_tour_placement.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mygame_p2e/shared/tour/tour_replay.dart';
import 'package:mygame_p2e/features/tour/src/presentation/tokens/generated/mission_tours.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';

Finder action(String name) => find.byWidgetPredicate(
  (widget) => widget is AppButton && widget.elementId == 'tour.missions.$name',
);

String preference(String account) =>
    'pref.missionTour.${sha256.convert(utf8.encode(account))}.hub';

Future<(ProviderContainer, GoRouter, ScrollController)> host(
  WidgetTester tester, {
  bool reduced = false,
  bool ready = true,
  bool targets = true,
  String account = 'mission-tour-a',
  bool replay = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 874);
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [gamesTourAccountProvider.overrideWithValue(AsyncData(account))],
  );
  addTearDown(container.dispose);
  container
      .read(sessionControllerProvider.notifier)
      .update(SessionStatus.signedIn);
  if (replay) {
    container.read(sessionScopeProvider.notifier).advance(account);
    await container.read(tourReplayProvider(account).notifier).setEnabled(true);
  }
  final controller = ScrollController();
  addTearDown(controller.dispose);
  final router = GoRouter(
    initialLocation: '/missions',
    routes: [
      GoRoute(
        path: '/missions',
        builder: (_, _) => MissionHubTour(
          contentReady: ready,
          child: Scaffold(
            body: ListView(
              controller: controller,
              children: [
                SizedBox(
                  height: 2200,
                  child: targets
                      ? Stack(
                          children: [
                            for (final (target, rect) in const [
                              (
                                'missions.page.app-bar.history',
                                Rect.fromLTWH(290, 62, 48, 48),
                              ),
                              (
                                'missions.slider.hero',
                                Rect.fromLTWH(16, 180, 370, 180),
                              ),
                              (
                                'missions.sponsored.card',
                                Rect.fromLTWH(16, 461.5, 370, 274),
                              ),
                              (
                                'missions.categories',
                                Rect.fromLTWH(16, 810, 370, 540),
                              ),
                              (
                                'missions.ready.card:sample',
                                Rect.fromLTWH(16, 1410, 370, 312),
                              ),
                              (
                                'missions.waiting.card:sample',
                                Rect.fromLTWH(16, 1780, 370, 274),
                              ),
                            ])
                              Positioned.fromRect(
                                rect: rect,
                                child: SizedBox(key: ValueKey(target)),
                              ),
                          ],
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
      GoRoute(path: '/games', builder: (_, _) => const Scaffold()),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppThemeFactory.build(
          skin: productSkin,
          brightness: Brightness.dark,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            padding: const EdgeInsets.only(top: 54),
            disableAnimations: reduced,
          ),
          child: UiIdentityScope(routeName: 'test.mission-tour', child: child!),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (container, router, controller);
}

void main() {
  test('six source placements reproduce exact EN reference tip bounds', () {
    for (final source in MissionTourSources.hub) {
      final placement = SourceTourPlacement(
        hole: source.focus,
        source: source,
        direction: TextDirection.ltr,
      );
      expect(
        placement.getPositionForChild(const Size(402, 874), source.tip.size),
        source.tip.topLeft,
      );
    }
    final strings = lookupAppLocalizations(const Locale('en'));
    expect(missionHubTourStops(strings).first.$2, 'Shop history');
    expect(missionHubTourStops(strings).length, 6);
  });

  test('source tip placement mirrors and stays inside a small viewport', () {
    for (final source in MissionTourSources.hub) {
      final mirrored = Rect.fromLTWH(
        402 - source.focus.right,
        source.focus.top,
        source.focus.width,
        source.focus.height,
      );
      final placement = SourceTourPlacement(
        hole: mirrored,
        source: source,
        direction: TextDirection.rtl,
      );
      expect(
        placement.getPositionForChild(const Size(402, 874), source.tip.size).dx,
        402 - source.tip.right,
      );
      final constrained = placement.getConstraintsForChild(
        const BoxConstraints.tightFor(width: 280, height: 400),
      );
      final offset = placement.getPositionForChild(
        const Size(280, 400),
        Size(constrained.maxWidth, 340),
      );
      expect(offset.dx, greaterThanOrEqualTo(16));
      expect(offset.dy, greaterThanOrEqualTo(16));
      expect(offset.dy + 340, lessThanOrEqualTo(400 - 16));
    }
  });

  testWidgets('all six stops complete only Mission account preference', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await host(tester, reduced: true);
    final strings = lookupAppLocalizations(const Locale('en'));
    final stops = missionHubTourStops(strings);
    for (var index = 0; index < stops.length; index++) {
      expect(find.text(stops[index].$2), findsOneWidget);
      final spotlight = tester.widget<TourSpotlight>(
        find.byType(TourSpotlight),
      );
      // Control and section grey radii of the shared Master ring (D-403).
      expect(
        spotlight.radius,
        index == 0
            ? MissionTourSources.historyFocusGreyRadius
            : GamesComponentMetrics.tourFocusGreyRadius,
      );
      if (index == 0) {
        final identity = tester.widget<ElementIdentity>(
          find.byWidgetPredicate(
            (widget) =>
                widget is ElementIdentity &&
                widget.elementId == 'tour.missions.focus',
          ),
        );
        expect(identity.resolved['radius'], 17.5);
        expect(identity.variantId, '20047:302');
      }
      expect(tester.binding.transientCallbackCount, 0);
      await tester.tap(action('next'));
      await tester.pumpAndSettle();
    }
    expect(find.byType(TourSpotlight), findsNothing);
    final store = await SharedPreferences.getInstance();
    expect(store.getBool(preference('mission-tour-a')), isTrue);
    expect(store.getKeys(), {preference('mission-tour-a')});
    expect(tester.takeException(), isNull);
  });

  testWidgets('Skip persists across visits and is isolated by account', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await host(tester);
    expect(find.text('Shop history'), findsOneWidget);
    await tester.tap(action('skip'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    await host(tester);
    expect(find.text('Shop history'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await host(tester, account: 'mission-tour-b');
    expect(find.text('Shop history'), findsOneWidget);
  });

  testWidgets(
    'Settings replay overrides seen Mission once and preserves Home',
    (tester) async {
      const account = 'mission-tour-replay';
      SharedPreferences.setMockInitialValues({preference(account): true});
      final (container, router, _) = await host(
        tester,
        account: account,
        reduced: true,
        replay: true,
      );
      expect(find.text('Shop history'), findsOneWidget);
      await tester.tap(action('skip'));
      await tester.pumpAndSettle();
      final remaining = await container.read(
        tourReplayProvider(account).future,
      );
      expect(remaining.pending, isNot(contains(ReplayTourPage.missionHub)));
      expect(remaining.pending, contains(ReplayTourPage.home));

      router.go('/games');
      await tester.pumpAndSettle();
      router.go('/missions');
      await tester.pumpAndSettle();
      expect(find.byType(TourSpotlight), findsNothing);
    },
  );

  testWidgets('Next is locked during D-220 motion and Skip cancels it', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final (_, _, scroll) = await host(tester);
    await tester.tap(action('next'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.widget<AppButton>(action('next')).onPressed, isNull);
    final fade = tester.widget<FadeTransition>(
      find.byKey(const ValueKey('tour.missions.message-fade')),
    );
    expect(fade.opacity.value, allOf(greaterThan(0), lessThan(1)));
    await tester.tap(action('skip'));
    await tester.pumpAndSettle();
    final stopped = scroll.offset;
    await tester.pump(const Duration(seconds: 1));
    expect(scroll.offset, stopped);
    expect(find.byType(TourSpotlight), findsNothing);
  });

  testWidgets('leaving Mission cancels transition without consuming the tour', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final (_, router, _) = await host(tester);
    await tester.tap(action('next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    router.go('/games');
    await tester.pumpAndSettle();
    expect(find.byType(TourSpotlight), findsNothing);
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    expect(tester.takeException(), isNull);
  });

  for (final scenario in [(false, true), (true, false)]) {
    testWidgets('unready or absent targets preserve first visit $scenario', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await host(tester, ready: scenario.$1, targets: scenario.$2);
      expect(find.byType(TourSpotlight), findsNothing);
      expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
      expect(tester.binding.transientCallbackCount, 0);
    });
  }

  for (final language in ['en', 'fa']) {
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 2.0]) {
        for (final width in [320.0, 402.0, 700.0]) {
          testWidgets('six Hub tips fit $language $brightness $scale $width', (
            tester,
          ) async {
            tester.view.devicePixelRatio = 1;
            tester.view.physicalSize = Size(width, 874);
            addTearDown(tester.view.reset);
            final strings = lookupAppLocalizations(Locale(language));
            final stops = missionHubTourStops(strings);
            for (var step = 0; step < stops.length; step++) {
              await tester.pumpWidget(
                MaterialApp(
                  theme: AppThemeFactory.build(
                    skin: productSkin,
                    brightness: brightness,
                  ),
                  home: MediaQuery(
                    data: MediaQueryData(
                      size: Size(width, 874),
                      textScaler: TextScaler.linear(scale),
                    ),
                    child: Directionality(
                      textDirection: language == 'fa'
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      child: UiIdentityScope(
                        routeName: 'test.mission-tour-message',
                        child: Scaffold(
                          body: Center(
                            child: SizedBox(
                              width: width < 332 ? width - 32 : 300,
                              child: GamesTourMessage(
                                elementPrefix: 'tour.missions',
                                sourceNodeId:
                                    MissionTourSources.hub[step].tipNodeId,
                                title: stops[step].$2,
                                body: stops[step].$3,
                                step: step,
                                count: stops.length,
                                progressSize: GamesTourProgressSize.mission,
                                skipLabel: strings.onboardingSkip,
                                nextLabel: step == stops.length - 1
                                    ? strings.tourGotIt
                                    : strings.onboardingNext,
                                onSkip: () {},
                                onNext: () {},
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
              final progress = tester.getRect(
                find.byKey(const ValueKey('tour.missions.progress')),
              );
              final actions = tester.getRect(
                find.byKey(const ValueKey('tour.missions.actions')),
              );
              expect(progress.overlaps(actions), isFalse);
              expect(tester.takeException(), isNull);
            }
          });
        }
      }
    }
  }
}
