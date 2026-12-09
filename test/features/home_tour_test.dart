import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/tour/src/presentation/home_tour.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/preferences/device_preferences.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:mygame_p2e/shared/tour/tour_replay.dart';
import 'package:mygame_p2e/shared/tour/tour_target.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';

/// Slots on a scrolling page, like Home. [featuredHeight] stands for "today's
/// game is different": the frame must follow the slot, not the content.
class _Page extends StatelessWidget {
  const _Page({required this.featuredHeight, this.allStops = false});
  final double featuredHeight;
  final bool allStops;

  @override
  Widget build(BuildContext context) {
    Widget box(String id, double h) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: TourTarget(
        id: id,
        child: Container(
          key: ValueKey('slot.$id'),
          height: h,
          color: const Color(0xFF334455),
        ),
      ),
    );
    return Stack(
      children: [
        ListView(
          children: [
            if (allStops) ...[
              box('stories', 80),
              box('events', 80),
              box('sponsored', 80),
            ],
            box('score', 160),
            if (allStops) box('reels', 80),
            box('featured', featuredHeight),
            if (allStops) ...[box('competition', 80), box('streak', 80)],
            const SizedBox(height: 700),
            box('quests', 120),
            const SizedBox(height: 900),
          ],
        ),
        if (allStops)
          Align(alignment: Alignment.bottomCenter, child: box('navigator', 56)),
        const HomeTour(),
      ],
    );
  }
}

/// Like Home: the score slot lives inside a horizontal shelf, the quests
/// slot further down the vertical list. The tour must scroll the page and
/// never the shelf.
class _ShelfPage extends StatelessWidget {
  const _ShelfPage({required this.shelf});
  final ScrollController shelf;

  @override
  Widget build(BuildContext context) {
    Widget box(String id, double h, {double? width}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: TourTarget(
        id: id,
        child: Container(
          key: ValueKey('slot.$id'),
          width: width,
          height: h,
          color: const Color(0xFF334455),
        ),
      ),
    );
    return Stack(
      children: [
        ListView(
          children: [
            SingleChildScrollView(
              controller: shelf,
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  box('score', 160, width: 320),
                  const SizedBox(width: 800),
                ],
              ),
            ),
            const SizedBox(height: 500),
            box('featured', 200),
            const SizedBox(height: 700),
            box('quests', 120),
            const SizedBox(height: 900),
          ],
        ),
        const HomeTour(),
      ],
    );
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  Locale locale = const Locale('en'),
  double width = 402,
  double scale = 1,
  bool firstRun = true,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 874);
  addTearDown(tester.view.reset);
  addTearDown(TourTarget.contexts.clear);
  final prefs = EphemeralDevicePreferences()
    ..value = DevicePreferences(
      onboardingSeen: true,
      homeTourPending: firstRun,
    );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [devicePreferencesRepositoryProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: UiIdentityScope(
          routeName: 'shell',
          child: Scaffold(body: page),
        ),
      ),
    ),
  );
}

Future<void> _host(WidgetTester tester, double featuredHeight) =>
    _pump(tester, _Page(featuredHeight: featuredHeight));

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 60; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Rect _hole(WidgetTester tester) =>
    tester.widget<TourSpotlight>(find.byType(TourSpotlight)).hole!;

Rect _slot(WidgetTester tester, String id) =>
    tester.getRect(find.byKey(ValueKey('slot.$id')));

