import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W1 player_profile Password Field capture (row 44a). Rows: current
// password empty and written, new password written, confirmation empty.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 380);
      addTearDown(tester.view.reset);
      final roles = productSkin.valuesFor(Brightness.dark);
      // After: every Settings password is the L1 AppPasswordField.
      Widget field(String id, String label, String text) => AppPasswordField(
        elementId: 'capture.$id',
        label: label,
        showPasswordLabel: 'Show',
        hidePasswordLabel: 'Hide',
        options: FieldInputOptions(
          controller: TextEditingController(text: text),
          hint: 'Enter password',
        ),
      );
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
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
                      padding: const EdgeInsetsDirectional.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 16,
                        children: [
                          field('current', 'Current password', ''),
                          field(
                            'current-written',
                            'Current password',
                            'secret1',
                          ),
                          field('new', 'New password', 'secret12'),
                          field('confirm', 'Confirm password', ''),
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
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-password-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
