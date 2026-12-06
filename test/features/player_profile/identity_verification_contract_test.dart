import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/session/session.dart';

import '../../support/dev_session_http_client.dart';

final _base = Uri.parse('https://identity.test/');

class _LiveHttp extends HttpOverrides {}

var _counter = 0;
String nonce() => 'identity_request_${(_counter++).toString().padLeft(8, '0')}';
// Deliberate envelope-only media for the mock protocol. These fixtures do not
// claim to be a photograph/clip, camera capture or biometric/liveness evidence.
final image = {
  'contentType': 'image/jpeg',
  'data': base64Encode([255, 216, 255, 217]),
};
final clip = {
  'contentType': 'video/mp4',
  'data': base64Encode([0, 0, 0, 12, 102, 116, 121, 112, 0, 0, 0, 0]),
};

String login([String phone = '+989120001111']) {
  final response = DevOtpApi.handle(
    OtpApiRequest(
      method: 'POST',
      path: '/auth/phone/password',
      body: jsonEncode({'phone': phone, 'password': DevOtpApi.phonePassword}),
    ),
  );
  expect(response.status, 200);
  return Cookie.fromSetCookieValue(response.headers['set-cookie']!).value;
}

Future<
  ({
    HttpIdentityVerificationGateway gateway,
    IoJsonTransport transport,
    DevSessionHttpBackend backend,
  })
>
host(String token) async {
  final cookies = MemorySessionCookieStore();
  await cookies.writeAll({
    _base.host: {'AuthToken': token},
  });
  final backend = DevSessionHttpBackend();
  final transport = IoJsonTransport(
    cookies: cookies,
    clientFactory: () => DevSessionHttpClient(backend),
  );
  addTearDown(transport.close);
  return (
    gateway: HttpIdentityVerificationGateway(transport, _base),
    transport: transport,
    backend: backend,
  );
}

Future<IdentityVerificationSnapshot> act(
  IdentityVerificationGateway gateway,
  IdentityVerificationSnapshot snapshot,
  IdentityVerificationAction action, [
  Map<String, Object?> values = const {},
]) => gateway.command(
  snapshot.id,
  action.wire,
  snapshot.revision,
  nonce(),
  values,
  IdentityVerificationRequest(),
);

Future<IdentityVerificationSnapshot> faceStage(
  IdentityVerificationGateway gateway, {
  IdentityDocumentKind document = IdentityDocumentKind.nationalCard,
}) async {
  var s = await gateway.start(nonce(), IdentityVerificationRequest());
  s = await act(gateway, s, IdentityVerificationAction.document, {
    'country': 'IR',
    'document': document.name,
  });
  expect(s.step, IdentityVerificationStep.frontTips);
  s = await act(gateway, s, IdentityVerificationAction.continueStep);
  s = await act(gateway, s, IdentityVerificationAction.captureFront, image);
  expect(s.step, IdentityVerificationStep.frontReview);
  s = await act(gateway, s, IdentityVerificationAction.continueStep);
  s = await act(gateway, s, IdentityVerificationAction.captureBack, image);
  expect(s.step, IdentityVerificationStep.selfieTips);
  return act(gateway, s, IdentityVerificationAction.continueStep);
}

