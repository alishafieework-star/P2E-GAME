import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_marks.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_payment_method_row.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_source_artwork.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W2 row 17: Payment Method (Master 19862:43237). Points selected with a
// balance, wallet, bank card with Popular, and mobile bill with MCI and limit.
// After (D-422): Popular primary, limit emphasis, Highest track, 24 rows.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 480);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      String n(String en, String persian) => fa ? persian : en;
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
                        ShopPaymentMethodRow(
                          elementId: 'capture.points',
                          kind: ShopPaymentMethodKind.points,
                          icon: const SourceShopIcon(ShopSourceArtwork.crown),
                          title: n('My Game Points', 'امتیاز مای گیم'),
                          subtitleEmphasis: n('5,325', '۵٬۳۲۵'),
                          subtitle: n(
                            'Balance: 5,325 pts',
                            'موجودی: ۵٬۳۲۵ امتیاز',
                          ),
                          selected: true,
                          onSelected: () {},
                        ),
                        ShopPaymentMethodRow(
                          elementId: 'capture.wallet',
                          kind: ShopPaymentMethodKind.wallet,
                          icon: const SourceShopIcon(ShopSourceArtwork.wallet),
                          title: n('Wallet', 'کیف پول'),
                          subtitleEmphasis: n('250,000', '۲۵۰٬۰۰۰'),
                          subtitle: n(
                            'Balance: 250,000 IRR',
                            'موجودی: ۲۵۰٬۰۰۰ ریال',
                          ),
                          selected: false,
                          onSelected: () {},
                        ),
                        ShopPaymentMethodRow(
                          elementId: 'capture.bank',
                          kind: ShopPaymentMethodKind.bankCard,
                          icon: const SourceShopIcon(ShopSourceArtwork.bank),
                          title: n('Bank card', 'کارت بانکی'),
                          subtitle: n(
                            'Any Shetab card · Shaparak gateway',
                            'هر کارت شتابی · درگاه شاپرک',
                          ),
                          badgeLabel: n('Popular', 'محبوب'),
                          badgeTone: ShopMethodBadgeTone.popular,
                          selected: false,
                          onSelected: () {},
                        ),
                        ShopPaymentMethodRow(
                          elementId: 'capture.bill',
                          kind: ShopPaymentMethodKind.mobileBill,
                          icon: const SourceShopIcon(ShopSourceArtwork.bill),
                          title: n('Mobile bill', 'قبض موبایل'),
                          subtitle: n('0912 *** 4567', '۰۹۱۲ *** ۴۵۶۷'),
                          badgeLabel: 'MCI',
                          badgeTone: ShopMethodBadgeTone.mci,
                          limitLabel: n(
                            'Left this month',
                            'باقی‌مانده این ماه',
                          ),
                          limitAmount: n(
                            '550,000 / 1,000,000 IRR',
                            '۵۵۰٬۰۰۰ / ۱٬۰۰۰٬۰۰۰ ریال',
                          ),
                          limitEmphasis: n('550,000', '۵۵۰٬۰۰۰'),
                          limitValue: 0.48,
                          selected: false,
                          onSelected: () {},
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
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-shop-payment-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
