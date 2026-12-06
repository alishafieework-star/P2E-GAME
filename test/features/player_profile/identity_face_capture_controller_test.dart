import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/identity_face_capture_controller.dart';
import 'package:mygame_p2e/shared/platform/identity_camera.dart';
import 'package:mygame_p2e/shared/session/session.dart';

import '../../support/dev_session_http_client.dart';
import 'identity_verification_contract_test.dart' as protocol;

final _jpeg = Uint8List.fromList(base64Decode(protocol.image['data']!));
final _clip = Uint8List.fromList(base64Decode(protocol.clip['data']!));

class _Session implements IdentityCameraSession {
  final frames = StreamController<IdentityCameraSample>.broadcast(sync: true);
  int starts = 0, finishes = 0;
  bool stopped = false;
  Completer<void>? starting, startEntered;
  @override
  Widget buildPreview() => const SizedBox.shrink();
  @override
  Stream<IdentityCameraSample> get samples => frames.stream;
  @override
  Future<Uint8List> captureJpeg() async => throw UnimplementedError();
  @override
  Future<void> startRecording() async {
    starts++;
    startEntered?.complete();
    await starting?.future;
  }

  @override
  Future<Uint8List> finishRecording() async {
    finishes++;
    return _clip;
  }

  @override
  Future<void> stop() async {
    stopped = true;
    if (!frames.isClosed) unawaited(frames.close());
  }

  void emit(
    int sequence, {
    IdentityCameraFacing facing = IdentityCameraFacing.front,
  }) => frames.add(
    IdentityCameraSample(
      jpeg: _jpeg,
      width: 640,
      height: 480,
      sensorOrientation: 270,
      deviceOrientation: 'portraitUp',
      facing: facing,
      sequence: sequence,
    ),
  );
}

