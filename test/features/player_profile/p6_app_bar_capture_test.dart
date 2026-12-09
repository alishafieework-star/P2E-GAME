import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/widgets/page_back_app_bar.dart';

import '../../support/product_capture.dart';

// P6 W1 player_profile App Bar capture (D-409). The Before rows were the
// ProfileBackBar instances (unread, read, Settings gray tone, back only) and
// the Player Hub AccountSubpageBar. After, all of them are Master Page=Back
// 18618:13169 through PageBackAppBar; the Settings row no longer has its
// own gray tone, so it renders like the read row.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 400);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      final roles = productSkin.valuesFor(Brightness.dark);
      final back = fa ? 'بازگشت' : 'Back';
      final bell = fa ? 'اعلان‌ها' : 'Notifications';
      Widget bar(String id, {bool unread = false}) =>
          PageBackAppBar.notifications(
            elementId: 'capture.$id.app-bar',
            backLabel: back,
            notificationsLabel: bell,
            onBack: () {},
            hasUnread: unread,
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
                  child: Column(
                    children: [
                      bar('unread', unread: true),
                      bar('read'),
                      bar('settings'),
                      PageBackAppBar(
                        elementId: 'capture.only.app-bar',
                        configuration: BackAppBar.backOnly(
                          back: AppBarAction(label: back, onPressed: () {}),
                        ),
                      ),
                      PageBackAppBar(
                        elementId: 'capture.hub.app-bar',
                        configuration: BackAppBar(
                          back: AppBarAction(label: back, onPressed: () {}),
                          help: AppBarAction(
                            label: fa ? 'راهنما' : 'Help',
                            onPressed: () {},
                          ),
                        ),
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
        'p6-app-bar-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
