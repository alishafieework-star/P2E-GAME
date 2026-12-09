import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_source_artwork.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_transaction_card.dart';
import 'package:mygame_p2e/shared/widgets/price_tag_icon.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W2 row 18: Transaction Card (Master 18994:23130). Coins bought in cash
// (success), internet in points (failed), calls in points (success). After
// (D-423): cash without icon, points icon 20, status as the L1 AppBadge.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 280);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      String n(String en, String persian) => fa ? persian : en;
      Widget row(
        String id,
        AppIcon icon,
        String title,
        String emphasis,
        String amount,
        bool cash,
        bool success, {
        bool coin = false,
      }) => ShopTransactionCard(
        elementId: 'capture.$id',
        coinArtwork: coin,
        icon: icon,
        title: title,
        titleEmphasis: emphasis,
        subtitle: n('28 Sep 18:26', '۲۸ شهریور ۱۸:۲۶'),
        amount: amount,
        amountUnit: cash ? n('IRR', 'ریال') : n('pts', 'امتیاز'),
        amountIcon: cash
            ? null
            : const PriceTagIcon(
                PriceTagIconType.points,
                size: PriceTagIconSize.medium,
              ),
        status: success
            ? ShopTransactionStatus.success
            : ShopTransactionStatus.failed,
        statusLabel: success ? n('Success', 'موفق') : n('Failed', 'ناموفق'),
        onPressed: () {},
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
                    child: Column(
                      spacing: 10,
                      children: [
                        row(
                          'coins',
                          const ShopCoinArtwork(100),
                          n('Buy 100 Coins', 'خرید ۱۰۰ سکه'),
                          n('100', '۱۰۰'),
                          n('250,000', '۲۵۰٬۰۰۰'),
                          true,
                          true,
                          coin: true,
                        ),
                        row(
                          'internet',
                          const SourceShopIcon(ShopSourceArtwork.wifi),
                          n('Buy 20 GB Internet', 'خرید ۲۰ گیگ اینترنت'),
                          n('20 GB', '۲۰ گیگ'),
                          n('2,000', '۲٬۰۰۰'),
                          false,
                          false,
                        ),
                        row(
                          'calls',
                          const AssetAppIcon(
                            AppIconId.phoneEnabled,
                            decorative: true,
                          ),
                          n('Buy 100 Minutes', 'خرید ۱۰۰ دقیقه'),
                          n('100', '۱۰۰'),
                          n('1,500', '۱٬۵۰۰'),
                          false,
                          true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      for (final e in find.byType(Image).evaluate().toList()) {
        await tester.runAsync(
          () => precacheImage((e.widget as Image).image, e),
        );
      }
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-shop-transaction-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
