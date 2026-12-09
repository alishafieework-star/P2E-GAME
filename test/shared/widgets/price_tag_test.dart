import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/tokens/price_tag_tokens.dart';
import 'package:mygame_p2e/shared/widgets/price_tag.dart';
import 'package:p2e_design_system/design_system.dart';

// P5/FAM-11: Master Price Tag / Points 20078:366 (Dark).
Future<void> _mount(
  WidgetTester tester,
  Widget child, {
  bool fa = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      home: UiIdentityScope(
        routeName: 'test.price-tag',
        child: Localizations(
          locale: Locale(fa ? 'fa' : 'en'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: Directionality(
            textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
            child: Scaffold(
              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: child,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  expect(tester.takeException(), isNull);
}

Size _size(WidgetTester t) => t.getSize(find.byType(PriceTag));

void main() {
  const heights = {
    PriceTagSize.small: (24.0, 16.0, 26.0),
    PriceTagSize.medium: (28.0, 20.0, 30.0),
    PriceTagSize.large: (32.0, 24.0, 34.0),
  };

  for (final entry in heights.entries) {
    testWidgets('points heights ${entry.key.name}', (tester) async {
      for (final style in PriceTagStyle.values) {
        await _mount(
          tester,
          PriceTag(
            elementId: 'test.tag',
            amount: '+1,000',
            unit: 'pts',
            size: entry.key,
            style: style,
          ),
        );
        final expected = switch (style) {
          PriceTagStyle.pill || PriceTagStyle.overlay => entry.value.$1,
          PriceTagStyle.plain => entry.value.$2,
          PriceTagStyle.glass => entry.value.$3,
        };
        expect(_size(tester).height, expected, reason: style.name);
      }
    });
  }

  testWidgets('overlay is the Pill fill at overlayAlpha (D-452)', (
    tester,
  ) async {
    await _mount(
      tester,
      const PriceTag(
        elementId: 'test.tag',
        amount: '+1,000',
        unit: 'pts',
        style: PriceTagStyle.overlay,
      ),
    );
    final box = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((b) => b.decoration)
        .whereType<BoxDecoration>()
        .firstWhere((d) => d.color != null);
    expect(box.color!.a, closeTo(PriceTagTokens.overlayAlpha, 0.01));
  });

  testWidgets('medium pill EN width and identity', (tester) async {
    await _mount(
      tester,
      const PriceTag(elementId: 'test.tag', amount: '+1,000', unit: 'pts'),
    );
    final id = tester.widget<ElementIdentity>(find.byType(ElementIdentity));
    expect(id.fileKey, DesignSource.masterFileKey);
    expect(id.componentSetId, '20078:366');
    expect(id.variantId, '20288:91870');
    final amount = tester.widget<Text>(
      find.byKey(const ValueKey('price-tag-amount')),
    );
    expect(amount.style!.fontSize, 14);
    expect(amount.style!.height! * 14, closeTo(18, 0.001));
    expect(amount.style!.fontWeight, FontWeight.w600);
  });

  testWidgets('medium pill FA font 16, pads mirror, identity', (tester) async {
    await _mount(
      tester,
      const PriceTag(elementId: 'test.tag', amount: '+۱,۰۰۰', unit: 'امتیاز'),
      fa: true,
    );
    final amount = tester.widget<Text>(
      find.byKey(const ValueKey('price-tag-amount')),
    );
    expect(amount.style!.fontSize, 16);
    expect(amount.style!.letterSpacing, 0);
    final id = tester.widget<ElementIdentity>(find.byType(ElementIdentity));
    expect(id.variantId, '21033:63');
    // Icon sits at the start (right) edge with the 4px near pad.
    final host = tester.getRect(find.byType(PriceTag));
    final unit = tester.getRect(find.byKey(const ValueKey('price-tag-unit')));
    expect(unit.left - host.left, 8);
  });

  testWidgets('rial pill has no icon and 8px pads', (tester) async {
    await _mount(
      tester,
      const PriceTag(
        elementId: 'test.tag',
        amount: '+1,000',
        unit: 'IRR',
        type: PriceTagType.rial,
      ),
    );
    expect(_size(tester).height, 26);
    final host = tester.getRect(find.byType(PriceTag));
    final amount = tester.getRect(
      find.byKey(const ValueKey('price-tag-amount')),
    );
    expect(amount.left - host.left, 8);
    expect(
      tester.widget<ElementIdentity>(find.byType(ElementIdentity)).variantId,
      '20288:91999',
    );
  });

  testWidgets('coins type renders at the Master icon size', (tester) async {
    await _mount(
      tester,
      const PriceTag(
        elementId: 'test.tag',
        amount: '10',
        unit: 'coins',
        type: PriceTagType.coins,
      ),
    );
    expect(_size(tester).height, 28);
  });
}
