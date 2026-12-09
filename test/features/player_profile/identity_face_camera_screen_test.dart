import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/face_check_feedback.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/identity_face_camera_screen.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/identity_face_guide.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_face_guide.g.dart';

FaceCheckFeedback feedback({
  double fraction = .6,
  String quality = 'tracking',
  String pose = 'left',
  List<String> accepted = const ['centre'],
  String? reason,
}) => FaceCheckFeedback.fromJson({
  'sessionId': 'diagnostic_session',
  'attemptId': 'diagnostic_attempt',
  'sequence': 1,
  'ringFraction': fraction,
  'quality': quality,
  'requestedPose': pose,
  'acceptedPoses': accepted,
  'recording': true,
  'captureComplete': false,
  'reasonCode': reason,
});
Widget host(
  Widget child, {
  double scale = 1,
  bool rtl = false,
  bool reduced = false,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: AppThemeFactory.build(brightness: Brightness.dark, skin: productSkin),
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: MediaQuery(
    data: MediaQueryData(
      padding: const EdgeInsets.fromLTRB(0, 54, 0, 34),
      textScaler: TextScaler.linear(scale),
      disableAnimations: reduced,
    ),
    child: Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: UiIdentityScope(
        routeName: 'identity.face.fixture',
        child: RepaintBoundary(
          key: const ValueKey('face.capture'),
          child: child,
        ),
      ),
    ),
  ),
);
void main() {
  for (final scale in [1.0, 2.0]) {
    for (final rtl in [false, true]) {
      testWidgets(
        'Face original guide, source geometry and physical pose order ${scale}x RTL=$rtl',
        (tester) async {
          tester.view.physicalSize = Size(
            scale == 1 ? 402 : 320,
            scale == 1 ? 874 : 640,
          );
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          var closes = 0, switches = 0;
          await tester.pumpWidget(
            host(
              IdentityFaceCameraScreen(
                preview: const ColoredBox(color: Colors.blueGrey),
                feedback: feedback(),
                onClose: () => closes++,
                onSwitch: () => switches++,
              ),
              scale: scale,
              rtl: rtl,
            ),
          );
          await tester.pumpAndSettle();
          expect(
            find.text('Slowly turn your head to the left'),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey('identity.face.colored-ticks.43')),
            findsOneWidget,
          );
          if (scale == 1 && !rtl) {
            final guide = tester.getRect(find.byType(IdentityFaceGuide));
            expect(guide.left, 41);
            expect(guide.top, closeTo(190.005, .01));
            expect(guide.size, const Size(320, 400));
            final centre = tester.getRect(
                  find.byKey(const ValueKey('identity.face.pose.centre')),
                ),
                left = tester.getRect(
                  find.byKey(const ValueKey('identity.face.pose.left')),
                ),
                right = tester.getRect(
                  find.byKey(const ValueKey('identity.face.pose.right')),
                );
            expect(centre.left, lessThan(left.left));
            expect(left.left, lessThan(right.left));
            await captureProductEvidence(
              tester,
              find.byKey(const ValueKey('face.capture')),
              'phase08-face-tracking',
              configuration: {
                'source': '23168:227240',
                'scope': 'original guide on explicit solid diagnostic preview; no fake portrait or native/front-camera claim',
                'ownerChanges':
                    'centre-left-right; server fraction controls72 ticks',
              },
            );
          }
          await tester.tap(
            find.byKey(const ValueKey('account.identity.face-camera.close')),
          );
          await tester.tap(
            find.byKey(const ValueKey('account.identity.face-camera.switch')),
          );
          await tester.pumpAndSettle();
          expect(closes, 1);
          expect(switches, 1);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  testWidgets(
    'ring retargets current paint downward, switches ink without granting a pose and honors Reduced Motion',
    (tester) async {
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Widget screen(
        double f,
        IdentityFaceQualityVisual quality, {
        bool reduced = false,
      }) => host(
        Center(
          child: IdentityFaceGuide(
            fraction: f,
            quality: quality,
            pose: IdentityFacePoseVisual.centre,
          ),
        ),
        reduced: reduced,
      );
      await tester.pumpWidget(screen(0, IdentityFaceQualityVisual.tracking));
      await tester.pumpWidget(screen(1, IdentityFaceQualityVisual.tracking));
      await tester.pump(AccountMenuTokens.pagePush ~/ 2);
      final before = find.byWidgetPredicate(
        (w) =>
            w is ClipPath &&
            w.key.toString().contains('identity.face.colored-ticks.'),
      );
      final firstKey = tester.widget<ClipPath>(before).key;
      expect(firstKey, isNot(const ValueKey('identity.face.colored-ticks.0')));
      expect(firstKey, isNot(const ValueKey('identity.face.colored-ticks.72')));
      await tester.pumpWidget(screen(.2, IdentityFaceQualityVisual.invalid));
      expect(tester.widget<ClipPath>(before).key, firstKey);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('identity.face.colored-ticks.14')),
        findsOneWidget,
      );
      await tester.pumpWidget(
        screen(.6, IdentityFaceQualityVisual.accepted, reduced: true),
      );
      await tester.pump();
      expect(
        find.byKey(const ValueKey('identity.face.colored-ticks.43')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'original head projection demonstrates left then crosses centre to right; Reduced Motion snaps',
    (tester) async {
      Widget guide(IdentityFacePoseVisual pose, {bool reduced = false}) => host(
        Center(
          child: IdentityFaceGuide(
            fraction: .6,
            quality: IdentityFaceQualityVisual.tracking,
            pose: pose,
          ),
        ),
        reduced: reduced,
      );
      double yaw() {
        final matrix = tester
            .widget<Transform>(
              find.byKey(const ValueKey('identity.face.head-projection')),
            )
            .transform;
        return math.atan2(matrix.storage[8], matrix.storage[0]);
      }

      Future<void> capture(String stage) => captureProductEvidence(
        tester,
        find.byKey(const ValueKey('face.capture')),
        'phase08-face-head-$stage',
        configuration: {
          'source': 'I23168:227241;20743:187',
          'scope': 'Isolated original-head engineering projection, not native/anatomical approval',
          'paintedYawRadians': yaw(),
        },
      );

      await tester.pumpWidget(guide(IdentityFacePoseVisual.centre));
      await tester.pumpAndSettle();
      expect(yaw(), 0);
      await capture('centre');
      await tester.pumpWidget(guide(IdentityFacePoseVisual.left));
      await tester.pump(AccountMenuTokens.pagePush ~/ 2);
      expect(yaw(), lessThan(0));
      expect(yaw(), greaterThan(-SettingsFaceGuideMotion.maximumYaw));
      await tester.pumpAndSettle();
      expect(yaw(), closeTo(-SettingsFaceGuideMotion.maximumYaw, .0001));
      await capture('left');
      await tester.pumpWidget(guide(IdentityFacePoseVisual.right));
      expect(yaw(), lessThan(0));
      var low = 0.0, high = 1.0;
      for (var i = 0; i < 24; i++) {
        final middle = (low + high) / 2;
        if (AccountMenuTokens.enterCurve.transform(middle) < .5) {
          low = middle;
        } else {
          high = middle;
        }
      }
      await tester.pump(
        Duration(
          microseconds:
              (AccountMenuTokens.pagePush.inMicroseconds * (low + high) / 2)
                  .round(),
        ),
      );
      // Cubic inversion uses Flutter's sampled curve solver. The captured
      // crossing must be within1% of the20-degree bound, rather than claiming
      // an exact mathematical-zero timestamp from its finite precision.
      expect(yaw().abs(), lessThan(SettingsFaceGuideMotion.maximumYaw / 100));
      await capture('crossing-centre');
      await tester.pumpAndSettle();
      expect(yaw(), closeTo(SettingsFaceGuideMotion.maximumYaw, .0001));
      await capture('right');
      await tester.pumpWidget(
        guide(IdentityFacePoseVisual.left, reduced: true),
      );
      await tester.pump();
      expect(yaw(), closeTo(-SettingsFaceGuideMotion.maximumYaw, .0001));
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'adverse server assessment reduces ticks and displays its reason without advancing poses',
    (tester) async {
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          IdentityFaceCameraScreen(
            preview: const ColoredBox(color: Colors.blueGrey),
            feedback: feedback(
              fraction: .12,
              quality: 'invalid',
              pose: 'centre',
              accepted: [],
              reason: 'face_outside_frame',
            ),
            onClose: () {},
            onSwitch: null,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('identity.face.colored-ticks.8')),
        findsOneWidget,
      );
      expect(find.text('Move your face inside the oval'), findsOneWidget);
      expect(find.text('Capturing automatically · 12%'), findsOneWidget);
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('face.capture')),
        'phase08-face-invalid',
        configuration: {
          'source': '23168:227240',
          'scope': 'D315 adverse feedback on explicit diagnostic preview; guide requests centre, not native approval',
        },
      );
      expect(tester.takeException(), isNull);
    },
  );
}
