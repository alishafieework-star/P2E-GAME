import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/face_check_feedback.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/identity_document_camera_screen.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/identity_face_camera_screen.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/identity_document_camera_surface.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W2 row 32: KYC camera surfaces against Master Camera View 20605:273.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    for (final face in [false, true]) {
      final name = face ? 'face' : 'document';
      testWidgets('$_state-$name-$locale', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(402, 874);
        addTearDown(tester.view.reset);
        final Widget screen = face
            ? IdentityFaceCameraScreen(
                preview: const ColoredBox(color: Colors.blueGrey),
                feedback: FaceCheckFeedback.fromJson({
                  'sessionId': 'diagnostic_session',
                  'attemptId': 'diagnostic_attempt',
                  'sequence': 1,
                  'ringFraction': .6,
                  'quality': 'tracking',
                  'requestedPose': 'left',
                  'acceptedPoses': ['centre'],
                  'recording': true,
                  'captureComplete': false,
                  'reasonCode': null,
                }),
                onClose: () {},
                onSwitch: () {},
              )
            : IdentityDocumentCameraScreen(
                kind: IdentityCameraDocumentVisual.front,
                document: IdentityDocumentVisual.nationalCard,
                preview: const ColoredBox(color: Colors.blueGrey),
                onClose: () {},
                onFlash: () {},
                onGallery: () {},
                onCapture: () {},
              );
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(locale),
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MediaQuery(
              data: const MediaQueryData(
                padding: EdgeInsets.fromLTRB(0, 54, 0, 34),
              ),
              child: UiIdentityScope(
                routeName: 'capture',
                child: RepaintBoundary(
                  key: const ValueKey('capture'),
                  child: screen,
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);
        await captureProductEvidence(
          tester,
          find.byKey(const ValueKey('capture')),
          'p6-camera-view-$_state-$name-$locale',
          configuration: {'locale': locale, 'master': '20605:273'},
        );
      });
    }
  }
}
