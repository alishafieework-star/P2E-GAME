import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/account_deletion.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/account_menu_data.dart';

import '../../support/dev_session_http_client.dart';

final _base = Uri.parse('https://deletion.test/');
final _now = DateTime.utc(2026, 12, 4, 12);
const _first = 'request_first_0123456789';
const _second = 'request_second_0123456789';
const _operation = 'operation_delete_0123456789';

class _LiveHttp extends HttpOverrides {}

String _login([String phone = '+989120001111']) {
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

OtpApiResponse _post(
  String token,
  String action,
  Map<String, Object?> body, {
  DateTime? now,
}) => DevOtpApi.handle(
  OtpApiRequest(
    method: 'POST',
    path: '/auth/account/delete/$action',
    body: jsonEncode(body),
    authToken: token,
  ),
  clock: () => now ?? _now,
);

Map<String, dynamic> _data(OtpApiResponse response) =>
    jsonDecode(response.body) as Map<String, dynamic>;

String _challenge(
  String token, {
  String request = _first,
  String channel = 'phone',
  DateTime? now,
}) {
  final response = _post(token, 'request', {
    'reason': 'privacy',
    'channel': channel,
    'requestId': request,
  }, now: now);
  expect(response.status, 200);
  return _data(response)['challenge'] as String;
}

Map<String, Object?> _confirmation(
  String challenge, {
  String? code,
  List<String> references = const [],
}) => {
  'challenge': challenge,
  'code': code ?? DevAccountDeletionApi.code,
  'operationId': _operation,
  'references': references,
};

void main() {
  setUp(() {
    DevOtpApi.debugReset();
    DevMissionsApi.debugReset();
  });

  test('real loopback HTTP carries authenticated deletion protocol and server rejection', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final base = Uri.parse('http://127.0.0.1:${server.port}/');
    var authenticatedRequests = 0;
    final token = _login();
    server.listen((request) async {
      final body = await utf8.decoder.bind(request).join();
      final supplied = request.cookies
          .where((cookie) => cookie.name == 'AuthToken')
          .firstOrNull
          ?.value;
      if (supplied == token) authenticatedRequests++;
      final result = DevOtpApi.handle(
        OtpApiRequest(
          method: request.method,
          path: request.uri.path,
          body: body,
          authToken: supplied,
        ),
      );
      request.response.statusCode = result.status;
      request.response.headers.contentType = ContentType.json;
      request.response.write(result.body);
      await request.response.close();
    });
    final cookies = MemorySessionCookieStore();
    await cookies.writeAll({
      base.host: {'AuthToken': token},
    });
    final transport = IoJsonTransport(
      cookies: cookies,
      clientFactory: () =>
          HttpOverrides.runWithHttpOverrides(HttpClient.new, _LiveHttp()),
    );
    addTearDown(() async {
      transport.close();
      await server.close(force: true);
    });
    final gateway = HttpAccountDeletionGateway(transport, base);
    final options = await gateway.options(AccountDeletionRequest());
    expect(options.reasons, contains(AccountDeletionReason.privacy));
    final challenge = await gateway.requestCode(
      AccountDeletionReason.privacy,
      AccountDeletionChannel.phone,
      'request_socket_0123456789',
      AccountDeletionRequest(),
    );
    await expectLater(
      gateway.confirm(
        challenge.id,
        'P00000',
        'operation_socket_wrong_0123456789',
        AccountDeletionRequest(),
      ),
      throwsA(
        isA<AccountDeletionFailure>().having(
          (v) => v.code,
          'code',
          'wrong_code',
        ),
      ),
    );
    expect(DevOtpApi.identityForSession(token), isNotNull);
    final receipt = await gateway.confirm(
      challenge.id,
      DevAccountDeletionApi.code,
      'operation_socket_right_0123456789',
      AccountDeletionRequest(),
    );
    expect(receipt.userId, isNotEmpty);
    expect(authenticatedRequests, 4);
    expect(DevOtpApi.identityForSession(token), isNull);
  });

  test('shared authenticated transport confirms once, revokes all owner sessions and preserves other users', () async {
    final first = _login(), sibling = _login(), other = _login('+989130001111');
    final oldUid = DevOtpApi.identityForSession(first)!['id'];
    final cookies = MemorySessionCookieStore();
    await cookies.writeAll({
      _base.host: {'AuthToken': first},
    });
    final backend = DevSessionHttpBackend();
    final transport = IoJsonTransport(
      cookies: cookies,
      clientFactory: () => DevSessionHttpClient(backend),
    );
    addTearDown(transport.close);
    final menu = HttpAccountMenuGateway(transport, _base);
    final before = await menu.load();
    await expectLater(
      menu.submit(AccountOperation.deleteAccount, {}),
      throwsStateError,
    );
    expect(DevOtpApi.isValidSessionToken(first), isTrue);
    expect((await menu.load())['points'], before['points']);
    final gateway = HttpAccountDeletionGateway(transport, _base);
    final options = await gateway.options(AccountDeletionRequest());
    expect(options.reasons.length, 6);
    expect(
      options.contacts.map((c) => c.channel),
      AccountDeletionChannel.values,
    );
    final code = await gateway.requestCode(
      AccountDeletionReason.privacy,
      AccountDeletionChannel.phone,
      _first,
      AccountDeletionRequest(),
    );
    expect(code.completeCode(DevAccountDeletionApi.code), isTrue);
    await expectLater(
      gateway.confirm(code.id, 'P00000', _operation, AccountDeletionRequest()),
      throwsA(
        isA<AccountDeletionFailure>().having(
          (e) => e.code,
          'code',
          'wrong_code',
        ),
      ),
    );
    expect(DevOtpApi.isValidSessionToken(first), isTrue);
    final receipt = await gateway.confirm(
      code.id,
      DevAccountDeletionApi.code,
      _operation,
      AccountDeletionRequest(),
    );
    expect(receipt.userId, oldUid);
    expect(DevOtpApi.isValidSessionToken(first), isFalse);
    expect(DevOtpApi.isValidSessionToken(sibling), isFalse);
    expect(DevOtpApi.isValidSessionToken(other), isTrue);
    final repeated = await gateway.confirm(
      code.id,
      DevAccountDeletionApi.code,
      _operation,
      AccountDeletionRequest(),
    );
    expect(repeated.operationId, receipt.operationId);
    await expectLater(menu.load(), throwsStateError);
    // Re-creation is an explicit server action, never old-password sign-in.
    final oldPassword = DevOtpApi.handle(
      OtpApiRequest(
        method: 'POST',
        path: '/auth/phone/password',
        body: jsonEncode({
          'phone': '+989120001111',
          'password': DevOtpApi.phonePassword,
        }),
      ),
    );
    expect(oldPassword.status, isNot(200));
    final recreated = DevOtpApi.handle(
      OtpApiRequest(
        method: 'POST',
        path: '/auth/phone/password/create',
        body: jsonEncode({
          'phone': '+989120001111',
          'password': 'NewAccount9!',
        }),
      ),
    );
    expect(recreated.status, 200);
    final newToken = Cookie.fromSetCookieValue(recreated.headers['set-cookie']!)
        .value;
    expect(DevOtpApi.identityForSession(newToken)!['id'], isNot(oldUid));
  });

  test('request replay, per-channel cooldown, session binding and retirement reject stale codes', () {
    final token = _login(), sibling = _login();
    final first = _challenge(token);
    expect(_challenge(token), first);
    final conflict = _post(token, 'request', {
      'reason': 'rewards',
      'channel': 'phone',
      'requestId': _first,
    });
    expect(conflict.status, 409);
    final waiting = _post(token, 'request', {
      'reason': 'privacy',
      'channel': 'phone',
      'requestId': _second,
    });
    expect(waiting.status, 429);
    expect(_post(sibling, 'confirm', _confirmation(first)).status, 404);
    final email = _challenge(token, request: _second, channel: 'email');
    expect(_post(token, 'confirm', _confirmation(first)).status, 409);
    expect(
      _post(token, 'confirm', _confirmation(email, code: 'P00000')).status,
      422,
    );
    expect(DevOtpApi.isValidSessionToken(token), isTrue);
  });

  test('expired and locked challenges never revoke authentication', () {
    final token = _login();
    final challenge = _challenge(token);
    expect(
      _post(
        token,
        'confirm',
        _confirmation(challenge),
        now: _now.add(const Duration(minutes: 6)),
      ).status,
      410,
    );
    for (var i = 0; i < 5; i++) {
      final wrong = _post(
        token,
        'confirm',
        _confirmation(challenge, code: 'P00000'),
      );
      expect(wrong.status, i == 4 ? 429 : 422);
    }
    expect(_post(token, 'confirm', _confirmation(challenge)).status, 429);
    expect(DevOtpApi.isValidSessionToken(token), isTrue);
  });

  test('pending and unknown financial references block deletion; explicit terminal references survive in ACK', () {
    final token = _login();
    final challenge = _challenge(token);
    final body = _confirmation(challenge, references: ['pending-ref']);
    expect(_post(token, 'confirm', body).status, 409);
    DevOtpApi.debugPendingReferences['+989120001111'] = {'pending-ref': true};
    expect(_post(token, 'confirm', body).status, 409);
    expect(DevOtpApi.isValidSessionToken(token), isTrue);
    DevOtpApi.debugPendingReferences['+989120001111'] = {'pending-ref': false};
    final result = _post(token, 'confirm', body);
    expect(result.status, 200);
    expect(_data(result)['resolved'], ['pending-ref']);
    expect(_data(result)['pending'], isEmpty);
  });

  test('lost response retries exact operation using revoked credential without repeating deletion', () async {
    final token = _login();
    final cookies = MemorySessionCookieStore();
    await cookies.writeAll({
      _base.host: {'AuthToken': token},
    });
    var applications = 0;
    final backend = DevSessionHttpBackend()
      ..afterResponse = (uri, response) async {
        if (response.deletedAccountId != null) {
          applications++;
          throw const SocketException('Controlled lost ACK');
        }
      };
    final transport = IoJsonTransport(
      cookies: cookies,
      clientFactory: () => DevSessionHttpClient(backend),
    );
    addTearDown(transport.close);
    final gateway = HttpAccountDeletionGateway(transport, _base);
    final challenge = await gateway.requestCode(
      AccountDeletionReason.privacy,
      AccountDeletionChannel.phone,
      _first,
      AccountDeletionRequest(),
    );
    await expectLater(
      gateway.confirm(
        challenge.id,
        DevAccountDeletionApi.code,
        _operation,
        AccountDeletionRequest(),
      ),
      throwsA(anything),
    );
    expect(DevOtpApi.isValidSessionToken(token), isFalse);
    final replay = await gateway.confirm(
      challenge.id,
      DevAccountDeletionApi.code,
      _operation,
      AccountDeletionRequest(),
    );
    expect(replay.userId, isNotEmpty);
    expect(applications, 1);
    await expectLater(
      gateway.confirm(
        challenge.id,
        'P00000',
        _operation,
        AccountDeletionRequest(),
      ),
      throwsA(
        isA<AccountDeletionFailure>().having(
          (e) => e.code,
          'code',
          'operation_conflict',
        ),
      ),
    );
    expect(applications, 1);
  });

  test('malformed/unconfirmed receipts and duplicate options cannot become successful UI state', () {
    expect(
      () => AccountDeletionReceipt.fromJson({'deleted': false}),
      throwsFormatException,
    );
    expect(
      () => AccountDeletionReceipt.fromJson({
        'deleted': true,
        'operationId': _operation,
        'challenge': 'id',
        'userId': 'account',
        'pushUnbound': true,
        'pending': ['same'],
        'resolved': ['same'],
      }),
      throwsFormatException,
    );
    expect(
      () => AccountDeletionOptions.fromJson({
        'reasons': ['privacy', 'privacy'],
        'channels': [
          {'channel': 'phone', 'label': 'masked'},
        ],
      }),
      throwsFormatException,
    );
    expect(
      () => AccountDeletionChallenge.fromJson({
        'challenge': 'id',
        'channel': 'phone',
        'reason': 'privacy',
        'destination': 'masked',
        'codePrefix': '.*',
        'expiresAt': '2026-12-04T12:10:00Z',
        'resendAt': '2026-12-04T12:02:00Z',
      }),
      throwsFormatException,
    );
  });
}
