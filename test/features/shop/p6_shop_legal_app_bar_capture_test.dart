import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/page_back_app_bar.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W1 row 40 App Bar capture for Shop and Legal. Before: the ProfileBackBar
// instances on Shop delivery, Shop verify-first (its own back artwork) and the
// Legal reader. After (D-418): all three are Master Page=Back 18618:13169
// through L2 PageBackAppBar; verify-first loses its own back artwork.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 260);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      final roles = productSkin.valuesFor(Brightness.dark);
      final back = fa ? 'بازگشت' : 'Back';
      final bell = fa ? 'اعلان‌ها' : 'Notifications';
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
                  child: Column(
                    children: [
                      for (final (id, unread) in [
                        ('delivery', false),
                        ('verify', true),
                        ('legal', false),
                      ])
                        PageBackAppBar.notifications(
                          elementId: 'capture.$id.app-bar',
                          backLabel: back,
                          notificationsLabel: bell,
                          onBack: () {},
                          hasUnread: unread,
                        ),
                    ],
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
        'p6-shop-legal-app-bar-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
