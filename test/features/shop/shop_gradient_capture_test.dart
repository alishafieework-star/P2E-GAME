import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 shop Before/After (After): the five former ShopGradientButton sites now
// render AppButton(tone: gradient) at the Master heights (Small 36, Medium 46).
void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('after-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 420);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      final rows = <(String, AppButtonSize, double)>[
        (fa ? 'خرید بسته' : 'Buy Pack', AppButtonSize.small, 116),
        (fa ? 'خرید بسته' : 'Buy Pack', AppButtonSize.small, 116),
        (fa ? 'دریافت' : 'Redeem', AppButtonSize.small, 150),
        (fa ? 'دریافت جایزه' : 'Claim reward', AppButtonSize.medium, 362),
        (fa ? 'تایید' : 'Confirm', AppButtonSize.small, 362),
      ];
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          supportedLocales: const [Locale('en'), Locale('fa')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: Scaffold(
            body: UiIdentityScope(
              routeName: 'capture',
              child: RepaintBoundary(
                key: const ValueKey('capture'),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 16,
                    children: [
                      for (final (i, r) in rows.indexed)
                        SizedBox(
                          width: r.$3,
                          child: AppButton(
                            key: ValueKey('btn$i'),
                            elementId: 'capture.btn$i',
                            label: r.$1,
                            family: AppButtonFamily.fill,
                            size: r.$2,
                            tone: AppButtonTone.gradient,
                            onPressed: () {},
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
      expect(tester.takeException(), isNull);
      for (var i = 0; i < rows.length; i++) {
        final height = tester.getSize(find.byKey(ValueKey('btn$i'))).height;
        expect(height, rows[i].$2 == AppButtonSize.medium ? 46 : 36);
      }
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-shop-after-$locale',
        configuration: {'locale': locale, 'state': 'after'},
      );
    });
  }
}
