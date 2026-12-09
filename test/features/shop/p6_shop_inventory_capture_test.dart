import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_owned_item_card.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_physical_content.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_source_artwork.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W2 row 16: Inventory Item (Master 20366:802). Prize on the way, voucher
// active, discount expiring, internet package expired, and a used voucher.
// After (D-421): the Master row, status AppBadge tones and kind tiles.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 640);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      String n(String en, String persian) => fa ? persian : en;
      Widget item(
        String title,
        String subtitle,
        String status,
        ShopOwnedItemTone tone,
        AppIcon icon, {
        ImageProvider? image,
        bool used = false,
        ShopOwnedItemKind kind = ShopOwnedItemKind.prize,
      }) => ShopOwnedItemCard(
        kind: kind,
        title: title,
        subtitle: subtitle,
        status: status,
        tone: tone,
        icon: icon,
        image: image,
        onPressed: used ? null : () {},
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
                      spacing: 12,
                      children: [
                        item(
                          'iPhone 18 Pro',
                          n(
                            'Physical prize · 256 GB',
                            'جایزه فیزیکی · ۲۵۶ گیگابایت',
                          ),
                          n('On the way', 'در راه'),
                          ShopOwnedItemTone.onway,
                          const SourceShopIcon(
                            ShopSourceArtwork.prizeInventory,
                          ),
                          image: const AssetImage(
                            'assets/images/shop/figma/prize_iphone.png',
                          ),
                        ),
                        item(
                          n('Cinema voucher', 'بن سینما'),
                          n('Voucher · 2 tickets', 'بن · ۲ بلیت'),
                          n('Active', 'فعال'),
                          ShopOwnedItemTone.active,
                          const ShopPhysicalIcon(ShopPhysicalArtwork.gift),
                          kind: ShopOwnedItemKind.voucher,
                        ),
                        item(
                          n('20% off', '۲۰٪ تخفیف'),
                          n('Discount code · Shop', 'کد تخفیف · فروشگاه'),
                          n('Expiring', 'رو به پایان'),
                          ShopOwnedItemTone.expiring,
                          const ShopPhysicalIcon(ShopPhysicalArtwork.discount),
                          kind: ShopOwnedItemKind.discount,
                        ),
                        item(
                          n('20 GB Internet', '۲۰ گیگ اینترنت'),
                          n('MCI package · 30 days', 'بسته همراه اول · ۳۰ روز'),
                          n('Expired', 'منقضی'),
                          ShopOwnedItemTone.expired,
                          const SourceShopIcon(ShopSourceArtwork.wifi),
                          kind: ShopOwnedItemKind.package,
                        ),
                        item(
                          n('Cinema voucher', 'بن سینما'),
                          n('Voucher · 2 tickets', 'بن · ۲ بلیت'),
                          n('Used', 'استفاده‌شده'),
                          ShopOwnedItemTone.used,
                          const ShopPhysicalIcon(ShopPhysicalArtwork.gift),
                          kind: ShopOwnedItemKind.voucher,
                          used: true,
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
        'p6-shop-inventory-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
