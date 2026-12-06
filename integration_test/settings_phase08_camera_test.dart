import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/platform/identity_camera_adapter.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/identity_document_capture_controller.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/identity_capture_screens.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/identity_document_camera_screen.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/identity_document_camera_surface.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/platform/identity_camera.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

/// Actual native SDK/permission/media probe, not a completed KYC product flow,
/// source-fidelity check, biometric assessment or physical-pose calibration.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'actual camera permission, rear JPEG and silent video/live samples on an available lens',
    (tester) async {
      final port = NativeIdentityCameraPort();
      addTearDown(port.stopAll);
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: Text('KYC native SDK probe'))),
      );
      await tester.pumpAndSettle();
      final initial = await port.access();
      final access = initial == IdentityCameraAccess.granted
          ? initial
          : await port.requestAccess().timeout(const Duration(seconds: 90));
      expect(access, IdentityCameraAccess.granted);
      IdentityCameraConfiguration configuration(IdentityCameraFacing facing) =>
          IdentityCameraConfiguration(
            facing: facing,
            maximumImageBytes: 3000000,
            maximumClipBytes: 20000000,
            sampleInterval: const Duration(milliseconds: 250),
          );
      final rear = await port.open(configuration(IdentityCameraFacing.rear));
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: rear.buildPreview())),
      );
      await tester.pumpAndSettle();
      final jpeg = await rear.captureJpeg();
      final decoded = image.decodeJpg(jpeg);
      expect(decoded, isNotNull);
      expect(decoded!.width, greaterThan(0));
      expect(decoded.height, greaterThan(0));
      await tester.pumpWidget(const SizedBox.shrink());
      await rear.stop();

      final hasFront = (await availableCameras()).any(
        (camera) => camera.lensDirection == CameraLensDirection.front,
      );
      if (!hasFront) {
        await expectLater(
          port.open(configuration(IdentityCameraFacing.front)),
          throwsA(
            isA<IdentityCameraFailure>().having(
              (e) => e.code,
              'code',
              'camera_unavailable',
            ),
          ),
        );
      }
      // Diagnostic fallback only. Product never substitutes the rear lens for
      // a requested Face camera. An absent front camera stays an explicit gap.
      final videoFacing = hasFront
          ? IdentityCameraFacing.front
          : IdentityCameraFacing.rear;
      final front = await port.open(configuration(videoFacing));
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: front.buildPreview())),
      );
      await tester.pumpAndSettle();
      final samples = <IdentityCameraSample>[];
      final gotSamples = Completer<void>();
      final subscription = front.samples.listen(
        (sample) {
          samples.add(sample);
          if (samples.length >= 3 && !gotSamples.isCompleted) {
            gotSamples.complete();
          }
        },
        onError: (Object error, StackTrace stack) {
          if (!gotSamples.isCompleted) gotSamples.completeError(error, stack);
        },
      );
      try {
        final starting = front.startRecording();
        await expectLater(
          front.captureJpeg(),
          throwsA(
            isA<IdentityCameraFailure>().having(
              (e) => e.code,
              'code',
              'camera_busy',
            ),
          ),
        );
        await starting;
        await gotSamples.future.timeout(const Duration(seconds: 25));
        final clip = await front.finishRecording();
        expect(clip.length, greaterThan(12));
        expect(String.fromCharCodes(clip.sublist(4, 8)), 'ftyp');
        for (final (index, sample) in samples.indexed) {
          expect(sample.facing, videoFacing);
          expect(sample.sequence, greaterThan(index));
          expect(image.decodeJpg(sample.jpeg), isNotNull);
          expect(sample.width, greaterThan(0));
          expect(sample.height, greaterThan(0));
          expect(sample.sensorOrientation, anyOf(0, 90, 180, 270));
          expect(sample.deviceOrientation, isNotEmpty);
        }
        binding.reportData = {
          'scope': 'native SDK probe; no KYC route/backend/liveness proof',
          'initialPermission': initial.name,
          'finalPermission': access.name,
          'rearJpegBytes': jpeg.length,
          'rearWidth': decoded.width,
          'rearHeight': decoded.height,
          'videoFacing': videoFacing.name,
          'frontCameraAvailable': hasFront,
          'frontCameraVerified': hasFront,
          'silentMp4Bytes': clip.length,
          'liveSamples': samples.length,
          'sampleWidth': samples.first.width,
          'sampleHeight': samples.first.height,
          'sensorOrientation': samples.first.sensorOrientation,
          'physicalMirroringVerified': false,
          'iOSVerified': false,
        };
        // Safe scalar evidence only. Never log media bytes or a native file path.
        debugPrint('KYC_NATIVE_CAMERA_PROBE ${binding.reportData}');
      } finally {
        await subscription.cancel();
        await tester.pumpWidget(const SizedBox.shrink());
        await port.stopAll();
      }
      await expectLater(
        front.captureJpeg(),
        throwsA(isA<IdentityCameraFailure>()),
      );
      expect(tester.takeException(), isNull);
    },
    timeout: const Timeout(Duration(minutes: 4)),
  );

  testWidgets(
    'real rear-camera review confirms via authenticated HTTP before back capture and selfie tips',
    (tester) async {
      DevOtpApi.debugReset();
      final server = await bindDevApiServer(
        port: 0,
        mediaBase: 'http://127.0.0.1:8788',
        loadAsset: (key) async {
          try {
            return await rootBundle.load(key);
          } catch (_) {
            return null;
          }
        },
      );
      addTearDown(() => server.close(force: true));
      final base = Uri.parse('http://127.0.0.1:${server.port}/');
      final transport = IoJsonTransport(cookies: MemorySessionCookieStore());
      addTearDown(transport.close);
      final login = await transport.send(
        uri: base.resolve('auth/phone/password'),
        method: JsonMethod.post,
        body: {'phone': '+989120001111', 'password': DevOtpApi.phonePassword},
      );
      expect(login.status, 200);
      final identity = await HttpDevSessionClient(transport, base).current();
      final port = NativeIdentityCameraPort();
      addTearDown(port.stopAll);
      final initialCameraAccess = await port.access();
      expect(
        initialCameraAccess == IdentityCameraAccess.granted
            ? initialCameraAccess
            : await port.requestAccess().timeout(const Duration(seconds: 90)),
        IdentityCameraAccess.granted,
        reason: 'Actual OS camera permission; no pm-grant shortcut.',
      );
      final gateway = HttpIdentityVerificationGateway(transport, base);
      final c = ProviderContainer(
        overrides: [
          identityCameraPortProvider.overrideWithValue(port),
          identityVerificationGatewayProvider.overrideWithValue(gateway),
        ],
      );
      addTearDown(c.dispose);
      c.read(sessionScopeProvider.notifier).advance(identity.id);
      c.read(sessionControllerProvider.notifier).update(SessionStatus.signedIn);
      final commands = c.read(identityVerificationControllerProvider.notifier);
      expect(await commands.start(), isTrue);
      expect(
        await commands.send(IdentityVerificationAction.document, {
          'country': 'IR',
          'document': 'nationalCard',
        }),
        isTrue,
      );
      final capture = c.read(
        identityDocumentCaptureControllerProvider.notifier,
      );
      expect(await capture.open(), isTrue);
      final camera = c.read(identityDocumentCaptureControllerProvider).camera!;
      Future<bool>? taking;
      Widget cameraHost(
        IdentityCameraDocumentVisual kind,
        IdentityCameraSession active,
      ) => MaterialApp(
        key: ValueKey('native.document-camera.${kind.name}'),
        themeAnimationDuration: Duration.zero,
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: UiIdentityScope(
          routeName: 'identity.native-camera.probe',
          child: IdentityDocumentCameraScreen(
            kind: kind,
            document: IdentityDocumentVisual.nationalCard,
            preview: active.buildPreview(),
            onClose: () {},
            onCapture: () {
              taking = capture.capture();
            },
            onGallery: null,
            onFlash: null,
          ),
        ),
      );
      await tester.pumpWidget(
        cameraHost(IdentityCameraDocumentVisual.front, camera),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('identity.camera.guide')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('account.identity.front-camera.capture')),
      );
      await tester.pump();
      expect(taking, isNotNull);
      expect(await taking!.timeout(const Duration(seconds: 25)), isTrue);
      final photo = c
          .read(identityDocumentCaptureControllerProvider)
          .photograph!;
      expect(image.decodeJpg(photo), isNotNull);
      final draft = c.read(identityVerificationControllerProvider).snapshot!;
      final beforeConfirm = await gateway.fetch(
        draft.id,
        IdentityVerificationRequest(),
      );
      expect(beforeConfirm.step, IdentityVerificationStep.frontCamera);
      expect(beforeConfirm.frontReference, isNull);
      Future<bool>? confirmation;
      var retakePressed = false;
      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('identity.review.native-host'),
          themeAnimationDuration: Duration.zero,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: UiIdentityScope(
            routeName: 'identity.native-review.probe',
            child: IdentityFrontReviewScreen(
              jpeg: photo,
              onBack: () {},
              onContinue: () {
                confirmation = capture.submit();
              },
              onRetake: () {
                retakePressed = true;
              },
              hasUnread: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final confirm = find.byWidgetPredicate(
        (w) =>
            w is AppButton &&
            w.elementId == 'account.identity.front-review.primary',
      );
      await tester.ensureVisible(confirm);
      await tester.tap(confirm);
      await tester.pump();
      expect(confirmation, isNotNull);
      expect(await confirmation!.timeout(const Duration(seconds: 25)), isTrue);
      expect(retakePressed, isFalse);
      final accepted = c.read(identityVerificationControllerProvider).snapshot!;
      expect(accepted.step, IdentityVerificationStep.backCamera);
      expect(accepted.frontReference, isNotNull);
      expect(
        c.read(identityDocumentCaptureControllerProvider).photograph,
        isNull,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      expect(await capture.open(), isTrue);
      taking = null;
      await tester.pumpWidget(
        cameraHost(
          IdentityCameraDocumentVisual.back,
          c.read(identityDocumentCaptureControllerProvider).camera!,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('identity.camera.guide')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('account.identity.back-camera.capture')),
      );
      await tester.pump();
      expect(taking, isNotNull);
      expect(await taking!.timeout(const Duration(seconds: 25)), isTrue);
      final finalServer = await gateway.fetch(
        draft.id,
        IdentityVerificationRequest(),
      );
      expect(finalServer.step, IdentityVerificationStep.selfieTips);
      expect(finalServer.frontReference, accepted.frontReference);
      expect(finalServer.backReference, isNotNull);
      expect(finalServer.videoReference, isNull);
      expect(finalServer.resultReference, isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(await capture.stop(), isTrue);
      await port.stopAll();
      debugPrint(
        'KYC_NATIVE_DOCUMENT_HTTP_PROBE localReviewBeforeUpload=true frontAck=true backAck=true serverStep=selfieTips resultGranted=false sourceCameraGuide=true nativeShutterPressed=true',
      );
      expect(tester.takeException(), isNull);
    },
    timeout: const Timeout(Duration(minutes: 4)),
  );
}
