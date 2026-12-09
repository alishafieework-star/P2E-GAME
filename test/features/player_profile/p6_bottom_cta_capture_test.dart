import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/bottom_cta.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W1 player_profile Bottom CTA capture (D-411). Before: Settings
// SettingsActions (gray delete and log-out copy, D-374) at text scale 1.0 and
// 2.0. After: Master Bottom CTA 21056:320 (BottomCta) with the Settings
// instance 20688:197688 paint: Rose/500 delete text and Rose/500 log-out fill.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 260);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      final roles = productSkin.valuesFor(Brightness.dark);
      Widget actions() => ButtonHitRegion(
        child: BottomCta(
          elementId: 'capture.actions',
          secondary: AppButton(
            elementId: 'capture.delete',
            label: fa ? 'حذف حساب' : 'Delete Account',
            type: AppButtonType.text,
            foregroundColor: roles.rose500,
            onPressed: () {},
          ),
          primary: AppButton(
            elementId: 'capture.signout',
            label: fa ? 'خروج' : 'Log Out',
            family: AppButtonFamily.fill,
            backgroundColor: roles.rose500,
            foregroundColor: roles.color('Alpha/White'),
            onPressed: () {},
          ),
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
                child: ColoredBox(
                  color: roles.color('Surface/Base'),
                  child: Column(
                    children: [
                      actions(),
                      Builder(
                        builder: (context) => MediaQuery(
                          data: MediaQuery.of(context)
                              .copyWith(textScaler: const TextScaler.linear(2)),
                          child: actions(),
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
        'p6-bottom-cta-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
