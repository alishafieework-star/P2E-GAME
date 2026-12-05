import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/identity_document_capture_controller.dart';
import 'package:mygame_p2e/shared/platform/identity_camera.dart';
import 'package:mygame_p2e/shared/platform/image_selection.dart';
import 'package:mygame_p2e/shared/session/session.dart';

import 'identity_verification_contract_test.dart' as protocol;
import '../../support/dev_session_http_client.dart';

final _jpeg = Uint8List.fromList(
  image.encodeJpg(image.Image(width: 8, height: 5)),
);
final _png = Uint8List.fromList(
  image.encodePng(image.Image(width: 8, height: 5)),
);

class _Session implements IdentityCameraSession {
  bool stopped = false, failStop = false;
  @override
  Widget buildPreview() => const SizedBox.shrink();
  @override
  Stream<IdentityCameraSample> get samples => const Stream.empty();
  @override
  Future<Uint8List> captureJpeg() async => _jpeg;
  @override
  Future<void> startRecording() async => throw UnimplementedError();
  @override
  Future<Uint8List> finishRecording() async => throw UnimplementedError();
  @override
  Future<void> stop() async {
    if (failStop) throw const IdentityCameraFailure('camera_cleanup_failed');
    stopped = true;
  }
}

class _Camera implements IdentityCameraPort {
  IdentityCameraAccess permission = IdentityCameraAccess.granted;
  IdentityCameraAccess requestResult = IdentityCameraAccess.granted;
  int requests = 0;
  final sessions = <_Session>[];
  Completer<IdentityCameraSession>? opening;
  Completer<void>? openEntered;
  Completer<IdentityCameraAccess>? accessGate;
  Completer<void>? accessEntered;
  @override
  Future<IdentityCameraAccess> access() async {
    final gate = accessGate;
    accessGate = null;
    if (gate != null) {
      accessEntered?.complete();
      return gate.future;
    }
    return permission;
  }

  @override
  Future<IdentityCameraAccess> requestAccess() async {
    requests++;
    return permission = requestResult;
  }

  @override
  Future<bool> openSettings() async => true;
  @override
  Future<IdentityCameraSession> open(
    IdentityCameraConfiguration configuration,
  ) async {
    expect(configuration.facing, IdentityCameraFacing.rear);
    expect(configuration.maximumImageBytes, 3000000);
    openEntered?.complete();
    final gate = opening;
    if (gate != null) return gate.future;
    final session = _Session();
    sessions.add(session);
    return session;
  }

  @override
  Future<void> stopAll() async {
    for (final s in sessions) {
      await s.stop();
    }
  }
}

class _Gallery implements ImageSelectionPort {
  Result<SelectedImage?> result = const Success(null);
  Completer<Result<SelectedImage?>>? pending;
  Completer<void>? entered;
  @override
  Future<Result<SelectedImage?>> choose({
    required int maxBytes,
    required String typeLabel,
  }) async {
    expect(maxBytes, 3000000);
    entered?.complete();
    return pending?.future ?? result;
  }
}

Future<
  ({
    ProviderContainer container,
    _Camera camera,
    _Gallery gallery,
    IdentityDocumentCaptureController capture,
    IdentityVerificationController commands,
    IdentityVerificationGateway gateway,
    DevSessionHttpBackend backend,
  })
>
host() async {
  final token = protocol.login();
  final h = await protocol.host(token);
  final camera = _Camera(), gallery = _Gallery();
  final container = ProviderContainer(
    overrides: [
      identityVerificationGatewayProvider.overrideWithValue(h.gateway),
      identityCameraPortProvider.overrideWithValue(camera),
      imageSelectionPortProvider.overrideWithValue(gallery),
    ],
  );
  addTearDown(container.dispose);
  container
      .read(sessionScopeProvider.notifier)
      .advance(DevOtpApi.identityForSession(token)!['id']);
  container
      .read(sessionControllerProvider.notifier)
      .update(SessionStatus.signedIn);
  final commands = container.read(
    identityVerificationControllerProvider.notifier,
  );
  expect(await commands.start(), isTrue);
  expect(
    await commands.send(IdentityVerificationAction.document, {
      'country': 'IR',
      'document': 'nationalCard',
    }),
    isTrue,
  );
  return (
    container: container,
    camera: camera,
    gallery: gallery,
    capture: container.read(identityDocumentCaptureControllerProvider.notifier),
    commands: commands,
    gateway: h.gateway,
    backend: h.backend,
  );
}