void main() {
  testWidgets('Home consumes its replay independently of onboarding', (
    tester,
  ) async {
    const account = 'home-replay';
    await _pump(tester, const _Page(featuredHeight: 200), firstRun: false);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeTour)),
    );
    container.read(sessionScopeProvider.notifier).advance(account);
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
    await container.read(tourReplayProvider(account).notifier).setEnabled(true);
    await _settle(tester);
    expect(find.byType(TourSpotlight), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tour.skip')));
    await _settle(tester);
    expect(find.byType(TourSpotlight), findsNothing);
    final remaining = await container.read(tourReplayProvider(account).future);
    expect(remaining.pending, isNot(contains(ReplayTourPage.home)));
    expect(remaining.pending, contains(ReplayTourPage.games));
    expect(
      (await container.read(devicePreferencesProvider.future)).homeTourPending,
      isFalse,
    );
  });

  testWidgets('Persian tour advances through every visible target and closes', (
    tester,
  ) async {
    await _pump(
      tester,
      const _Page(featuredHeight: 200, allStops: true),
      locale: const Locale('fa'),
    );
    await _settle(tester);
    // This fixture has no AppBarAnchors.wallet; Home correctly skips that stop.
    for (final stop in tourStops.where(
      (stop) => !const {'account', 'wallet', 'help'}.contains(stop.id),
    )) {
      expect(_hole(tester).overlaps(_slot(tester, stop.id)), isTrue);
      await tester.tap(find.byKey(const ValueKey('tour.next')));
      await _settle(tester);
      expect(tester.takeException(), isNull);
    }
    expect(find.byType(TourSpotlight), findsNothing);
  });

  testWidgets('Persian tour announces progress with Persian digits', (
    tester,
  ) async {
    await _pump(
      tester,
      const _Page(featuredHeight: 200),
      locale: const Locale('fa'),
      width: 320,
      scale: 2,
    );
    await _settle(tester);

    // Account, wallet and help use app-bar anchors this fixture does not mount.
    expect(find.bySemanticsLabel('مرحلهٔ ۷ از ۱۳'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('frame hugs the slot, follows it, and tracks scrolled targets', (
    tester,
  ) async {
    await _host(tester, 200);
    await _settle(tester);

    // The first mounted stop is the points card.
    var slot = _slot(tester, 'score');
    var hole = _hole(tester);
    expect(hole.top, closeTo(slot.top - HtmlJourneyTokens.trPadCard, 1));
    expect(hole.bottom, closeTo(slot.bottom + HtmlJourneyTokens.trPadCard, 1));

    await tester.tap(find.text('Next'));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    slot = _slot(tester, 'featured');
    hole = _hole(tester);
    expect(hole.top, closeTo(slot.top - HtmlJourneyTokens.trPad, 1));
    expect(hole.height, closeTo(slot.height + 2 * HtmlJourneyTokens.trPad, 1));
    expect(find.text('Featured game'), findsOneWidget);
  });

  testWidgets(
    'slots inside a horizontal shelf scroll the page, never the shelf',
    (tester) async {
      final shelf = ScrollController();
      addTearDown(shelf.dispose);
      await _pump(tester, _ShelfPage(shelf: shelf));
      await _settle(tester);

      // The tour starts on the score slot inside the shelf.
      expect(shelf.offset, 0);
      var slot = _slot(tester, 'score');
      expect(
        _hole(tester).top,
        closeTo(slot.top - HtmlJourneyTokens.trPadCard, 2),
      );

      // Next reaches Featured. Leaving the shelf must not drag it; the
      // vertical list may recycle the shelf once Featured is on screen.
      var drifted = false;
      void watch() {
        if (shelf.hasClients && shelf.offset != 0) drifted = true;
      }

      shelf.addListener(watch);
      addTearDown(() => shelf.removeListener(watch));
      await tester.tap(find.text('Next'));
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(drifted, isFalse);
      if (shelf.hasClients) expect(shelf.offset, 0);
      slot = _slot(tester, 'featured');
      expect(_hole(tester).top, closeTo(slot.top - HtmlJourneyTokens.trPad, 2));

      // Next to the quests slot: the page scrolls further down. The ListView
      // may have recycled the shelf by now, so only assert it when mounted.
      await tester.tap(find.text('Next'));
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      if (shelf.hasClients) expect(shelf.offset, 0);
      slot = _slot(tester, 'quests');
      final hole = _hole(tester);
      expect(hole.top, closeTo(slot.top - HtmlJourneyTokens.trPad, 2));
      expect(hole.bottom, lessThanOrEqualTo(874.0));
    },
  );
}
