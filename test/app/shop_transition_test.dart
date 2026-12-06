import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/router/shop_transition.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('View All slides forward and back in $direction', (
      tester,
    ) async {
      final context = await _pump(tester, direction: direction);
      Navigator.of(context).push(
        const ShopTransitionPage(child: SizedBox.expand(key: Key('catalog')))
            .createRoute(context),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final catalog = find.byKey(const Key('catalog'));
      final incoming = tester.getTopLeft(catalog).dx;
      expect(incoming.abs(), greaterThan(0));
      expect(incoming.abs(), lessThan(800));
      expect(incoming.sign, direction == TextDirection.ltr ? 1 : -1);
      final route = ModalRoute.of(tester.element(catalog))!;
      expect(route.transitionDuration, ShopTransitionPage.duration);
      expect(route.reverseTransitionDuration, ShopTransitionPage.duration);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(catalog).dx, 0);

      Navigator.of(tester.element(catalog)).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final outgoing = tester.getTopLeft(catalog).dx;
      expect(outgoing.abs(), greaterThan(0));
      expect(outgoing.abs(), lessThan(800));
      expect(outgoing.sign, direction == TextDirection.ltr ? 1 : -1);
      await tester.pumpAndSettle();
      expect(catalog, findsNothing);
      expect(find.byKey(const Key('store')), findsOneWidget);
    });
  }

  testWidgets('Reduced Motion skips View All push and pop', (tester) async {
    final context = await _pump(tester, reduced: true);
    Navigator.of(context).push(
      const ShopTransitionPage(child: SizedBox.expand(key: Key('catalog')))
          .createRoute(context),
    );
    await tester.pump();
    final catalog = find.byKey(const Key('catalog'));
    final route = ModalRoute.of(tester.element(catalog))!;
    expect(route.transitionDuration, Duration.zero);
    expect(route.reverseTransitionDuration, Duration.zero);
    expect(tester.getTopLeft(catalog).dx, 0);
    Navigator.of(tester.element(catalog)).pop();
    await tester.pumpAndSettle();
    expect(catalog, findsNothing);
    expect(find.byKey(const Key('store')), findsOneWidget);
  });

  testWidgets('a translucent sheet does not slide the shop page', (
    tester,
  ) async {
    final context = await _pump(tester);
    Navigator.of(context).push(
      const ShopTransitionPage(child: SizedBox.expand(key: Key('catalog')))
          .createRoute(context),
    );
    await tester.pumpAndSettle();
    final catalog = find.byKey(const Key('catalog'));
    expect(tester.getTopLeft(catalog).dx, 0);

    Navigator.of(tester.element(catalog)).push(
      PageRouteBuilder<void>(
        opaque: false,
        pageBuilder: (_, _, _) => const SizedBox.expand(key: Key('sheet')),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getTopLeft(catalog).dx, 0);
    expect(find.byKey(const Key('sheet')), findsOneWidget);
  });
}

Future<BuildContext> _pump(
  WidgetTester tester, {
  TextDirection direction = TextDirection.ltr,
  bool reduced = false,
}) async {
  tester.view.physicalSize = const Size(800, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  late BuildContext store;
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
        child: Directionality(textDirection: direction, child: child!),
      ),
      home: Builder(
        builder: (context) {
          store = context;
          return const SizedBox.expand(key: Key('store'));
        },
      ),
    ),
  );
  return store;
}
