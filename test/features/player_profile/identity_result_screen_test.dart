import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/identity_result_screen.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/identity_result_surfaces.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';
import 'identity_form_screens_test.dart' show host;

void main() {
  const cases = [
    (
      IdentityVerificationStep.checking,
      '23168:227475',
      'Checking your details',
      'This usually takes a few seconds. Keep the app open.',
      'Please wait…',
      [
        (IdentityResultRowVisual.documentReceived, 'Document photos received'),
        (IdentityResultRowVisual.faceMatched, 'Face matched to your document'),
        (IdentityResultRowVisual.comparing, 'Comparing with official records'),
      ],
    ),
    (
      IdentityVerificationStep.verified,
      '23168:227524',
      "You're verified",
      'Thanks, Ardeshir. Your identity is confirmed.',
      'Done',
      [
        (IdentityResultRowVisual.orderCard, 'Order a physical card'),
        (IdentityResultRowVisual.claimPrize, 'Claim physical prizes'),
        (
          IdentityResultRowVisual.savedAddresses,
          '2 saved addresses ready to use',
        ),
      ],
    ),
    (
      IdentityVerificationStep.inReview,
      '23168:227575',
      'Reviewing your documents',
      'A person checks some documents by hand. Usually within 1 business day; we will notify you.',
      'Back to profile',
      [
        (
          IdentityResultRowVisual.documentsAndSelfie,
          'Documents and selfie received',
        ),
        (IdentityResultRowVisual.manualReview, 'Manual review in progress'),
        (IdentityResultRowVisual.notification, 'Result by notification'),
      ],
    ),
    (
      IdentityVerificationStep.rejected,
      '23168:227624',
      'We could not verify you',
      'Only one step needs another try.',
      'Retake back photo',
      [
        (IdentityResultRowVisual.frontClear, 'Front of card is clear'),
        (
          IdentityResultRowVisual.backRetake,
          'Back of card was blurry · retake it',
        ),
        (IdentityResultRowVisual.facePassed, 'Face check passed'),
      ],
    ),
  ];
  for (final (step, source, title, note, label, rows) in cases) {
    testWidgets('source identity result ${step.name} and caller action', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var actions = 0, backs = 0;
      Widget screen() => IdentityResultScreen(
        step: step,
        initial: 'A',
        note: note,
        primaryLabel: label,
        rows: [
          for (final (visual, text) in rows) (visual: visual, label: text),
        ],
        hasUnread: true,
        onBack: () => backs++,
        onPrimary: step == IdentityVerificationStep.checking
            ? null
            : () => actions++,
      );
      await tester.pumpWidget(host(screen()));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      final badge = find.byKey(const ValueKey('identity.result.badge'));
      expect(tester.getRect(badge), const Rect.fromLTWH(215, 228, 34, 34));
      final primary = find.widgetWithText(AppButton, label);
      expect(tester.getRect(primary).bottom, 850);
      for (final (_, text) in rows) {
        expect(find.text(text), findsOneWidget);
      }
      expect(
        find.text('Now unlocked'),
        step == IdentityVerificationStep.verified
            ? findsOneWidget
            : findsNothing,
      );
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('identity.form.capture')),
        'phase08-result-${step.name}',
        configuration: {
          'source': source,
          'scope': 'source composition with explicit assessment data fixture',
        },
      );
      await tester.tap(primary);
      expect(actions, step == IdentityVerificationStep.checking ? 0 : 1);
      await tester.tap(find.bySemanticsLabel('Back').first);
      expect(backs, 1);
      tester.view.physicalSize = const Size(320, 640);
      await tester.pumpWidget(host(screen(), scale: 2, rtl: true));
      await tester.pumpAndSettle();
      await tester.ensureVisible(primary);
      expect(primary.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
