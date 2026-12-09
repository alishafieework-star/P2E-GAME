import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/account_deletion.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_deletion_reason_screen.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'source deletion reason selection and safe continuation at${scale}x',
      (tester) async {
        tester.view.physicalSize = Size(
          scale == 1 ? 402 : 320,
          scale == 1 ? 874 : 640,
        );
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        AccountDeletionReason? selected;
        var back = 0;
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MediaQuery(
              data: MediaQueryData(
                padding: const EdgeInsets.fromLTRB(0, 54, 0, 4),
                textScaler: TextScaler.linear(scale),
              ),
              child: UiIdentityScope(
                routeName: 'deletion.reason.fixture',
                child: RepaintBoundary(
                  key: const ValueKey('deletion.reason.capture'),
                  child: AccountDeletionReasonScreen(
                    reasons: AccountDeletionReason.values,
                    initial: AccountDeletionReason.noLongerUsed,
                    onBack: () => back++,
                    onContinue: (reason) => selected = reason,
                    hasUnread: true,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await captureProductEvidence(
          tester,
          find.byKey(const ValueKey('deletion.reason.capture')),
          'phase10-deletion-reason-${scale.toInt()}x',
          configuration: {
            'source': '23168:229193',
            'scope': 'isolated source surface, not integrated destructive flow',
            'scale': scale,
          },
        );
        final reason = find.text('Privacy concerns');
        await tester.ensureVisible(reason);
        await tester.tap(reason);
        await tester.pumpAndSettle();
        final continueButton = find.byWidgetPredicate(
          (w) =>
              w is AppButton &&
              w.elementId == 'account.deletion.reason.continue',
        );
        expect(continueButton.hitTestable(), findsOneWidget);
        await tester.tap(continueButton);
        await tester.pumpAndSettle();
        expect(selected, AccountDeletionReason.privacy);
        final backAction = find.byKey(
          const ValueKey('account.deletion.reason.back.back.hit'),
        );
        await tester.tap(backAction);
        expect(back, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