void main() {
  setUp(DevOtpApi.debugReset);
  test('background stops preview, blocks capture and rechecks authoritative state before reuse', () async {
    final h = await host();
    expect(await h.capture.open(), isTrue);
    final camera = h.camera.sessions.single;
    expect(await h.capture.suspend(), isTrue);
    expect(camera.stopped, isTrue);
    expect(
      h.container.read(identityDocumentCaptureControllerProvider).camera,
      isNull,
    );
    expect(await h.capture.capture(), isFalse);
    expect(await h.capture.open(explanationAccepted: true), isFalse);
    expect(await h.capture.resume(), isTrue);
    h.camera.permission = IdentityCameraAccess.denied;
    expect(await h.capture.open(), isFalse);
    expect(h.camera.requests, 0);
    expect(
      h.container.read(identityDocumentCaptureControllerProvider).access,
      IdentityCameraAccess.denied,
    );
  });
  test('background preserves reviewed media but never uploads before explicit resume/confirmation', () async {
    final h = await host();
    expect(await h.capture.open(), isTrue);
    expect(await h.capture.capture(), isTrue);
    final photograph = h.container
        .read(identityDocumentCaptureControllerProvider)
        .photograph;
    expect(await h.capture.suspend(), isTrue);
    expect(await h.capture.submit(), isFalse);
    expect(await h.capture.retake(), isFalse);
    expect(
      h.container.read(identityDocumentCaptureControllerProvider).photograph,
      same(photograph),
    );
    final server = await h.gateway.fetch(
      h.container.read(identityVerificationControllerProvider).snapshot!.id,
      IdentityVerificationRequest(),
    );
    expect(server.frontReference, isNull);
    expect(await h.capture.resume(), isTrue);
    expect(
      h.container.read(identityDocumentCaptureControllerProvider).photograph,
      same(photograph),
    );
    expect(await h.capture.submit(), isTrue);
    expect(
      h.container.read(identityVerificationControllerProvider).snapshot!.step,
      IdentityVerificationStep.backCamera,
    );
  });
  test(
    'a late retake acknowledgement cannot erase a newer actor draft photograph',
    () async {
      final h = await host();
      expect(await h.capture.open(), isTrue);
      expect(await h.capture.capture(), isTrue);
      expect(
        await h.commands.send(IdentityVerificationAction.captureFront, {
          'contentType': 'image/jpeg',
          'data': base64Encode(_jpeg),
        }),
        isTrue,
      );
      final entered = Completer<void>(), release = Completer<void>();
      var held = false;
      h.backend.beforeResponse = (_, uri) async {
        if (uri.path.endsWith('/identity/command') && !held) {
          held = true;
          entered.complete();
          await release.future;
        }
      };
      final retaking = h.capture.retake();
      await entered.future;
      final actor = h.container.read(sessionScopeProvider).userId;
      h.container.read(sessionScopeProvider.notifier).advance(actor);
      h.container.read(identityDocumentCaptureControllerProvider);
      expect(await h.commands.start(), isTrue);
      expect(
        await h.commands.send(IdentityVerificationAction.document, {
          'country': 'IR',
          'document': 'nationalCard',
        }),
        isTrue,
      );
      final next = h.container.read(
        identityDocumentCaptureControllerProvider.notifier,
      );
      h.gallery.result = Success(SelectedImage(name: 'next.png', bytes: _png));
      expect(await next.gallery(typeLabel: 'JPEG or PNG'), isTrue);
      final nextPhoto = h.container
          .read(identityDocumentCaptureControllerProvider)
          .photograph;
      release.complete();
      expect(await retaking, isFalse);
      expect(
        h.container.read(identityDocumentCaptureControllerProvider).photograph,
        same(nextPhoto),
      );
    },
  );
  test('permission is explained before OS request; front review is local until confirmation; back upload waits for ACK', () async {
    final h = await host();
    h.camera.permission = IdentityCameraAccess.denied;
    h.camera.requestResult = IdentityCameraAccess.denied;
    expect(await h.capture.open(), isFalse);
    expect(h.camera.requests, 0);
    expect(
      h.container.read(identityDocumentCaptureControllerProvider).error,
      'camera_explanation_required',
    );
    expect(await h.capture.open(explanationAccepted: true), isFalse);
    expect(h.camera.requests, 1);
    expect(
      h.container.read(identityDocumentCaptureControllerProvider).camera,
      isNull,
    );
    h.camera.requestResult = IdentityCameraAccess.granted;
    expect(await h.capture.open(explanationAccepted: true), isTrue);
    expect(await h.capture.capture(), isTrue);
    final local = h.container.read(identityDocumentCaptureControllerProvider);
    expect(local.photograph, orderedEquals(_jpeg));
    expect(local.camera, isNull);
    expect(() => local.photograph![0] = 0, throwsUnsupportedError);
    var server = await h.gateway.fetch(
      h.container.read(identityVerificationControllerProvider).snapshot!.id,
      IdentityVerificationRequest(),
    );
    expect(server.step, IdentityVerificationStep.frontCamera);
    expect(server.frontReference, isNull);
    expect(await h.capture.retake(), isTrue);
    expect(
      h.container.read(identityDocumentCaptureControllerProvider).photograph,
      isNull,
    );
    expect(await h.capture.open(), isTrue);
    expect(await h.capture.capture(), isTrue);
    expect(await h.capture.submit(), isTrue);
    expect(
      h.container.read(identityVerificationControllerProvider).snapshot!.step,
      IdentityVerificationStep.backCamera,
    );
    expect(
      h.container.read(identityDocumentCaptureControllerProvider).photograph,
      isNull,
    );
    expect(await h.capture.open(), isTrue);
    expect(await h.capture.capture(), isTrue);
    server = h.container.read(identityVerificationControllerProvider).snapshot!;
    expect(server.step, IdentityVerificationStep.selfieTips);
    expect(server.frontReference, isNotNull);
    expect(server.backReference, isNotNull);
    expect(h.camera.sessions.every((s) => s.stopped), isTrue);
  });
  test(
    'permanent/restricted denial does not repeatedly invoke the OS request',
    () async {
      final h = await host();
      for (final denied in [
        IdentityCameraAccess.permanentlyDenied,
        IdentityCameraAccess.restricted,
      ]) {
        h.camera.permission = denied;
        expect(await h.capture.open(explanationAccepted: true), isFalse);
        expect(
          h.container.read(identityDocumentCaptureControllerProvider).access,
          denied,
        );
      }
      expect(h.camera.requests, 0);
      expect(h.camera.sessions, isEmpty);
    },
  );
  test('gallery PNG is actual selected data; cancellation and invalid/oversize media preserve review', () async {
    final h = await host();
    h.gallery.result = Success(
      SelectedImage(name: 'selected.png', bytes: _png),
    );
    expect(await h.capture.gallery(typeLabel: 'JPEG or PNG'), isTrue);
    final selected = h.container
        .read(identityDocumentCaptureControllerProvider)
        .photograph!;
    h.gallery.result = const Success(null);
    expect(await h.capture.gallery(typeLabel: 'JPEG or PNG'), isFalse);
    expect(
      h.container.read(identityDocumentCaptureControllerProvider).photograph,
      same(selected),
    );
    h.gallery.result = Success(
      SelectedImage(
        name: 'not-trusted.jpg',
        bytes: Uint8List.fromList([1, 2, 3]),
      ),
    );
    expect(await h.capture.gallery(typeLabel: 'JPEG or PNG'), isFalse);
    expect(
      h.container.read(identityDocumentCaptureControllerProvider).photograph,
      same(selected),
    );
    h.gallery.result = Success(
      SelectedImage(name: 'large.jpg', bytes: Uint8List(3000001)),
    );
    expect(await h.capture.gallery(typeLabel: 'JPEG or PNG'), isFalse);
    expect(
      h.container.read(identityDocumentCaptureControllerProvider).photograph,
      same(selected),
    );
    expect(await h.capture.submit(), isTrue);
    expect(
      h.container.read(identityVerificationControllerProvider).snapshot!.step,
      IdentityVerificationStep.backCamera,
    );
    expect(h.camera.sessions, isEmpty);
  });
  test('lost front-upload response retries the immutable operation without losing or resending a second capture', () async {
    final token = protocol.login();
    final transport = await protocol.host(token);
    final camera = _Camera();
    final c = ProviderContainer(
      overrides: [
        identityVerificationGatewayProvider.overrideWithValue(
          transport.gateway,
        ),
        identityCameraPortProvider.overrideWithValue(camera),
      ],
    );
    addTearDown(c.dispose);
    c
        .read(sessionScopeProvider.notifier)
        .advance(DevOtpApi.identityForSession(token)!['id']);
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
    final capture = c.read(identityDocumentCaptureControllerProvider.notifier);
    expect(await capture.open(), isTrue);
    expect(await capture.capture(), isTrue);
    var lost = false;
    transport.backend.afterResponse = (uri, response) async {
      if (uri.path.endsWith('/identity/command') &&
          !lost &&
          (jsonDecode(response.body) as Map)['step'] == 'frontReview') {
        lost = true;
        throw const SocketException('Controlled upload response loss');
      }
    };
    expect(await capture.submit(), isFalse);
    expect(
      c.read(identityVerificationControllerProvider).operationUncertain,
      isTrue,
    );
    expect(await capture.retake(), isFalse);
    final photo = c.read(identityDocumentCaptureControllerProvider).photograph;
    final server = await transport.gateway.fetch(
      c.read(identityVerificationControllerProvider).snapshot!.id,
      IdentityVerificationRequest(),
    );
    expect(server.step, IdentityVerificationStep.frontReview);
    expect(await capture.submit(), isTrue);
    expect(
      c.read(identityVerificationControllerProvider).snapshot!.frontReference,
      server.frontReference,
    );
    expect(
      c.read(identityVerificationControllerProvider).snapshot!.step,
      IdentityVerificationStep.backCamera,
    );
    expect(photo, orderedEquals(_jpeg));
    expect(
      c.read(identityDocumentCaptureControllerProvider).photograph,
      isNull,
    );
  });
  test(
    'late camera open after actor replacement is disposed rather than adopted',
    () async {
      final h = await host();
      h.camera.opening = Completer<IdentityCameraSession>();
      h.camera.openEntered = Completer<void>();
      final opening = h.capture.open();
      await h.camera.openEntered!.future;
      h.container
          .read(sessionScopeProvider.notifier)
          .advance('different_verified_actor');
      expect(
        h.container.read(identityDocumentCaptureControllerProvider).camera,
        isNull,
      );
      final late = _Session();
      h.camera.opening!.complete(late);
      expect(await opening, isFalse);
      expect(late.stopped, isTrue);
      expect(
        h.container.read(identityDocumentCaptureControllerProvider).photograph,
        isNull,
      );
    },
  );
  test('late gallery selection after account replacement cannot populate the next account', () async {
    final h = await host();
    h.gallery.pending = Completer<Result<SelectedImage?>>();
    h.gallery.entered = Completer<void>();
    final selecting = h.capture.gallery(typeLabel: 'JPEG or PNG');
    await h.gallery.entered!.future;
    h.container
        .read(sessionScopeProvider.notifier)
        .advance('different_verified_actor');
    expect(
      h.container.read(identityDocumentCaptureControllerProvider).photograph,
      isNull,
    );
    h.gallery.pending!.complete(
      Success(SelectedImage(name: 'late.jpg', bytes: _jpeg)),
    );
    expect(await selecting, isFalse);
    expect(
      h.container.read(identityDocumentCaptureControllerProvider).photograph,
      isNull,
    );
  });
  test('late old permission result cannot overwrite a newer draft camera or access state', () async {
    final h = await host();
    h.camera.accessGate = Completer<IdentityCameraAccess>();
    h.camera.accessEntered = Completer<void>();
    final oldAccess = h.camera.accessGate!;
    final oldOpen = h.capture.open();
    await h.camera.accessEntered!.future;
    final actor = h.container.read(sessionScopeProvider).userId;
    h.container.read(sessionScopeProvider.notifier).advance(actor);
    expect(await h.commands.start(), isTrue);
    expect(
      await h.commands.send(IdentityVerificationAction.document, {
        'country': 'IR',
        'document': 'nationalCard',
      }),
      isTrue,
    );
    final next = h.container.read(
      identityDocumentCaptureControllerProvider.notifier,
    );
    expect(await next.open(), isTrue);
    final nextCamera = h.container
        .read(identityDocumentCaptureControllerProvider)
        .camera;
    oldAccess.complete(IdentityCameraAccess.denied);
    expect(await oldOpen, isFalse);
    expect(
      h.container.read(identityDocumentCaptureControllerProvider).camera,
      same(nextCamera),
    );
    expect(await next.capture(), isTrue);
    expect(
      h.container.read(identityDocumentCaptureControllerProvider).access,
      IdentityCameraAccess.granted,
    );
  });
  test('failed camera cleanup never uploads; explicit cleanup Retry retains ownership', () async {
    final h = await host();
    expect(await h.capture.open(), isTrue);
    h.camera.sessions.last.failStop = true;
    expect(await h.capture.capture(), isFalse);
    expect(
      h.container.read(identityDocumentCaptureControllerProvider).photograph,
      isNull,
    );
    expect(
      h.container
          .read(identityVerificationControllerProvider)
          .snapshot!
          .frontReference,
      isNull,
    );
    expect(
      h.container.read(identityDocumentCaptureControllerProvider).camera,
      same(h.camera.sessions.last),
    );
    h.camera.sessions.last.failStop = false;
    expect(await h.capture.stop(), isTrue);
    expect(
      h.container.read(identityDocumentCaptureControllerProvider).camera,
      isNull,
    );
    expect(h.camera.sessions.last.stopped, isTrue);
  });
}