class _Port implements IdentityCameraPort {
  IdentityCameraAccess permission = IdentityCameraAccess.granted;
  IdentityCameraAccess requestResult = IdentityCameraAccess.granted;
  int requests = 0;
  final sessions = <_Session>[];
  IdentityCameraFailure? failure;
  _Session? next;
  @override
  Future<IdentityCameraAccess> access() async => permission;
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
    expect(configuration.facing, IdentityCameraFacing.front);
    if (failure case final error?) throw error;
    final session = next ?? _Session();
    next = null;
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

Future<
  ({
    ProviderContainer c,
    _Port port,
    IdentityVerificationController commands,
    IdentityFaceCaptureController face,
    DevSessionHttpBackend backend,
  })
>
host() async {
  final token = protocol.login(),
      h = await protocol.host(token),
      port = _Port();
  final c = ProviderContainer(
    overrides: [
      identityVerificationGatewayProvider.overrideWithValue(h.gateway),
      identityCameraPortProvider.overrideWithValue(port),
    ],
  );
  addTearDown(c.dispose);
  c
      .read(sessionScopeProvider.notifier)
      .advance(DevOtpApi.identityForSession(token)!['id']);
  c.read(sessionControllerProvider.notifier).update(SessionStatus.signedIn);
  final commands = c.read(identityVerificationControllerProvider.notifier);
  expect(await commands.start(), isTrue);
  Future<void> send(
    IdentityVerificationAction action, [
    Map<String, Object?> values = const {},
  ]) async {
    expect(await commands.send(action, values), isTrue);
  }

  await send(IdentityVerificationAction.document, {
    'country': 'IR',
    'document': 'nationalCard',
  });
  await send(IdentityVerificationAction.continueStep);
  await send(IdentityVerificationAction.captureFront, protocol.image);
  await send(IdentityVerificationAction.continueStep);
  await send(IdentityVerificationAction.captureBack, protocol.image);
  return (
    c: c,
    port: port,
    commands: commands,
    face: c.read(identityFaceCaptureControllerProvider.notifier),
    backend: h.backend,
  );
}

Future<void> until(bool Function() condition) async {
  for (var i = 0; i < 100 && !condition(); i++) {
    await Future<void>.delayed(Duration.zero);
  }
  expect(condition(), isTrue, reason: 'Bounded state condition did not arrive');
}

Future<void> _emit(ProviderContainer c, _Session session, int i) async {
  session.emit(i);
  await until(
    () =>
        c
                .read(identityVerificationControllerProvider)
                .snapshot!
                .feedback!
                .sequence >=
            i ||
        c.read(identityFaceCaptureControllerProvider).error != null,
  );
}

void main() {
  setUp(DevOtpApi.debugReset);
  test('front recording submits real port samples; server completion then clip ACK advances to Name', () async {
    final h = await host();
    expect(await h.face.open(), isTrue);
    final s = h.port.sessions.single;
    for (var i = 1; i <= 12; i++) {
      await _emit(h.c, s, i);
    }
    await until(
      () =>
          h.c.read(identityVerificationControllerProvider).snapshot!.step ==
          IdentityVerificationStep.name,
    );
    expect(s.starts, 1);
    expect(s.finishes, 1);
    expect(s.stopped, isTrue);
    expect(h.c.read(identityFaceCaptureControllerProvider).streaming, isFalse);
    expect(h.c.read(identityFaceCaptureControllerProvider).error, isNull);
    expect(
      h.c
          .read(identityVerificationControllerProvider)
          .snapshot!
          .feedback!
          .acceptedPoses
          .map((p) => p.name),
      ['centre', 'left', 'right'],
    );
  });
  test(
    'adverse server frames never finish recording or grant a pose',
    () async {
      DevIdentityVerificationApi.debugFaceScenario['+989120001111'] = 'adverse';
      final h = await host();
      expect(await h.face.open(), isTrue);
      final s = h.port.sessions.single;
      for (var i = 1; i <= 12; i++) {
        await _emit(h.c, s, i);
      }
      expect(s.finishes, 0);
      expect(
        h.c
            .read(identityVerificationControllerProvider)
            .snapshot!
            .feedback!
            .acceptedPoses,
        isEmpty,
      );
      expect(await h.face.suspend(), isTrue);
      expect(s.stopped, isTrue);
      expect(s.finishes, 0);
    },
  );
  test('lost frame response aborts partial clip and retries into a fresh server attempt retaining documents', () async {
    final h = await host();
    expect(await h.face.open(), isTrue);
    final original = h.c.read(identityVerificationControllerProvider).snapshot!;
    var lost = false;
    h.backend.afterResponse = (uri, response) async {
      if (uri.path.endsWith('/identity/command') && !lost) {
        lost = true;
        throw const SocketException('Controlled lost frame');
      }
    };
    h.port.sessions.single.emit(1);
    await until(
      () => h.c.read(identityFaceCaptureControllerProvider).error != null,
    );
    expect(h.port.sessions.first.stopped, isTrue);
    expect(
      h.c.read(identityVerificationControllerProvider).operationUncertain,
      isTrue,
    );
    expect(await h.face.retry(), isTrue);
    final restarted = h.c
        .read(identityVerificationControllerProvider)
        .snapshot!;
    expect(restarted.attemptId, isNot(original.attemptId));
    expect(restarted.frontReference, original.frontReference);
    expect(restarted.backReference, original.backReference);
    expect(restarted.feedback!.acceptedPoses, isEmpty);
    expect(restarted.feedback!.sequence, 0);
    expect(h.port.sessions.length, 2);
    expect(h.port.sessions.first.finishes, 0);
    await h.face.suspend();
  });
  test('lost final clip ACK retries its immutable operation without recording or resetting accepted poses', () async {
    final h = await host();
    expect(await h.face.open(), isTrue);
    var lost = false;
    h.backend.afterResponse = (uri, response) async {
      if (uri.path.endsWith('/identity/command') &&
          !lost &&
          (jsonDecode(response.body) as Map)['step'] == 'name') {
        lost = true;
        throw const SocketException('Controlled lost clip ACK');
      }
    };
    final s = h.port.sessions.single;
    for (var i = 1; i <= 12; i++) {
      await _emit(h.c, s, i);
    }
    await until(
      () => h.c.read(identityFaceCaptureControllerProvider).error != null,
    );
    expect(s.stopped, isTrue);
    expect(s.finishes, 1);
    expect(await h.face.retry(), isTrue);
    expect(h.port.sessions.length, 1);
    expect(
      h.c.read(identityVerificationControllerProvider).snapshot!.step,
      IdentityVerificationStep.name,
    );
  });
  test('permission explanation precedes OS request; denied or missing front hardware is explicit', () async {
    final h = await host();
    h.port.permission = IdentityCameraAccess.denied;
    expect(await h.face.open(), isFalse);
    expect(h.port.requests, 0);
    expect(
      h.c.read(identityFaceCaptureControllerProvider).error,
      'camera_explanation_required',
    );
    h.port.requestResult = IdentityCameraAccess.denied;
    expect(await h.face.open(explanationAccepted: true), isFalse);
    expect(h.port.requests, 1);
    h.port.permission = IdentityCameraAccess.granted;
    h.port.failure = const IdentityCameraFailure('camera_unavailable');
    expect(await h.face.open(), isFalse);
    expect(
      h.c.read(identityFaceCaptureControllerProvider).error,
      'camera_unavailable',
    );
    expect(h.port.sessions, isEmpty);
  });
  test('late recording start is retired when account changes', () async {
    final h = await host();
    final s = _Session()
      ..starting = Completer<void>()
      ..startEntered = Completer<void>();
    h.port.next = s;
    final opening = h.face.open();
    await s.startEntered!.future;
    h.c.read(sessionScopeProvider.notifier).advance('different_actor');
    s.starting!.complete();
    expect(await opening, isFalse);
    await until(() => s.stopped);
    expect(h.c.read(identityFaceCaptureControllerProvider).camera, isNull);
    expect(h.c.read(identityVerificationControllerProvider).snapshot, isNull);
  });
  test('rear samples cannot masquerade as front liveness capture', () async {
    final h = await host();
    expect(await h.face.open(), isTrue);
    final s = h.port.sessions.single;
    s.emit(1, facing: IdentityCameraFacing.rear);
    await until(
      () => h.c.read(identityFaceCaptureControllerProvider).error != null,
    );
    expect(s.stopped, isTrue);
    expect(
      h.c.read(identityFaceCaptureControllerProvider).error,
      'invalid_camera_frame',
    );
    expect(
      h.c
          .read(identityVerificationControllerProvider)
          .snapshot!
          .feedback!
          .sequence,
      0,
    );
  });
  test(
    'frame backpressure drops extra samples instead of queuing biometric data',
    () async {
      final h = await host();
      expect(await h.face.open(), isTrue);
      final entered = Completer<void>(), release = Completer<void>();
      var blocked = false;
      h.backend.beforeResponse = (_, uri) async {
        if (uri.path.endsWith('/identity/command') && !blocked) {
          blocked = true;
          entered.complete();
          await release.future;
        }
      };
      final before = h.backend.requests, camera = h.port.sessions.single;
      camera.emit(1);
      await entered.future;
      for (var i = 2; i <= 50; i++) {
        camera.emit(i);
      }
      expect(h.backend.requests, before + 1);
      release.complete();
      await until(
        () =>
            h.c
                .read(identityVerificationControllerProvider)
                .snapshot!
                .feedback!
                .sequence ==
            1,
      );
      camera.emit(51);
      await until(
        () =>
            h.c
                .read(identityVerificationControllerProvider)
                .snapshot!
                .feedback!
                .sequence ==
            2,
      );
      expect(h.backend.requests, before + 2);
      await h.face.suspend();
    },
  );
  test('late frame response cannot populate a replacement account', () async {
    final h = await host();
    expect(await h.face.open(), isTrue);
    final entered = Completer<void>(), release = Completer<void>();
    h.backend.afterResponse = (uri, _) async {
      if (uri.path.endsWith('/identity/command')) {
        entered.complete();
        await release.future;
      }
    };
    final camera = h.port.sessions.single;
    camera.emit(1);
    await entered.future;
    h.c.read(sessionScopeProvider.notifier).advance('new_frame_actor');
    release.complete();
    await until(() => camera.stopped);
    expect(h.c.read(identityFaceCaptureControllerProvider).camera, isNull);
    expect(h.c.read(identityVerificationControllerProvider).snapshot, isNull);
    expect(h.c.read(identityFaceCaptureControllerProvider).streaming, isFalse);
  });
  testWidgets(
    'server-supplied recording deadline only aborts, never completes capture',
    (tester) async {
      await tester.pumpWidget(const SizedBox());
      final h = await host();
      expect(await h.face.open(), isTrue);
      final limit = h.c
          .read(identityVerificationControllerProvider)
          .options!
          .maximumFaceDuration;
      await tester.pump(limit);
      // Timer fires in the test clock; Riverpod/native-port futures can finish
      // in their original zone. Observe that cleanup instead of assuming a
      // single animation pump waits for asynchronous camera disposal.
      for (
        var i = 0;
        i < 20 && h.c.read(identityFaceCaptureControllerProvider).busy;
        i++
      ) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump();
      }
      final state = h.c.read(identityFaceCaptureControllerProvider);
      expect(
        state.error,
        'capture_timeout',
        reason:
            'limit=$limit busy=${state.busy} streaming=${state.streaming} stopped=${h.port.sessions.single.stopped}',
      );
      expect(state.streaming, isFalse);
      expect(h.port.sessions.single.stopped, isTrue);
      expect(h.port.sessions.single.finishes, 0);
      expect(
        h.c
            .read(identityVerificationControllerProvider)
            .snapshot!
            .feedback!
            .captureComplete,
        isFalse,
      );
    },
  );
}
