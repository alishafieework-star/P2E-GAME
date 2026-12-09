import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/bottom_cta.dart';
import 'package:mygame_p2e/shared/widgets/details_card.dart';
import 'package:mygame_p2e/shared/widgets/price_tag.dart';
import 'package:p2e_design_system/design_system.dart';

// P5/FAM-18: Master Details Card 20207:2683, Receipt Card 20278:86 and
// Bottom CTA 21056:320 (Dark).
Future<void> _mount(
  WidgetTester tester,
  Widget child, {
  bool fa = false,
  double width = 370,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      home: UiIdentityScope(
        routeName: 'test.details',
        child: Localizations(
          locale: Locale(fa ? 'fa' : 'en'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: Directionality(
            textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
            child: Scaffold(
              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: SizedBox(width: width, child: child),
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

List<DetailsCardRow> get _rows => [
  for (var i = 1; i <= 6; i++)
    DetailsCardRow(
      label: 'Label $i',
      value: 'Value',
      note: i <= 4 ? 'Value $i Note' : null,
      unit: 'pts',
    ),
];

List<Widget> get _prices => const [
  PriceTag(
    elementId: 'test.p1',
    amount: '290',
    unit: 'pts',
    size: PriceTagSize.small,
  ),
  PriceTag(
    elementId: 'test.p2',
    amount: '20,000',
    unit: 'IRR',
    type: PriceTagType.rial,
    size: PriceTagSize.small,
  ),
];

void main() {
  for (final fa in [false, true]) {
    final lang = fa ? 'FA' : 'EN';

    testWidgets('details card height and identity $lang', (tester) async {
      await _mount(
        tester,
        DetailsCard(
          elementId: 'test.details',
          rows: _rows,
          footerLabel: 'Reward',
          footerPrices: _prices,
          orLabel: 'or',
        ),
        fa: fa,
      );
      expect(tester.getSize(find.byType(DetailsCard)).height, 256);
      final id = tester.widget<ElementIdentity>(
        find.byType(ElementIdentity).first,
      );
      expect(id.fileKey, DesignSource.masterFileKey);
      expect(id.componentSetId, '20207:2683');
      expect(id.variantId, fa ? '21056:56' : '20207:2600');
      final value = tester.widget<Text>(
        find.byKey(const ValueKey('details-value')).first,
      );
      expect(value.style!.fontSize, fa ? 16 : 14);
      final host = tester.getRect(find.byType(DetailsCard));
      final label = tester.getRect(
        find.byKey(const ValueKey('details-label')).first,
      );
      // 12 card padding + 8 rows padding on the start side.
      expect(fa ? host.right - label.right : label.left - host.left, 20);
    });

    testWidgets('receipt card height, bright id and notches $lang', (
      tester,
    ) async {
      await _mount(
        tester,
        ReceiptCard(
          elementId: 'test.receipt',
          rows: _rows,
          surface: DetailsCardSurface.bright,
          footerLabel: 'Total Price',
          footerPrices: _prices,
          orLabel: 'or',
        ),
        fa: fa,
      );
      expect(tester.getSize(find.byType(ReceiptCard)).height, fa ? 280 : 278);
      final id = tester.widget<ElementIdentity>(
        find.byType(ElementIdentity).first,
      );
      expect(id.componentSetId, '20278:86');
      expect(id.variantId, fa ? '21058:73056' : '20278:175');
    });

    testWidgets('bottom cta pair order $lang', (tester) async {
      await _mount(
        tester,
        const BottomCta(
          elementId: 'test.cta',
          secondary: SizedBox(key: ValueKey('sec'), width: 80, height: 46),
          primary: SizedBox(key: ValueKey('pri'), height: 46),
        ),
        fa: fa,
        width: 402,
      );
      final sec = tester.getRect(find.byKey(const ValueKey('sec')));
      final pri = tester.getRect(find.byKey(const ValueKey('pri')));
      final host = tester.getRect(find.byType(BottomCta));
      expect(host.height, 78);
      expect(pri.width, 402 - 16 * 2 - 12 - 80);
      expect(fa ? sec.left > pri.left : sec.left < pri.left, isTrue);
      expect(
        tester.widget<ElementIdentity>(find.byType(ElementIdentity)).variantId,
        fa ? '21056:291' : '19856:37751',
      );
    });
  }

  testWidgets('details card without footer hides cut line', (tester) async {
    await _mount(
      tester,
      DetailsCard(elementId: 'test.details', rows: _rows.take(2).toList()),
    );
    expect(find.byKey(const ValueKey('details-cut-line')), findsNothing);
  });
}
