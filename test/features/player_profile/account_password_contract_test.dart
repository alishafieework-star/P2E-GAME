import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/account_password.dart';
import 'package:mygame_p2e/shared/session/session.dart';

import '../../support/dev_session_http_client.dart';

final _base = Uri.parse('https://password.test/');
String _login(String phone, [String? password]) {
  final result = DevOtpApi.handle(
    OtpApiRequest(
      method: 'POST',
      path: '/auth/phone/password',
      body: jsonEncode({
        'phone': phone,
        'password': password ?? DevOtpApi.phonePassword,
      }),
    ),
  );
  expect(result.status, 200);
  return Cookie.fromSetCookieValue(result.headers['set-cookie']!).value;
}

OtpApiResponse _post(
  String token,
  String action,
  Map<String, Object?> body,
  DateTime now,
) => DevOtpApi.handle(
  OtpApiRequest(
    method: 'POST',
    path: '/auth/account/password/$action',
    body: jsonEncode(body),
    authToken: token,
  ),
  clock: () => now,
);
Map<String, dynamic> _data(OtpApiResponse response) =>
    jsonDecode(response.body) as Map<String, dynamic>;

void main() {
  setUp(DevOtpApi.debugReset);
  test('real authenticated cookie transport changes the sign-in password and preserves its session', () async {
    final token = _login('+989120001111');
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
    final gateway = HttpAccountPasswordGateway(transport, _base);
    final options = await gateway.options(AccountPasswordRequest());
    expect(
      options.contacts.map((c) => c.channel),
      AccountPasswordChannel.values,
    );
    expect(options.minLength, 8);
    await expectLater(
      gateway.verifyCurrent('wrong', AccountPasswordRequest()),
      throwsA(
        isA<AccountPasswordFailure>().having(
          (e) => e.code,
          'code',
          'wrong_password',
        ),
      ),
    );
    final ticket = await gateway.verifyCurrent(
      DevOtpApi.phonePassword,
      AccountPasswordRequest(),
    );
    await gateway.commit(ticket, 'NewPassword9!', AccountPasswordRequest());
    await gateway.commit(ticket, 'NewPassword9!', AccountPasswordRequest());
    expect(DevOtpApi.isValidSessionToken(token), isTrue);
    expect(DevOtpApi.passwordChangedAtForSession(token), isNotNull);
    final old = DevOtpApi.handle(
      OtpApiRequest(
        method: 'POST',
        path: '/auth/phone/password',
        body: jsonEncode({
          'phone': '+989120001111',
          'password': DevOtpApi.phonePassword,
        }),
      ),
    );
    expect(old.status, 422);
    _login('+989120001111', 'NewPassword9!');
  });
  test(
    'tickets are session-bound, expire and reject another payload after commit',
    () {
      final now = DateTime.utc(2026, 12, 1);
      final first = _login('+989120001111'), other = _login('+989120002111');
      final sameAccount = _login('+989120001111');
      final ticket = _data(
        _post(first, 'current', {'current': DevOtpApi.phonePassword}, now),
      )['ticket'];
      for (final token in [other, sameAccount]) {
        expect(
          _post(token, 'commit', {
            'ticket': ticket,
            'password': 'NewPassword9!',
          }, now).status,
          410,
        );
      }
      expect(
        _post(first, 'commit', {
          'ticket': ticket,
          'password': 'NewPassword9!',
        }, now.add(const Duration(minutes: 11))).status,
        410,
      );
      expect(
        _post(first, 'commit', {
          'ticket': ticket,
          'password': 'NewPassword9!',
        }, now).status,
        200,
      );
      expect(
        _post(first, 'commit', {
          'ticket': ticket,
          'password': 'OtherPassword8!',
        }, now).status,
        409,
      );
    },
  );
  test('recovery retries retain one challenge, resend is throttled and old codes are superseded', () {
    final token = _login('+989120001111');
    final now = DateTime.utc(2026, 12, 1);
    final request = {'channel': 'email', 'requestId': 'first-attempt'};
    final first = _data(_post(token, 'request', request, now));
    expect(
      _data(_post(token, 'request', request, now))['challenge'],
      first['challenge'],
    );
    expect(
      _post(token, 'request', {
        'channel': 'email',
        'requestId': 'second-attempt',
      }, now).status,
      429,
    );
    final replacement = _data(
      _post(token, 'request', {
        'channel': 'email',
        'requestId': 'second-attempt',
      }, now.add(const Duration(seconds: 61))),
    );
    expect(replacement['challenge'], isNot(first['challenge']));
    expect(
      _post(token, 'verify', {
        'challenge': first['challenge'],
        'code': DevAccountPasswordApi.code,
      }, now).status,
      410,
    );
    final verified = _post(token, 'verify', {
      'challenge': replacement['challenge'],
      'code': DevAccountPasswordApi.code,
    }, now.add(const Duration(seconds: 62)));
    expect(verified.status, 200);
    expect(
      _data(
            _post(token, 'verify', {
              'challenge': replacement['challenge'],
              'code': DevAccountPasswordApi.code,
            }, now.add(const Duration(seconds: 62))),
          )['ticket'] ==
          _data(verified)['ticket'],
      isTrue,
    );
    expect(verified.headers['set-cookie'], isNull);
    expect(
      _post(token, 'commit', {
        'ticket': _data(verified)['ticket'],
        'password': 'Recovered9!',
      }, now.add(const Duration(seconds: 63))).status,
      200,
    );
    _login('+989120001111', 'Recovered9!');
  });
  test('wrong code attempts, expiry, wrong account and revoked session cannot authorize a change', () {
    final token = _login('+989120001111'), other = _login('+989120002111');
    final now = DateTime.utc(2026, 12, 1);
    final id = _data(
      _post(token, 'request', {
        'channel': 'phone',
        'requestId': 'attempt',
      }, now),
    )['challenge'];
    expect(
      _post(other, 'verify', {
        'challenge': id,
        'code': DevAccountPasswordApi.code,
      }, now).status,
      410,
    );
    for (var i = 0; i < 5; i++) {
      expect(
        _post(token, 'verify', {'challenge': id, 'code': 'P00000'}, now).status,
        422,
      );
    }
    expect(
      _post(token, 'verify', {
        'challenge': id,
        'code': DevAccountPasswordApi.code,
      }, now).status,
      410,
    );
    final second = _data(
      _post(token, 'request', {
        'channel': 'email',
        'requestId': 'email-attempt',
      }, now),
    )['challenge'];
    expect(
      _post(token, 'verify', {
        'challenge': second,
        'code': DevAccountPasswordApi.code,
      }, now.add(const Duration(minutes: 6))).status,
      410,
    );
    DevOtpApi.revokeSession(token);
    expect(
      _post(token, 'current', {'current': DevOtpApi.phonePassword}, now).status,
      401,
    );
  });
  test(
    'controller drops a pending response when the active account changes',
    () async {
      final token = _login('+989120001111');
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
      final container = ProviderContainer.test(
        overrides: [
          accountPasswordGatewayProvider.overrideWithValue(
            HttpAccountPasswordGateway(transport, _base),
          ),
        ],
      );
      container.read(sessionScopeProvider.notifier).advance('first');
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      final controller = container.read(
        accountPasswordControllerProvider.notifier,
      );
      await controller.start();
      final entered = Completer<void>(), release = Completer<void>();
      backend.beforeResponse = (_, uri) async {
        if (uri.path.endsWith('/current')) {
          entered.complete();
          await release.future;
        }
      };
      final pending = controller.verifyCurrent(DevOtpApi.phonePassword);
      await entered.future;
      container.read(sessionScopeProvider.notifier).advance('second');
      expect(container.read(accountPasswordControllerProvider).ticket, isNull);
      release.complete();
      expect(await pending, isFalse);
      expect(container.read(accountPasswordControllerProvider).ticket, isNull);
      expect(container.read(accountPasswordControllerProvider).busy, isFalse);
    },
  );
  test('password requests cannot mint sessions or accept a ticket without authentication', () {
    final result = DevOtpApi.handle(
      const OtpApiRequest(
        method: 'POST',
        path: '/auth/account/password/current',
        body: '{}',
      ),
    );
    expect(result.status, 401);
    expect(result.headers, isEmpty);
  });
}
