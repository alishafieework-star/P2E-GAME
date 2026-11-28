import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_receipt_machine.dart';
import 'package:p2e_design_system/design_system.dart';

const _copy = ShopReceiptCopy(
  buy: 'Buy',
  processing: 'Processing',
  printing: 'Printing',
  complete: 'Complete',
  failed: 'Failed',
  brand: 'My Game',
  title: 'Title',
  subtotal: 'Subtotal',
  tax: 'Tax',
  total: 'TOTAL',
  order: 'Order',
  method: 'Method',
  date: 'Date',
  status: 'Status',
  save: 'Save Receipt',
  close: 'Close',
  exportError: 'Export failed',
);
const _slip = ShopReceiptSlip(
  succeeded: true,
  points: false,
  emphasis: '220',
  kind: 'Coin',
  priceLabel: 'Total Price',
  price: '20,000',
  unit: 'IRR',
  reward: '+25',
  rewardUnit: 'T',
  headline: 'Payment confirmed',
  detail: 'Coins added',
  bonus: '+20 Bonus',
  subtotal: '19,500 IRR',
  tax: '500 IRR',
  total: '20,000 IRR',
  orderId: 'MG-635306',
  methodValue: 'Wallet',
  date: '13 Nov 2026',
  status: 'Success',
);

void main() {
  testWidgets(
    'export contains the entire 304px paper at 3x with transparent cut',
    (tester) async {
      tester.view.physicalSize = const Size(402, 946);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final exported = Completer<Uint8List>();
      await tester.pumpWidget(
        _host(
          ShopReceiptMachine(
            slip: _slip,
            copy: _copy,
            onExport: (bytes, origin) async {
              expect(origin.width, 304);
              expect(origin.height, greaterThan(300));
              exported.complete(bytes);
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final element in find.byType(Image).evaluate()) {
        await tester.runAsync(
          () => precacheImage((element.widget as Image).image, element),
        );
      }
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Save Receipt'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Receipt'));
      await tester.pump();
      expect(
        tester
            .widget<AppButton>(
              find.byWidgetPredicate(
                (w) => w is AppButton && w.elementId == 'shop.receipt.save',
              ),
            )
            .loading,
        isTrue,
      );
      for (var i = 0; i < 30 && !exported.isCompleted; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      await tester.runAsync(() async {
        final bytes = await exported.future.timeout(
          const Duration(seconds: 10),
        );
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        try {
          expect(frame.image.width, 912);
          expect(frame.image.height, greaterThan(900));
          final rgba = await frame.image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          final data = rgba!.buffer.asUint8List();
          final row = (frame.image.height - 15) * frame.image.width * 4;
          final alphas = [
            for (var offset = row + 3; offset < data.length; offset += 4)
              data[offset],
          ];
          expect(alphas.any((a) => a == 0), isTrue);
          expect(alphas.any((a) => a > 0), isTrue);
        } finally {
          frame.image.dispose();
          codec.dispose();
        }
      });
      await tester.pumpAndSettle();
      expect(find.text('Export failed'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}

Widget _host(Widget child) => MaterialApp(
  theme: AppThemeFactory.build(brightness: Brightness.dark, skin: productSkin),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: child!,
  ),
  home: UiIdentityScope(
    routeName: 'receipt.export.test',
    child: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);
