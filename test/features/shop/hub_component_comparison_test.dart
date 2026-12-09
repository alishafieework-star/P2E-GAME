import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/shop.dart';
import 'package:mygame_p2e/shared/widgets/price_tag_icon.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_source_artwork.dart';
import 'package:p2e_design_system/design_system.dart';

// Source node 18914:11991. Equal display inputs isolate appearance from catalog data.
// This is a review capture with measured geometry, not a golden baseline.
void main() {
  testWidgets('HUB three-component appearance with identical display inputs', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(826, 320);
    addTearDown(tester.view.reset);
    final capture = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: UiIdentityScope(
          routeName: 'shop.hub.comparison',
          child: Material(
            child: RepaintBoundary(
              key: capture,
              child: Stack(
                children: [
                  const PositionedDirectional(
                    start: 20,
                    top: 20,
                    child: ShopPackCard.coin(
                      elementId: 'comparison.coin',
                      valueLabel: '2,800 Coins',
                      detailLabel: '20 Bonus',
                      coinText: ShopCoinCardText(
                        amount: '2,800',
                        unit: 'Coins',
                        bonus: '20',
                        bonusUnit: 'Bonus',
                        plus: '+',
                        tokenAmount: '+70',
                        tokenUnit: 'T',
                      ),
                      image: AssetImage(
                        'assets/images/shop/figma/coin_100.png',
                      ),
                      tokenLabel: '+70 T',
                      pointsAmount: '100',
                      pointsUnit: 'pts',
                      cashAmount: '100,000',
                      cashUnit: 'IRR',
                      valueCaption: 'Pack Value',
                      priceCaption: 'Pack Price',
                      pointsIcon: PriceTagIcon(PriceTagIconType.points),
                      cashIcon: PriceTagIcon(PriceTagIconType.rial),
                    ),
                  ),
                  const PositionedDirectional(
                    start: 196,
                    top: 20,
                    child: ShopPackCard.data(
                      elementId: 'comparison.data',
                      valueLabel: '1 GB Internet',
                      detailLabel: '30 days duration',
                      dataText: ShopDataCardText(
                        amount: '1 GB',
                        unit: 'Internet',
                        days: '30',
                        durationUnit: 'days duration',
                      ),
                      icon: SourceShopIcon(ShopSourceArtwork.dataWifi),
                      pointsIcon: PriceTagIcon(PriceTagIconType.points),
                      previousPoints: '100',
                      pointsAmount: '100',
                      pointsUnit: 'pts',
                      priceCaption: 'Pack Price',
                      showCta: true,
                      ctaLabel: 'Buy Pack',
                    ),
                  ),
                  for (final coin in [true, false])
                    PositionedDirectional(
                      start: 436,
                      top: coin ? 20 : 98,
                      child: ShopTransactionCard(
                        elementId: coin
                            ? 'comparison.transaction.coin'
                            : 'comparison.transaction.data',
                        coinArtwork: coin,
                        icon: coin
                            ? const ShopCoinArtwork(100)
                            : const SourceShopIcon(ShopSourceArtwork.wifi),
                        title: 'Buy 100 Coins',
                        titleEmphasis: '100',
                        subtitle: '28 Sep 18:26',
                        amount: coin ? '250,000' : '2,000',
                        amountUnit: coin ? 'IRR' : 'pts',
                        amountIcon: PriceTagIcon(
                          coin
                              ? PriceTagIconType.rial
                              : PriceTagIconType.points,
                        ),
                        status: ShopTransactionStatus.success,
                        statusLabel: 'Success',
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    for (final element in find.byType(Image).evaluate().toList()) {
      await tester.runAsync(
        () => precacheImage((element.widget as Image).image, element),
      );
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(ShopPackCard).first),
      const Size(116, 276),
    );
    expect(
      tester.getSize(find.byType(ShopPackCard).last),
      const Size(180, 254),
    );
    for (final element in find.byType(ShopTransactionCard).evaluate()) {
      expect(
        tester.getSize(find.byWidget(element.widget)),
        const Size(370, 68),
      );
    }
    await tester.runAsync(() async {
      final picture =
          await (capture.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage();
      final bytes = await picture.toByteData(format: ui.ImageByteFormat.png);
      final output = File('build/shop-hub-components-current.png');
      output.parent.createSync(recursive: true);
      output.writeAsBytesSync(bytes!.buffer.asUint8List());
      picture.dispose();
    });
  });
}
