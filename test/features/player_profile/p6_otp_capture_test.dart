import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W1 player_profile OTP Field capture (D-415). Rows: Settings password
// code (empty), account-deletion code (error), and the shared L1 field as
// Auth and Shop use it (written, status error). 370 wide, as in Master.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 470);
      addTearDown(tester.view.reset);
      final roles = productSkin.valuesFor(Brightness.dark);
      final formatter = FilteringTextInputFormatter.allow(RegExp('[A-Z0-9]'));
      // After: both Settings sites are the L1 field with the source tone.
      Widget settings({
        required String id,
        required String text,
        FieldFeedback feedback = const FieldFeedback.neutral(),
      }) => AppOtpField(
        elementId: 'capture.settings.$id',
        label: 'Code',
        controller: TextEditingController(text: text),
        inputFormatters: [formatter],
        sourceDivider: true,
        feedback: feedback,
      );
      Widget shared(String id, String text, FieldFeedback feedback) =>
          AppOtpField(
            elementId: 'capture.$id',
            label: 'Code',
            controller: TextEditingController(text: text),
            sourceDivider: true,
            feedbackTone: AppOtpFeedbackTone.status,
            feedback: feedback,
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
                          settings(id: 'password', text: ''),
                          settings(
                            id: 'deletion',
                            text: 'P46883',
                            feedback: FieldFeedback.error('Wrong code'),
                          ),
                          shared(
                            'written',
                            'P46883',
                            const FieldFeedback.neutral(),
                          ),
                          shared(
                            'error',
                            'P46883',
                            FieldFeedback.error('Wrong code'),
                          ),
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
        'p6-otp-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
