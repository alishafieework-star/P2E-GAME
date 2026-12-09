import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_item.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W2 row 26: AccountMenuItem against Master Menu Item 21058:74580. Plain
// row, badge rows and Sign out.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 500);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      String n(String en, String persian) => fa ? persian : en;
      final roles = productSkin.valuesFor(Brightness.dark);
      Widget item(
        String id,
        AccountMenuItemKind kind,
        AppIconId icon,
        String label, [
        String? badge,
      ]) => AccountMenuItem(
        elementId: 'capture.$id',
        kind: kind,
        label: label,
        leadingIcon: AssetAppIcon(icon),
        onPressed: () {},
        badge: badge,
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
                  color: roles.color('Surface/Base'),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(14),
                    child: ColoredBox(
                      color: roles.surfaceContainerBase,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          item(
                            'profile',
                            AccountMenuItemKind.profile,
                            AppIconId.person,
                            n('Your profile', 'نمایهٔ شما'),
                          ),
                          item(
                            'verification',
                            AccountMenuItemKind.verification,
                            AppIconId.person,
                            n('Identity verification', 'احراز هویت'),
                            n('Verify now', 'الان تأیید کن'),
                          ),
                          item(
                            'addresses',
                            AccountMenuItemKind.addresses,
                            AppIconId.person,
                            n('Addresses', 'نشانی‌ها'),
                            n('3 saved', '۳ ذخیره‌شده'),
                          ),
                          item(
                            'wallet',
                            AccountMenuItemKind.wallet,
                            AppIconId.person,
                            n('Wallet', 'کیف پول'),
                            n('120,000 IRR', '۱۲۰٬۰۰۰ ریال'),
                          ),
                          item(
                            'signout',
                            AccountMenuItemKind.signOut,
                            AppIconId.person,
                            n('Sign out', 'خروج'),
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
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-menu-item-$_state-$locale',
        configuration: {'locale': locale, 'master': '21058:74580'},
      );
    });
  }
}
