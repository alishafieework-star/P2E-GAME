import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_pack_card.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_source_artwork.dart';
import 'package:mygame_p2e/shared/widgets/price_tag_icon.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W2 rows 11 + 15: Shop Card (Master 20122:322). Coin Pack stacked and
// inline, MCI Pack with View Pack and in progress (36 %). After (D-419): the
// inline Coin and MCI cards follow Master; the stacked revision card stays.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 820);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      String n(String en, String persian) => fa ? persian : en;
      Widget coin(String id, ShopCoinCardPresentation presentation) =>
          ShopPackCard.coin(
            elementId: 'capture.coin.$id',
            presentation: presentation,
            showCta: presentation == ShopCoinCardPresentation.inline,
            ctaLabel: n('View Pack', 'مشاهده بسته'),
            onCta: () {},
            image: const AssetImage('assets/images/shop/figma/coin_2800.png'),
            pointsIcon: const PriceTagIcon(PriceTagIconType.points),
            cashIcon: const PriceTagIcon(PriceTagIconType.rial),
            coinText: ShopCoinCardText(
              amount: n('2,800', '۲٬۸۰۰'),
              unit: n('Coins', 'سکه'),
              bonus: n('800', '۸۰۰'),
              bonusUnit: n('Bonus', 'هدیه'),
              plus: '+',
              tokenAmount: n('+350', '+۳۵۰'),
              tokenUnit: 'T',
            ),
            valueCaption: n('Pack Value', 'ارزش بسته'),
            valueLabel: n('2,800 Coins', '۲٬۸۰۰ سکه'),
            detailLabel: n('800 Bonus', '۸۰۰ هدیه'),
            tokenLabel: n('+350 T', '+۳۵۰ T'),
            pointsAmount: n('40,500', '۴۰٬۵۰۰'),
            pointsUnit: n('pts', 'امتیاز'),
            cashAmount: n('230,000,000', '۲۳۰٬۰۰۰٬۰۰۰'),
            cashUnit: n('IRR', 'ریال'),
            priceCaption: n('Pack Price', 'قیمت بسته'),
            onPressed: () {},
          );
      Widget data(String id, {required bool inProgress}) => ShopPackCard.data(
        elementId: 'capture.data.$id',
        cashAmount: n('230,000,000', '۲۳۰٬۰۰۰٬۰۰۰'),
        cashUnit: n('IRR', 'ریال'),
        cashIcon: const PriceTagIcon(PriceTagIconType.rial),
        pointsIcon: const PriceTagIcon(PriceTagIconType.points),
        priceCaption: n('Pack Price', 'قیمت بسته'),
        dataText: ShopDataCardText(
          amount: n('20', '۲۰'),
          unit: 'GB',
          days: n('30', '۳۰'),
          durationUnit: n('Days', 'روز'),
        ),
        progressLabel: inProgress ? n('36 %', '٪۳۶') : null,
        icon: const SourceShopIcon(ShopSourceArtwork.dataWifi),
        valueLabel: n('20 GB Internet', '۲۰ گیگ اینترنت'),
        detailLabel: n('30 Days', '۳۰ روز'),
        pointsAmount: n('40,500', '۴۰٬۵۰۰'),
        pointsUnit: n('pts', 'امتیاز'),
        previousPoints: n('45,000', '۴۵٬۰۰۰'),
        inProgress: inProgress,
        progress: inProgress ? 0.36 : null,
        showCta: !inProgress,
        ctaLabel: inProgress ? null : n('View Pack', 'مشاهده بسته'),
        onCta: inProgress ? null : () {},
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          supportedLocales: const [Locale('en'), Locale('fa')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: Scaffold(
            body: UiIdentityScope(
              routeName: 'capture',
              child: RepaintBoundary(
                key: const ValueKey('capture'),
                child: ColoredBox(
                  color: productSkin
                      .valuesFor(Brightness.dark)
                      .color('Surface/Base'),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(16),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 16,
                      children: [
                        coin('stacked', ShopCoinCardPresentation.stacked),
                        coin('inline', ShopCoinCardPresentation.inline),
                        data('cta', inProgress: false),
                        data('progress', inProgress: true),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-shop-card-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
