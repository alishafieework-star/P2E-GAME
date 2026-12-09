import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/address_steps.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W2 row 46: Step Wizard hosts against Master Step Wizard 20632:203392.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 700);
      addTearDown(tester.view.reset);
      final roles = productSkin.valuesFor(Brightness.dark);
      Widget stage(IdentityEntryStage s) => SizedBox(
        height: 120,
        child: IdentityEntryLayout(
          stage: s,
          backLabel: 'Back',
          notificationsLabel: 'Notifications',
          hasUnread: false,
          onBack: () {},
          body: const SizedBox.shrink(),
          footer: const SizedBox.shrink(),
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
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final s in [
                        IdentityEntryStage.document,
                        IdentityEntryStage.frontTips,
                        IdentityEntryStage.selfieTips,
                        IdentityEntryStage.name,
                      ])
                        stage(s),
                      const SizedBox(height: 16),
                      const AddressSteps(),
                      const SizedBox(height: 16),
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
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-step-wizard-$_state-$locale',
        configuration: {'locale': locale, 'master': '20632:203392'},
      );
    });
  }
}
