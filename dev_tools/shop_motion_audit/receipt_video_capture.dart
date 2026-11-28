// Optional offline frame capture. This does not benchmark real-time FPS.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/receipt_confetti.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/receipt_feed.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_receipt_machine.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_receipt_paper.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_source_artwork.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../test/flutter_test_config.dart' as fonts;

Future<void> main() => fonts.testExecutable(() {
  testWidgets('capture actual receipt at fixed 60Hz sample times', (
    tester,
  ) async {
    const output = String.fromEnvironment('MOTION_CAPTURE_OUTPUT');
    if (output.isEmpty) throw StateError('MOTION_CAPTURE_OUTPUT is required.');
    Directory(output).createSync(recursive: true);
    tester.view.physicalSize = const Size(402, 788);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final boundaryKey = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: UiIdentityScope(
            routeName: 'motion.capture',
            child: Builder(
              builder: (context) => Material(
                color: ShopRoles.surface.resolve(context),
                child: const ShopReceiptMachine(slip: _slip, copy: _copy),
              ),
            ),
          ),
        ),
      ),
    );
    // Flush asset-stream callbacks between real IO waits without advancing
    // the simulated receipt timeline.
    for (var pass = 0; pass < 20; pass++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      if (tester
          .renderObjectList<RenderImage>(find.byType(RawImage))
          .every((image) => image.image != null))
        break;
    }
    expect(
      tester
          .renderObjectList<RenderImage>(find.byType(RawImage))
          .every((image) => image.image != null),
      isTrue,
    );
    final records = <Map<String, Object?>>[];
    var previousMicros = 0;
    for (var frame = 0; frame < 420; frame++) {
      final micros = (frame * 1000000 / 60).round();
      await tester.pump(Duration(microseconds: micros - previousMicros));
      previousMicros = micros;
      final paper = tester.renderObject<RenderBox>(
        find.byType(ShopReceiptPaper),
      );
      final feed =
          tester.widget<Flow>(find.byType(Flow)).delegate
              as ReceiptFeedDelegate;
      final identity = tester
          .widgetList<ElementIdentity>(find.byType(ElementIdentity))
          .firstWhere((w) => w.componentId == 'shop.receipt-machine');
      final confetti = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is ReceiptConfettiPainter,
      );
      final seal = find.byWidgetPredicate(
        (w) => w is SourceShopIcon && w.artwork == ShopSourceArtwork.success,
      );
      final opacities = tester
          .widgetList<Opacity>(
            find.ancestor(of: seal, matching: find.byType(Opacity)),
          )
          .map((w) => w.opacity)
          .toList();
      records.add({
        'frame': frame,
        'requestedMs': micros / 1000,
        'phase': identity.variants['phase'],
        'printProgress': feed.animation.value,
        'paperHeight': paper.size.height,
        'paperTop': paper.localToGlobal(Offset.zero).dy,
        'sealAncestorOpacities': opacities,
        'particlesAlive': confetti.evaluate().isEmpty
            ? 0
            : (tester.widget<CustomPaint>(confetti).painter
                      as ReceiptConfettiPainter)
                  .particles
                  .where((p) => p.alive)
                  .length,
      });
      await tester.runAsync(() async {
        final boundary =
            boundaryKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 1);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('$output/flutter-${frame.toString().padLeft(4, '0')}.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
      if (frame % 60 == 0) debugPrint('Captured Flutter frame $frame');
    }
    File('$output/flutter-timeline.json').writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert({
        'description': 'Actual Flutter widgets, bundled fonts, 402x788 at DPR1, fixed pump samples. Offline capture; no real-time FPS claim.',
        'seed': 635306,
        'frames': records,
      }),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  }, timeout: const Timeout(Duration(minutes: 10)));
});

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
  detail: '+220 coins added to your account +25 bonus points',
  bonus: '+20 Bonus',
  subtotal: '19,500 IRR',
  tax: '500 IRR',
  total: '20,000 IRR',
  orderId: 'MG-635306',
  methodValue: 'Bank Card 6037 •••• 5046',
  date: '13 Nov 2026 • 14:26',
  status: 'Success',
);
