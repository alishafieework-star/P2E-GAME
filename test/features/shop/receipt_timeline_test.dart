import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/receipt_confetti.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_receipt_machine.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_source_artwork.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  for (final succeeded in [true, false]) {
    testWidgets('receipt source timeline and CSS fade: success=$succeeded', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(402, 788);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: UiIdentityScope(
            routeName: 'receipt.timeline',
            child: Material(
              child: ShopReceiptMachine(slip: _slip(succeeded), copy: _copy),
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump();
      String phase() => tester
          .widgetList<ElementIdentity>(find.byType(ElementIdentity))
          .firstWhere((w) => w.componentId == 'shop.receipt-machine')
          .variants['phase']!;
      expect(phase(), 'processing');
      for (var elapsed = 50; elapsed <= 1100; elapsed += 50) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(phase(), 'printing');
      for (var elapsed = 1150; elapsed <= 2850; elapsed += 50) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(
        phase(),
        'done',
        reason: '1100ms processing + 1750ms print; no extra result frame.',
      );
      await tester.pump(const Duration(milliseconds: 150));
      final seal = find.byWidgetPredicate(
        (w) =>
            w is SourceShopIcon &&
            w.artwork ==
                (succeeded
                    ? ShopSourceArtwork.success
                    : ShopSourceArtwork.failure),
      );
      final opacity = tester
          .widgetList<Opacity>(
            find.ancestor(of: seal, matching: find.byType(Opacity)),
          )
          .map((w) => w.opacity)
          .toList();
      // Original CSS transition: opacity .3s (default cubic-bezier(.25,.1,.25,1)).
      expect(opacity, contains(closeTo(.802403, .001)));
      final confetti = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is ReceiptConfettiPainter,
      );
      if (succeeded) {
        expect(
          (tester.widget<CustomPaint>(confetti).painter
                  as ReceiptConfettiPainter)
              .particles
              .length,
          160,
        );
      } else {
        expect(confetti, findsNothing);
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });
  }
}

const _copy = ShopReceiptCopy(
  buy: 'Buy',
  processing: 'Processing your order',
  printing: 'Printing your receipt',
  complete: 'Order complete',
  failed: 'Order failed',
  brand: 'My Game',
  title: 'Title',
  subtotal: 'Subtotal',
  tax: 'Tax 10%',
  total: 'TOTAL PAID',
  order: 'Order',
  method: 'Payment Method',
  date: 'Date',
  status: 'Status',
  save: 'Save Receipt',
  close: 'Close',
);
ShopReceiptSlip _slip(bool succeeded) => ShopReceiptSlip(
  succeeded: succeeded,
  points: false,
  emphasis: '220',
  kind: 'Coin',
  priceLabel: 'Total Price',
  price: '20,000',
  unit: 'IRR',
  reward: '+25',
  rewardUnit: 'T',
  headline: succeeded ? 'Payment confirmed' : 'Payment failed',
  detail: 'Receipt timeline',
  bonus: '+20 Bonus',
  subtotal: '19,500 IRR',
  tax: '500 IRR',
  total: '20,000 IRR',
  orderId: 'MG-635306',
  methodValue: 'Bank Card 6037 •••• 5046',
  date: '13 Nov 2026 • 14:26',
  status: succeeded ? 'Success' : 'Failed',
);
