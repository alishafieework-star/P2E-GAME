import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/onboarding/src/presentation/onboarding_wall.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 onboarding wall cards After (D-404): the L2 GameCompactCard (Master
// FIG-068 Detailed), still wall (reduced motion). Before PNGs are kept in
// evidence/p6-onboarding-card-before-after.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          // Reduced motion holds the marquee still with the rows shown.
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: Scaffold(
            backgroundColor: productSkin
                .valuesFor(Brightness.dark)
                .color('Surface/Base'),
            body: const UiIdentityScope(
              routeName: 'capture',
              child: RepaintBoundary(
                key: ValueKey('capture'),
                child: OnboardingWall(active: true),
              ),
            ),
          ),
        ),
      );
      final context = tester.element(find.byKey(const ValueKey('capture')));
      await tester.runAsync(() async {
        for (final id in [
          'sifu',
          'kings',
          'dome',
          'snack',
          'chess',
          'hokm',
          'backgammon',
          'poker',
          'railway',
          'grabby',
          'letter',
        ]) {
          await precacheImage(
            AssetImage('assets/images/onboarding/cards/$id.jpg'),
            context,
          );
        }
      });
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-onboarding-card-$_state-$locale',
        configuration: {'locale': locale, 'state': _state},
      );
    });
  }
}
