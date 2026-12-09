import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/tour/tour.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:mygame_p2e/shared/tour/tour_layout_scope.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';

Finder get _next => find.byWidgetPredicate(
  (widget) => widget is AppButton && widget.elementId == 'tour.games.next',
);
Finder get _skip => find.byWidgetPredicate(
  (widget) => widget is AppButton && widget.elementId == 'tour.games.skip',
);
Rect getHole(WidgetTester tester) =>
    tester.widget<TourSpotlight>(find.byType(TourSpotlight)).hole!;
double getOpacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find.byKey(const ValueKey('tour.games.message-fade')),
    )
    .opacity
    .value;

Future<(ProviderContainer, ScrollController, ScrollController, List<int>)> host(
  WidgetTester tester, {
  bool reduced = false,
  bool omitSecond = false,
  GlobalKey<NavigatorState>? navigatorKey,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 874);
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final container = ProviderContainer(
    overrides: [
      gamesTourAccountProvider.overrideWithValue(
        const AsyncData('motion-account'),
      ),
    ],
  );
  container
      .read(sessionControllerProvider.notifier)
      .update(SessionStatus.signedIn);
  addTearDown(container.dispose);
  final vertical = ScrollController();
  final horizontal = ScrollController(initialScrollOffset: 40);
  final builds = [0];
  addTearDown(vertical.dispose);
  addTearDown(horizontal.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        navigatorKey: navigatorKey,
        theme: AppThemeFactory.build(
          skin: productSkin,
          brightness: Brightness.dark,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(402, 874),
            disableAnimations: reduced,
          ),
          child: UiIdentityScope(
            routeName: 'test.tour',
            child: Scaffold(
              body: GamesTour(
                page: GamesTourPage.games,
                child: Builder(
                  builder: (context) {
                    builds[0]++;
                    return ListView(
                      controller: vertical,
                      scrollCacheExtent: TourLayoutScope.cacheExtentOf(context),
                      children: [
                        const SizedBox(height: 32),
                        const Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: SizedBox(
                            key: ValueKey('games.app-bar.bookmark'),
                            width: 402,
                            height: 260,
                          ),
                        ),
                        const SizedBox(height: 900),
                        if (!omitSecond)
                          SizedBox(
                            height: 88,
                            child: SingleChildScrollView(
                              controller: horizontal,
                              scrollDirection: Axis.horizontal,
                              child: const SizedBox(
                                width: 1600,
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: SizedBox(
                                    key: ValueKey('games.install.header'),
                                    width: 160,
                                    height: 88,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 400),
                        const Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: SizedBox(
                            key: ValueKey('games.app-bar.search'),
                            width: 120,
                            height: 160,
                          ),
                        ),
                        const SizedBox(height: 900),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (container, vertical, horizontal, builds);
}

Future<void> startNext(WidgetTester tester) async {
  await tester.tap(_next);
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets(
    'Games tour route cover cancels movement and returns to the same stop',
    (tester) async {
      final navigator = GlobalKey<NavigatorState>();
      final (_, vertical, _, _) = await host(tester, navigatorKey: navigator);
      await startNext(tester);
      await tester.pump(const Duration(milliseconds: 50));
      navigator.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('Covered route')),
        ),
      );
      await tester.pumpAndSettle();
      final stopped = vertical.offset;
      await tester.pump(const Duration(seconds: 1));
      expect(vertical.offset, stopped);
      navigator.currentState!.pop();
      await tester.pumpAndSettle();
      final strings = lookupAppLocalizations(const Locale('en'));
      expect(find.text(strings.gamesTour1Step1Title), findsOneWidget);
      expect(
        getHole(tester).overlaps(
          tester.getRect(find.byKey(const ValueKey('games.app-bar.bookmark'))),
        ),
        isTrue,
      );
      expect(getOpacity(tester), 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Games tour disposal cancels outstanding transition callbacks', (
    tester,
  ) async {
    await host(tester);
    await startNext(tester);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Games tour moves and resizes during scroll while each message fades',
    (tester) async {
      final (_, vertical, horizontal, builds) = await host(tester);
      final initial = getHole(tester);
      expect(initial.left, greaterThanOrEqualTo(HtmlJourneyTokens.trHoleEdge));
      expect(
        initial.right,
        lessThanOrEqualTo(402 - HtmlJourneyTokens.trHoleEdge),
      );
      expect(getOpacity(tester), 1);
      await startNext(tester);
      final stableBuilds = builds[0];
      await tester.pump(const Duration(milliseconds: 50));
      expect(getOpacity(tester), allOf(greaterThan(0), lessThan(1)));
      await tester.pump(const Duration(milliseconds: 175));
      final midway = getHole(tester);
      final middleOffset = vertical.offset;
      expect(midway.height, isNot(closeTo(initial.height, .01)));
      expect(midway.width, lessThan(initial.width));
      expect(midway.top, isNot(closeTo(initial.top, .01)));
      expect(middleOffset, greaterThan(0));
      expect(getOpacity(tester), 0);
      expect(tester.widget<AppButton>(_next).onPressed, isNull);
      expect(horizontal.offset, 40);
      expect(
        builds[0],
        stableBuilds,
        reason: 'Animation must not rebuild page content',
      );
      // Cross the native-scroll completion boundary explicitly. Rounding at
      // exactly450ms can defer its completion to the next test frame.
      await tester.pump(const Duration(milliseconds: 225, microseconds: 1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(getOpacity(tester), allOf(greaterThan(0), lessThan(1)));
      await tester.pumpAndSettle();
      expect(vertical.offset, greaterThan(middleOffset));
      expect(getHole(tester).height, lessThan(midway.height));
      expect(getOpacity(tester), 1);
      final anchor = tester.getRect(
        find.byKey(const ValueKey('games.install.header')),
      );
      expect(getHole(tester).overlaps(anchor), isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Games tour ignores repeated Next and Skip stops the active scroll',
    (tester) async {
      final (_, vertical, _, _) = await host(tester);
      final next = tester.widget<AppButton>(_next).onPressed!;
      await startNext(tester);
      next();
      next();
      expect(tester.widget<AppButton>(_next).onPressed, isNull);
      await tester.pump(const Duration(milliseconds: 40));
      final skip = tester.widget<AppButton>(_skip).onPressed!;
      skip();
      final stopped = vertical.offset;
      await tester.pumpAndSettle();
      expect(find.byType(TourSpotlight), findsNothing);
      expect(vertical.offset, stopped);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Games tour account switch cancels old motion without completing the new account',
    (tester) async {
      final (container, vertical, _, _) = await host(tester);
      await startNext(tester);
      await tester.pump(const Duration(milliseconds: 50));
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedOut);
      await tester.pumpAndSettle();
      final stopped = vertical.offset;
      await tester.pump(const Duration(seconds: 1));
      expect(vertical.offset, stopped);
      expect(find.byType(TourSpotlight), findsNothing);
      expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Games tour reduced motion resolves immediately and missing targets do not scan-scroll',
    (tester) async {
      final (_, vertical, _, _) = await host(
        tester,
        reduced: true,
        omitSecond: true,
      );
      final before = vertical.offset;
      await startNext(tester);
      await tester.pumpAndSettle();
      final strings = lookupAppLocalizations(const Locale('en'));
      expect(find.text(strings.gamesTour1Step3Title), findsOneWidget);
      expect(getOpacity(tester), 1);
      expect(vertical.offset, greaterThan(before));
      expect(
        getHole(tester).overlaps(
          tester.getRect(find.byKey(const ValueKey('games.app-bar.search'))),
        ),
        isTrue,
      );
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
    },
  );
}