void main() {
  setUp(() {
    DevOtpApi.debugReset();
    _counter = 0;
  });

  test('authenticated complete server step machine; pose quality is independent of final result', () async {
    final listener = await bindDevApiServer(
      loadAsset: (_) async => null,
      mediaBase: 'http://127.0.0.1:8788',
      port: 0,
    );
    addTearDown(() => listener.close(force: true));
    final base = Uri.parse('http://127.0.0.1:${listener.port}/');
    Future<IoJsonTransport> authenticate(String phone) async {
      final transport = IoJsonTransport(
        cookies: MemorySessionCookieStore(),
        clientFactory: () =>
            HttpOverrides.runWithHttpOverrides(HttpClient.new, _LiveHttp()),
      );
      addTearDown(transport.close);
      final result = await transport.send(
        uri: base.resolve('auth/phone/password'),
        method: JsonMethod.post,
        body: {'phone': phone, 'password': DevOtpApi.phonePassword},
      );
      expect(result.status, 200);
      return transport;
    }

    final transport = await authenticate('+989120001111');
    final other = await authenticate('+989130001111');
    final gateway = HttpIdentityVerificationGateway(transport, base);
    Future<Map> shop(
      IoJsonTransport transport,
      String action, {
      String? reference,
    }) async {
      final result = await transport.send(
        uri: base.resolve('v1/shop/physical'),
        method: JsonMethod.post,
        body: {
          'action': action,
          'sku': 'iphone-18-pro',
          'reference': ?reference,
          'verifiedIdentity': true, // Forged body field must be ignored.
        },
      );
      expect(result.status, 200);
      return jsonDecode(result.body) as Map;
    }

    Future<bool> verificationNeeded(IoJsonTransport transport) async {
      final result = await transport.send(
        uri: base.resolve('v1/missions/account-menu'),
        method: JsonMethod.get,
      );
      expect(result.status, 200);
      return (jsonDecode(result.body) as Map)['verificationNeeded'] as bool;
    }

    expect(await verificationNeeded(transport), isTrue);
    final options = await gateway.options(IdentityVerificationRequest());
    expect(options.documents.map((d) => d.kind), IdentityDocumentKind.values);
    var s = await faceStage(gateway);
    expect(s.step, IdentityVerificationStep.faceCamera);
    await expectLater(
      act(gateway, s, IdentityVerificationAction.faceClip, clip),
      throwsA(
        isA<IdentityVerificationFailure>().having(
          (e) => e.code,
          'code',
          'step_conflict',
        ),
      ),
    );
    final poses = <String>[];
    var previousAccepted = 0;
    for (var i = 0; i < 12; i++) {
      s = await act(gateway, s, IdentityVerificationAction.frame, image);
      final f = s.feedback!;
      if (f.acceptedPoses.length > previousAccepted) {
        poses.add(f.acceptedPoses.last.name);
        previousAccepted = f.acceptedPoses.length;
      }
      expect(s.step, IdentityVerificationStep.faceCamera);
      if (i == 4) {
        expect(f.ringFraction, lessThan(1));
        expect(f.acceptedPoses.length, 1);
      }
    }
    expect(poses, ['centre', 'left', 'right']);
    expect(s.feedback!.captureComplete, isTrue);
    expect(s.feedback!.recording, isFalse);
    expect(s.step.result, isFalse);
    s = await act(gateway, s, IdentityVerificationAction.faceClip, clip);
    expect(s.step, IdentityVerificationStep.name);
    s = await act(gateway, s, IdentityVerificationAction.name, {
      'firstName': 'Diagnostic',
      'lastName': 'Person',
    });
    expect(s.step, IdentityVerificationStep.details);
    await expectLater(
      act(gateway, s, IdentityVerificationAction.details, {
        'birthDate': '2026-02-30',
        'documentNumber': '1234567890',
      }),
      throwsA(isA<IdentityVerificationFailure>()),
    );
    s = await act(gateway, s, IdentityVerificationAction.details, {
      'birthDate': '2000-02-29',
      'documentNumber': '1234567890',
    });
    expect(s.step, IdentityVerificationStep.checking);
    expect(s.assessment!.pollAfter, const Duration(milliseconds: 750));
    expect(s.assessment!.action, IdentityAssessmentAction.wait);
    final pending = await shop(transport, 'start');
    expect(pending['step'], 'identity');
    s = await gateway.fetch(s.id, IdentityVerificationRequest());
    expect(s.step, IdentityVerificationStep.checking);
    s = await gateway.fetch(s.id, IdentityVerificationRequest());
    expect(s.step, IdentityVerificationStep.verified);
    expect(s.resultReference, isNotEmpty);
    expect(s.assessment!.action, IdentityAssessmentAction.returnToCaller);
    expect(s.assessment!.pollAfter, isNull);
    expect(await verificationNeeded(transport), isFalse);
    expect(await verificationNeeded(other), isTrue);
    expect(
      (await shop(
        transport,
        'read',
        reference: pending['reference'] as String,
      ))['step'],
      'verified',
    );
    expect((await shop(other, 'start'))['step'], 'identity');
  });

  test('foreign account, unsupported transitions, revision conflict, retake and cancellation remain server controlled', () async {
    final h = await host(login()), other = await host(login('+989130001111'));
    var s = await h.gateway.start(nonce(), IdentityVerificationRequest());
    await expectLater(
      other.gateway.fetch(s.id, IdentityVerificationRequest()),
      throwsA(isA<IdentityVerificationFailure>()),
    );
    await expectLater(
      act(h.gateway, s, IdentityVerificationAction.details, {}),
      throwsA(isA<IdentityVerificationFailure>()),
    );
    final previous = s;
    s = await act(h.gateway, s, IdentityVerificationAction.document, {
      'country': 'IR',
      'document': 'birthCertificate',
    });
    await expectLater(
      act(h.gateway, previous, IdentityVerificationAction.document, {
        'country': 'IR',
        'document': 'nationalCard',
      }),
      throwsA(isA<IdentityVerificationFailure>()),
    );
    s = await act(h.gateway, s, IdentityVerificationAction.continueStep);
    await expectLater(
      act(h.gateway, s, IdentityVerificationAction.captureFront, {
        'data': 'invalid',
        'contentType': 'image/jpeg',
      }),
      throwsA(isA<IdentityVerificationFailure>()),
    );
    s = await act(h.gateway, s, IdentityVerificationAction.captureFront, image);
    final firstRef = s.frontReference;
    s = await act(h.gateway, s, IdentityVerificationAction.retake);
    expect(s.frontReference, isNull);
    s = await act(h.gateway, s, IdentityVerificationAction.captureFront, image);
    expect(s.frontReference, isNot(firstRef));
    s = await act(h.gateway, s, IdentityVerificationAction.cancel);
    expect(s.step, IdentityVerificationStep.cancelled);
    await expectLater(
      act(h.gateway, s, IdentityVerificationAction.continueStep),
      throwsA(isA<IdentityVerificationFailure>()),
    );
  });

  test('adverse backend feedback never accepts a pose; cancelled/expired drafts cannot be resumed', () async {
    DevIdentityVerificationApi.debugFaceScenario['+989120001111'] = 'adverse';
    final h = await host(login());
    var s = await faceStage(h.gateway);
    for (var i = 0; i < 16; i++) {
      s = await act(h.gateway, s, IdentityVerificationAction.frame, image);
    }
    expect(s.feedback!.acceptedPoses, isEmpty);
    expect(s.feedback!.captureComplete, isFalse);
    DevIdentityVerificationApi.debugFaceScenario['+989120001111'] = 'offline';
    await expectLater(
      act(h.gateway, s, IdentityVerificationAction.frame, image),
      throwsA(isA<IdentityVerificationFailure>()),
    );
    final token = login('+989140001111');
    final started = DevOtpApi.handle(
      OtpApiRequest(
        method: 'POST',
        path: '/auth/identity/start',
        authToken: token,
        body: jsonEncode({'requestId': nonce()}),
      ),
      clock: () => DateTime.utc(2026, 1, 1),
    );
    final id = (jsonDecode(started.body) as Map)['sessionId'];
    final expired = DevOtpApi.handle(
      OtpApiRequest(
        method: 'POST',
        path: '/auth/identity/status',
        authToken: token,
        body: jsonEncode({'sessionId': id}),
      ),
      clock: () => DateTime.utc(2026, 1, 1, 1),
    );
    expect(expired.status, 410);
  });

  for (final result in ['inReview', 'rejected']) {
    test('Checking selects alternative $result only from backend', () async {
      DevIdentityVerificationApi.debugResult['+989120001111'] = result;
      final h = await host(login());
      var s = await faceStage(
        h.gateway,
        document: IdentityDocumentKind.drivingLicence,
      );
      for (var i = 0; i < 12; i++) {
        s = await act(h.gateway, s, IdentityVerificationAction.frame, image);
      }
      s = await act(h.gateway, s, IdentityVerificationAction.faceClip, clip);
      s = await act(h.gateway, s, IdentityVerificationAction.name, {
        'firstName': 'Diagnostic',
        'lastName': 'Person',
      });
      s = await act(h.gateway, s, IdentityVerificationAction.details, {
        'birthDate': '2000-01-01',
        'documentNumber': '1234567890',
      });
      await h.gateway.fetch(s.id, IdentityVerificationRequest());
      s = await h.gateway.fetch(s.id, IdentityVerificationRequest());
      expect(s.step.name, result);
      if (result == 'rejected') {
        final rejected = s;
        expect(s.assessment!.action, IdentityAssessmentAction.retakeBack);
        await expectLater(
          act(h.gateway, s, IdentityVerificationAction.retakeBack, {
            'resultReference': 'stale',
          }),
          throwsA(isA<IdentityVerificationFailure>()),
        );
        s = await act(h.gateway, s, IdentityVerificationAction.retakeBack, {
          'resultReference': s.resultReference,
        });
        expect(s.step, IdentityVerificationStep.backCamera);
        expect(s.attemptId, isNot(rejected.attemptId));
        expect(s.frontReference, rejected.frontReference);
        expect(s.videoReference, rejected.videoReference);
        expect(s.backReference, isNull);
        expect(s.resultReference, isNull);
        s = await act(
          h.gateway,
          s,
          IdentityVerificationAction.captureBack,
          image,
        );
        expect(s.step, IdentityVerificationStep.checking);
        expect(s.backReference, isNot(rejected.backReference));
        expect(s.documentNumber, rejected.documentNumber);
        DevIdentityVerificationApi.debugResult['+989120001111'] = 'verified';
        await h.gateway.fetch(s.id, IdentityVerificationRequest());
        s = await h.gateway.fetch(s.id, IdentityVerificationRequest());
        expect(s.step, IdentityVerificationStep.verified);
      } else {
        expect(s.assessment!.action, IdentityAssessmentAction.returnToCaller);
        expect(
          s.assessment!.rows.map((row) => row.kind),
          contains(IdentityAssessmentRowKind.manualReview),
        );
      }
    });
  }

  test('controller keeps immutable operation through lost response and rejects late account options', () async {
    final token = login(), h = await host(token);
    final c = ProviderContainer(
      overrides: [
        identityVerificationGatewayProvider.overrideWithValue(h.gateway),
      ],
    );
    addTearDown(c.dispose);
    c
        .read(sessionScopeProvider.notifier)
        .advance(DevOtpApi.identityForSession(token)!['id']);
    c.read(sessionControllerProvider.notifier).update(SessionStatus.signedIn);
    final controller = c.read(identityVerificationControllerProvider.notifier);
    expect(await controller.start(), isTrue);
    var lost = false;
    h.backend.afterResponse = (uri, response) async {
      if (uri.path.endsWith('/identity/command') && !lost) {
        lost = true;
        throw const SocketException('Controlled lost response');
      }
    };
    final values = <String, Object?>{
      'country': 'IR',
      'document': 'nationalCard',
    };
    expect(
      await controller.send(IdentityVerificationAction.document, values),
      isFalse,
    );
    expect(
      c.read(identityVerificationControllerProvider).operationUncertain,
      isTrue,
    );
    values['document'] = 'drivingLicence';
    expect(
      await controller.send(IdentityVerificationAction.continueStep),
      isFalse,
    );
    expect(await controller.retry(), isTrue);
    expect(
      c.read(identityVerificationControllerProvider).snapshot!.document,
      IdentityDocumentKind.nationalCard,
    );
    final arrived = Completer<void>(), release = Completer<void>();
    h.backend.beforeResponse = (_, uri) async {
      if (uri.path.endsWith('/identity/options')) {
        arrived.complete();
        await release.future;
      }
    };
    final loading = controller.load();
    await arrived.future;
    c.read(sessionScopeProvider.notifier).advance('another_verified_actor');
    release.complete();
    expect(await loading, isFalse);
    expect(c.read(identityVerificationControllerProvider).options, isNull);
    expect(c.read(identityVerificationControllerProvider).snapshot, isNull);
  });

  test('strict options/snapshots reject impossible dates and unconfirmed result shortcuts', () {
    expect(() => identityWireDate('2026-02-30'), throwsFormatException);
    expect(() => identityWireDate('2000-02-29'), returnsNormally);
    final base = {
      'sessionId': 's',
      'userId': 'u',
      'attemptId': 'a',
      'revision': 0,
      'expiresAt': '2026-12-05T10:00:00Z',
      'step': 'document',
      'country': 'IR',
      'document': 'nationalCard',
    };
    expect(
      () => IdentityVerificationSnapshot.fromJson({
        ...base,
        'step': 'verified',
        'resultReference': 'forged',
      }),
      throwsFormatException,
    );
    expect(
      () => IdentityVerificationSnapshot.fromJson({...base, 'revision': -1}),
      throwsFormatException,
    );
    expect(
      () => IdentityVerificationSnapshot.fromJson({
        ...base,
        'document': 'passport',
      }),
      throwsFormatException,
    );
    expect(IdentityVerificationAction.name.wire, 'name');
  });
}
