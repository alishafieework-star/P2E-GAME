import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

/// Common-handler transport for contract coverage, not an HTTP/socket claim.
class _ServerTransport implements JsonHttpTransport {
  _ServerTransport(this.token);
  String? token;
  Object? nextFailure;
  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) async {
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw failure;
    final result = DevOtpApi.handle(
      OtpApiRequest(
        method: method == JsonMethod.get ? 'GET' : 'POST',
        path: uri.path,
        body: body == null ? '' : jsonEncode(body),
        authToken: token,
      ),
    );
    final cookie = result.headers['set-cookie'];
    if (cookie != null) {
      final value = Cookie.fromSetCookieValue(cookie).value;
      token = value.isEmpty ? null : value;
    }
    return JsonHttpResponse(status: result.status, body: result.body);
  }
}

String _signIn(String phone) {
  final result = DevOtpApi.handle(
    OtpApiRequest(
      method: 'POST',
      path: '/auth/phone/password',
      body: jsonEncode({'phone': phone, 'password': DevOtpApi.phonePassword}),
    ),
  );
  expect(result.status, 200);
  return Cookie.fromSetCookieValue(result.headers['set-cookie']!).value;
}

HttpDevSessionClient _client(_ServerTransport transport) =>
    HttpDevSessionClient(transport, Uri.parse('https://development.example/'));

void main() {
  setUp(DevOtpApi.debugReset);
  test('session identity requires a server-recognized token and never echoes credentials', () async {
    for (final token in <String?>[null, 'unknown']) {
      await expectLater(
        _client(_ServerTransport(token)).current(),
        throwsA(isA<UnauthorizedFailure>()),
      );
    }
    final token = _signIn('+989110001111');
    final current = await _client(_ServerTransport(token)).current();
    expect(current.id, startsWith('dev-account-'));
    expect(current.id, isNot(token));
    expect(current.contact, '+989110001111');
    expect(current.username, isNotEmpty);
    final raw = DevOtpApi.handle(
      OtpApiRequest(
        method: 'GET',
        path: '/auth/session',
        body: '',
        authToken: token,
      ),
    );
    expect(raw.body.contains(token), isFalse);
    expect(raw.body.contains(DevOtpApi.phonePassword), isFalse);
  });
  test('two accounts are distinct and the same account retains identity across new sessions', () async {
    final a = await _client(_ServerTransport(_signIn('+989110001111')))
        .current();
    final b = await _client(_ServerTransport(_signIn('+989110002111')))
        .current();
    final again = await _client(_ServerTransport(_signIn('+989110001111')))
        .current();
    expect(a.id, isNot(b.id));
    expect(again.id, a.id);
    expect(again.username, a.username);
  });
  test(
    'the mock account ID survives a host restart without preserving tokens',
    () async {
      const phone = '+989110001111';
      final previousToken = _signIn(phone);
      final previous = await _client(_ServerTransport(previousToken)).current();
      DevOtpApi.debugReset();
      expect(DevOtpApi.isValidSessionToken(previousToken), isFalse);
      final current = await _client(_ServerTransport(_signIn(phone))).current();
      expect(current.id, previous.id);
    },
  );
  test('concurrent issued OTP challenges resolve their own account, not the latest candidate', () async {
    String challenge(String phone) {
      final result = DevOtpApi.handle(
        OtpApiRequest(
          method: 'POST',
          path: '/auth/otp/request',
          body: jsonEncode({'destination': phone}),
        ),
      );
      return (jsonDecode(result.body) as Map)['challengeId'] as String;
    }

    String verify(String challenge) {
      final result = DevOtpApi.handle(
        OtpApiRequest(
          method: 'POST',
          path: '/auth/otp/verify',
          body: jsonEncode({
            'challengeId': challenge,
            'code': DevOtpApi.acceptedCode,
          }),
        ),
      );
      expect(result.status, 200);
      return Cookie.fromSetCookieValue(result.headers['set-cookie']!).value;
    }

    final a = challenge('+989110001234');
    final b = challenge('+989110005678');
    expect(a, isNot(b));
    final first = await _client(_ServerTransport(verify(a))).current();
    final second = await _client(_ServerTransport(verify(b))).current();
    expect(first.contact, '+989110001234');
    expect(second.contact, '+989110005678');
    final reauthenticated = await _client(
      _ServerTransport(verify(challenge(first.contact))),
    ).current();
    expect(reauthenticated.id, first.id);
  });
  test('failed logout preserves validity; confirmed logout revokes only that session', () async {
    final firstToken = _signIn('+989110001111');
    final transport = _ServerTransport(firstToken);
    final client = _client(transport);
    final otherToken = _signIn('+989110002111');
    final identity = await client.current();
    transport.nextFailure = const OfflineFailure();
    await expectLater(client.logout(), throwsA(isA<OfflineFailure>()));
    expect((await client.current()).id, identity.id);
    expect(transport.token, firstToken);
    await client.logout();
    expect(DevOtpApi.isValidSessionToken(firstToken), isFalse);
    expect(DevOtpApi.isValidSessionToken(otherToken), isTrue);
    expect(transport.token, isNull);
    await expectLater(client.current(), throwsA(isA<UnauthorizedFailure>()));
    expect(
      (await _client(_ServerTransport(otherToken)).current()).id,
      isNot(identity.id),
    );
  });
  test('session endpoints reject wrong methods and JSON cannot impersonate another token', () {
    final token = _signIn('+989110001111');
    for (final (method, path) in [
      ('POST', '/auth/session'),
      ('GET', '/auth/session/logout'),
    ]) {
      final wrong = DevOtpApi.handle(
        OtpApiRequest(method: method, path: path, body: '', authToken: token),
      );
      expect(wrong.status, 405);
    }
    final spoofed = DevOtpApi.handle(
      OtpApiRequest(
        method: 'POST',
        path: '/auth/session/logout',
        body: jsonEncode({'authToken': token}),
      ),
    );
    expect(spoofed.status, 401);
    expect(DevOtpApi.isValidSessionToken(token), isTrue);
  });
}
