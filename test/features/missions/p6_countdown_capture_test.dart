import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/countdown.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W2 row 22: Countdown against Master Timer 21032:113452 (EN 20119:704,
// FA 21032:113410), sample 00 : 06 : 47 : 49.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 120);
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
                    child: Countdown(
                      elementId: 'capture.countdown',
                      units: [
                        CountdownUnit(
                          digits: n('00', '۰۰'),
                          label: n('Day', 'روز'),
                        ),
                        CountdownUnit(
                          digits: n('06', '۰۶'),
                          label: n('Hour', 'ساعت'),
                        ),
                        CountdownUnit(
                          digits: n('47', '۴۷'),
                          label: n('Minute', 'دقیقه'),
                        ),
                        CountdownUnit(
                          digits: n('49', '۴۹'),
                          label: n('Second', 'ثانیه'),
                        ),
                      ],
                      semanticLabel: 'capture',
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
        'p6-countdown-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
