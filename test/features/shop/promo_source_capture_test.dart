import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_promo_banner.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_physical_prize_card.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_pack_card.dart';
import 'package:mygame_p2e/shared/widgets/price_tag_icon.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_source_artwork.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  const output = 'build/shop-source-capture';
  setUpAll(() => Directory(output).create(recursive: true));
  testWidgets(
    'data pack uses the 180 by 254 anatomy (D-419) (Master Small button 36)',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(180, 254);
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: UiIdentityScope(
            routeName: 'shop.data.source',
            child: Material(
              child: RepaintBoundary(
                key: key,
                child: const ShopPackCard.data(
                  elementId: 'data.source',
                  icon: SourceShopIcon(ShopSourceArtwork.dataWifi),
                  pointsIcon: PriceTagIcon(PriceTagIconType.points),
                  valueLabel: '1 GB Internet',
                  detailLabel: '30 days duration',
                  dataText: ShopDataCardText(
                    amount: '1 GB',
                    unit: 'Internet',
                    days: '30',
                    durationUnit: 'days duration',
                  ),
                  previousPoints: '6,500',
                  pointsAmount: '2,000',
                  pointsUnit: 'pts',
                  priceCaption: 'Pack Price',
                  showCta: true,
                  ctaLabel: 'Buy Pack',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(ShopPackCard)), const Size(180, 254));
      await tester.runAsync(() async {
        final picture =
            await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final bytes = await picture.toByteData(format: ui.ImageByteFormat.png);
        File('$output/data-pack-current.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
        picture.dispose();
      });
    },
  );
  testWidgets('physical prize source geometry and capture', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(180, 292);
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: UiIdentityScope(
          routeName: 'shop.prize.source',
          child: Material(
            child: RepaintBoundary(
              key: key,
              child: const ShopPhysicalPrizeCard(
                elementId: 'prize.source',
                image: AssetImage('assets/images/shop/figma/prize_iphone.png'),
                title: 'iPhone 18 Pro',
                details: '256 GB',
                balanceAmount: '5,325',
                pointsAmount: '40,500',
                pointsUnit: 'pts',
                cashAmount: '230,000,000',
                cashUnit: 'IRR',
                kindLabel: 'Prize',
                priceCaption: 'Pack Price',
                ctaLabel: 'View Pack',
              ),
            ),
          ),
        ),
      ),
    );
    final e = find.byType(Image).evaluate().single;
    await tester.runAsync(() => precacheImage((e.widget as Image).image, e));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(ShopPhysicalPrizeCard)),
      const Size(180, 292),
    );
    await tester.runAsync(() async {
      final picture =
          await (key.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage();
      final bytes = await picture.toByteData(format: ui.ImageByteFormat.png);
      File('$output/prize-iphone-current.png')
          .writeAsBytesSync(bytes!.buffer.asUint8List());
      picture.dispose();
    });
  });
  for (final prizes in [false, true]) {
    testWidgets(
      'source promo ${prizes ? 'prizes' : 'discount'} geometry and capture',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(370, 180);
        addTearDown(tester.view.reset);
        final boundaryKey = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            home: UiIdentityScope(
              routeName: 'shop.promo.source',
              child: Material(
                child: RepaintBoundary(
                  key: boundaryKey,
                  child: ShopPromoBanner(
                    elementId: 'promo.source',
                    presentation: prizes
                        ? ShopPromoPresentation.prizes
                        : ShopPromoPresentation.discount,
                    image: AssetImage(
                      'assets/images/shop/figma/promo_${prizes ? 'prizes' : 'discount'}.png',
                    ),
                    kicker: prizes ? 'Earn It. Own It.' : '20% Discount',
                    title: prizes ? 'Real prizes' : 'First Coin Purchase',
                    body: prizes ? 'for real players' : 'With code:',
                    codeLabel: prizes ? null : 'With code:',
                    code: prizes ? null : 'WELCOME20',
                    actionLabel: prizes ? 'View Prizes' : 'Buy with discount',
                  ),
                ),
              ),
            ),
          ),
        );
        final element = find.byType(Image).evaluate().single;
        await tester.runAsync(
          () => precacheImage((element.widget as Image).image, element),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(ShopPromoBanner)),
          const Size(370, 180),
        );
        await tester.runAsync(() async {
          final boundary =
              boundaryKey.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await boundary.toImage();
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$output/promo-${prizes ? 'prizes' : 'discount'}-current.png')
              .writeAsBytesSync(data!.buffer.asUint8List());
          image.dispose();
        });
      },
    );
  }
}
