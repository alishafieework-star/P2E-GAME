import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_inventory_tabs.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_marks.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_payment_method_row.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W1 shop capture (D-405): payment rows (method badge, selection mark)
// and the inventory Active / Used tabs.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 600);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      Widget row(int i, bool selected, ShopMethodBadgeTone? tone) => Padding(
        padding: const EdgeInsetsDirectional.only(bottom: 12),
        child: ShopPaymentMethodRow(
          elementId: 'capture.method.${const ['points', 'wallet', 'card'][i]}',
          kind: ShopPaymentMethodKind.points,
          title: fa ? 'امتیاز مای‌گیم' : 'My Game Points',
          subtitle: fa ? 'موجودی:' : 'Balance:',
          subtitleEmphasis: fa ? '۵٬۳۲۵' : '5,325',
          badgeLabel: tone == null
              ? null
              : tone == ShopMethodBadgeTone.mci
              ? (fa ? 'همراه اول' : 'MCI')
              : (fa ? 'محبوب' : 'Popular'),
          badgeTone: tone,
          selected: selected,
          onSelected: () {},
        ),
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
                child: SingleChildScrollView(
                  child: ColoredBox(
                    color: productSkin
                        .valuesFor(Brightness.dark)
                        .color('Surface/Base'),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          row(0, true, ShopMethodBadgeTone.popular),
                          row(1, false, ShopMethodBadgeTone.mci),
                          row(2, false, null),
                          for (final used in [false, true])
                            ShopInventoryTabs(
                              key: ValueKey(used),
                              activeLabel: fa ? 'فعال' : 'Active',
                              usedLabel: fa ? 'استفاده‌شده' : 'Used',
                              used: used,
                              onActive: () {},
                              onUsed: () {},
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-shop-w1-$_state-$locale',
        configuration: {'locale': locale, 'state': _state},
      );
    });
  }
}
