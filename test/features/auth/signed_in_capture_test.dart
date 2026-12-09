import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/signed_in_account_card.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 auth Before/After: Master Signed-in Account (After capture + geometry).
void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('after-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 300);
      addTearDown(tester.view.reset);
      var continued = 0;
      var changed = 0;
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
                    mainAxisSize: MainAxisSize.min,
                    spacing: 16,
                    children: [
                      SignedInAccountCard(
                        elementId: 'capture.password',
                        initial: 'A',
                        label: 'Logging in as',
                        identifier: 'amir@example.com',
                        changeLabel: 'Change',
                        onChange: () => changed++,
                      ),
                      SignedInAccountCard(
                        elementId: 'capture.continue',
                        initial: '+',
                        label: 'Continue as',
                        identifier: '+98 912 827 9503',
                        changeLabel: 'Not you?',
                        tapLabel: 'Continue as',
                        onTap: () => continued++,
                        onChange: () => changed++,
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
      final cards = find.byType(SignedInAccountCard);
      expect(tester.getSize(cards.first).width, 362);
      expect(tester.getSize(cards.first).height, 68);
      await tester.tap(find.textContaining('912 827', findRichText: true));
      expect(continued, 1);
      await tester.tap(find.text('Not you?'));
      expect(changed, 1);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-auth-after-$locale',
        configuration: {'locale': locale, 'state': 'after'},
      );
    });
  }
}
