import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/onboarding/src/presentation/onboarding_screen.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W2 row 9: onboarding page dots against Master Pager Dots 20490:43,
// first slide, reduced motion (still scene).
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: const UiIdentityScope(
              routeName: 'capture',
              child: RepaintBoundary(
                key: ValueKey('capture'),
                child: OnboardingScreen(),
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
        'p6-onboarding-dots-$_state-$locale',
        configuration: {'locale': locale, 'master': '20490:43'},
      );
    });
  }
}
