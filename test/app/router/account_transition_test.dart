import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/router/account_transition.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_sheet_host.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';

void main() {
  const body = ValueKey('body');
  const bar = ValueKey('bar');
  const menu = ValueKey('menu');
  for (final reduced in [false, true]) {
    testWidgets(
      'source-specific surface reuses shared Sheet motion reduced=$reduced',
      (tester) async {
        final nav = await _mount(tester, reduced: reduced);
        const content = ValueKey('source-surface');
        nav.push(
          PageRouteBuilder<void>(
            opaque: false,
            transitionDuration: reduced
                ? Duration.zero
                : HtmlJourneyTokens.sheetEnter,
            reverseTransitionDuration: reduced
                ? Duration.zero
                : HtmlJourneyTokens.sheetExit,
            transitionsBuilder: (context, animation, _, child) =>
                AppSheet.routeTransition(context, animation, child),
            pageBuilder: (_, _, _) => const AccountSheetHost(
              child: SizedBox(height: 214, width: 402, key: content),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        final entering = tester.getTopLeft(find.byKey(content));
        await tester.pumpAndSettle();
        final settled = tester.getTopLeft(find.byKey(content));
        expect(entering.dx, settled.dx);
        expect(entering.dy, reduced ? settled.dy : greaterThan(settled.dy));
        nav.pop();
        await tester.pump();
        if (!reduced) {
          await tester.pump(const Duration(milliseconds: 120));
          expect(
            tester.getTopLeft(find.byKey(content)).dy,
            greaterThan(settled.dy),
          );
        }
        await tester.pumpAndSettle();
        expect(find.byKey(content), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
  for (final direction in TextDirection.values) {
    testWidgets('Account uses HTML push and Back in $direction', (
      tester,
    ) async {
      final nav = await _mount(tester, direction: direction);
      nav.push(
        AccountMenuTransitionPage(
          child: const ColoredBox(key: menu, color: Colors.black),
        ).createRoute(nav.context),
      );
      await tester.pumpAndSettle();
      final before = tester.getTopLeft(find.byKey(menu));

      final route = const AccountContentPage(
        child: _Destination(body, bar),
      ).createRoute(nav.context) as TransitionRoute<void>;
      nav.push(route);
      await tester.pump();
      expect(route.transitionDuration, const Duration(milliseconds: 560));
      expect(
        route.reverseTransitionDuration,
        const Duration(milliseconds: 380),
      );
      await tester.pump(const Duration(milliseconds: 30));
      _expectOpaqueAccountSurface(tester);
      final sign = direction == TextDirection.ltr ? 1 : -1;
      expect(
        tester.getTopLeft(find.byKey(body)).dx,
        closeTo(sign * HtmlJourneyTokens.pgInShift, 0.1),
      );
      expect(tester.getTopLeft(find.byKey(bar)).dx, 0);
      await tester.pump(const Duration(milliseconds: 120));
      _expectOpaqueAccountSurface(tester);
      expect(
        tester.getTopLeft(find.byKey(body)).dx * sign,
        inExclusiveRange(0, HtmlJourneyTokens.pgInShift),
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byKey(body)).dx, 0);

      nav.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      _expectOpaqueAccountSurface(tester);
      expect(tester.getTopLeft(find.byKey(body)).dx * sign, greaterThan(0));
      await tester.pumpAndSettle();
      expect(find.byKey(body), findsNothing);
      expect(tester.getTopLeft(find.byKey(menu)), before);
    });
  }

  testWidgets('Account navigation is immediate in Reduced Motion', (
    tester,
  ) async {
    final nav = await _mount(tester, reduced: true);
    final route = const AccountContentPage(
      child: _Destination(body, bar),
    ).createRoute(nav.context) as TransitionRoute<void>;
    nav.push(route);
    await tester.pump();
    expect(route.transitionDuration, Duration.zero);
    expect(route.reverseTransitionDuration, Duration.zero);
    expect(tester.getTopLeft(find.byKey(body)).dx, 0);
    nav.pop();
    await tester.pump();
    expect(find.byKey(body), findsNothing);
  });

  testWidgets('Router-owned AppSheet moves its surface vertically', (
    tester,
  ) async {
    final nav = await _mount(tester);
    const content = ValueKey('sheet-content');
    nav.push(
      PageRouteBuilder<void>(
        opaque: false,
        transitionDuration: HtmlJourneyTokens.sheetEnter,
        reverseTransitionDuration: HtmlJourneyTokens.sheetExit,
        transitionsBuilder: (context, animation, _, sheet) =>
            AppSheet.routeTransition(context, animation, sheet),
        pageBuilder: (_, _, _) => UiIdentityScope(
          routeName: 'account.help',
          child: Builder(
            builder: (context) => AppSheet(
              elementId: 'account.help.sheet',
              runtimeLocator: UiIdentityScope.resolve(context),
              child: const SizedBox(height: 120, key: content),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final entering = tester.getTopLeft(find.byKey(content));
    await tester.pumpAndSettle();
    final settled = tester.getTopLeft(find.byKey(content));
    expect(entering.dx, settled.dx);
    expect(entering.dy, greaterThan(settled.dy));
    nav.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.getTopLeft(find.byKey(content)).dy, greaterThan(settled.dy));
    await tester.pumpAndSettle();
    expect(find.byKey(content), findsNothing);
  });
}

void _expectOpaqueAccountSurface(WidgetTester tester) {
  final backdrop = tester.widget<ColoredBox>(
    find.ancestor(
      of: find.byType(_Destination),
      matching: find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.child is PageMotionScope,
      ),
    ),
  );
  final context = tester.element(find.byType(_Destination));
  final surface = SkinTheme.of(context)
      .valuesFor(Theme.of(context).brightness)
      .color('Surface/Base');
  expect(backdrop.color, surface);
}

class _Destination extends StatelessWidget {
  const _Destination(this.bodyKey, this.barKey);
  final Key bodyKey, barKey;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      PageBarMotion(
        child: SizedBox(key: barKey, height: 40, width: double.infinity),
      ),
      Expanded(
        child: PageBodyMotion(child: SizedBox.expand(key: bodyKey)),
      ),
    ],
  );
}

Future<NavigatorState> _mount(
  WidgetTester tester, {
  TextDirection direction = TextDirection.ltr,
  bool reduced = false,
}) async {
  final key = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    MaterialApp(
      navigatorKey: key,
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      builder: (context, child) => Directionality(
        textDirection: direction,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
          child: child!,
        ),
      ),
      home: const SizedBox.expand(),
    ),
  );
  return key.currentState!;
}
