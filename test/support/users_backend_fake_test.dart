import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

import 'users_backend_fake.dart';

const _origin = 'https://player.test';
const _strong = 'Abcdefg1!x';
const _req1 = '11111111-1111-4111-8111-111111111111';
const _req2 = '22222222-2222-4222-8222-222222222222';
const _req3 = '33333333-3333-4333-8333-333333333333';

final class _R {
  _R(this.status, this.json, this.headers);
  final int status;
  final Map<String, Object?> json;
  final Map<String, String> headers;
  Object? get data => json['data'];
  String? get code => json['errorCode'] as String?;
  Map<String, Object?> get map => Map<String, Object?>.from(data! as Map);
}

Future<_R> _call(
  UsersBackendFake fake,
  String action, [
  Map<String, Object?>? body,
  JsonMethod method = JsonMethod.post,
  Map<String, String>? headers,
]) async {
  final response = await fake.send(
    uri: Uri.parse('https://player.test/api/persons/$action'),
    method: method,
    headers: headers ?? {'x-player-auth': '1', 'origin': _origin},
    body: body,
  );
  return _R(
    response.status,
    Map<String, Object?>.from(jsonDecode(response.body) as Map),
    response.headers,
  );
}

UsersBackendFake _fake({bool requireOrigin = true, int? ipBudget}) =>
    UsersBackendFake(requireOrigin: requireOrigin, ipBudget: ipBudget)
      ..addAccount(
        userName: 'ali',
        mobile: '9121234567',
        email: 'ali@example.com',
        password: _strong,
      );

Future<String> _sendLogin(UsersBackendFake fake, String id, String req) async {
  final sent = await _call(fake, 'general/auth/SendPlayerLoginCode', {
    'identifier': id,
    'requestId': req,
  });
  expect(sent.status, 200, reason: '${sent.json}');
  return sent.map['challengeId']! as String;
}

void main() {
  group('guard and envelope', () {
    test('Origin, X-Player-Auth and web mode', () async {
      final fake = _fake();
      final body = {'identifier': '09121234567'};
      final noOrigin = await _call(
        fake,
        'general/auth/ResolvePlayerIdentifier',
        body,
        JsonMethod.post,
        {'x-player-auth': '1'},
      );
      expect(
        (noOrigin.status, noOrigin.code),
        (403, 'ORIGIN_OR_CSRF_REJECTED'),
      );
      final wrongOrigin = await _call(
        fake,
        'general/auth/ResolvePlayerIdentifier',
        body,
        JsonMethod.post,
        {'x-player-auth': '1', 'origin': 'https://evil.test'},
      );
      expect(wrongOrigin.code, 'ORIGIN_OR_CSRF_REJECTED');
      final noMarker = await _call(
        fake,
        'general/auth/ResolvePlayerIdentifier',
        body,
        JsonMethod.post,
        {'origin': _origin},
      );
      expect(noMarker.code, 'ORIGIN_OR_CSRF_REJECTED');
      final ok = await _call(
        fake,
        'general/auth/ResolvePlayerIdentifier',
        body,
      );
      expect(ok.status, 200);
      expect(ok.json['status'], 200);
      // A browser sets Origin itself; the request carries none in this model.
      final web = _fake(requireOrigin: false);
      final browser = await _call(
        web,
        'general/auth/ResolvePlayerIdentifier',
        body,
        JsonMethod.post,
        {'x-player-auth': '1'},
      );
      expect(browser.status, 200);
    });

    test('malformed Guid is a 400 without errorCode', () async {
      final fake = _fake();
      final r = await _call(fake, 'general/auth/PlayerLogin', {
        'method': 2,
        'challengeId': 'not-a-guid',
        'code': 'P-12345',
      });
      expect((r.status, r.code), (400, null));
    });

    test('IP budget answers 429 with Retry-After', () async {
      final fake = _fake(ipBudget: 2);
      for (var i = 0; i < 2; i++) {
        await _call(fake, 'general/auth/ResolvePlayerIdentifier', {
          'identifier': 'ali',
        });
      }
      final third = await _call(fake, 'general/auth/ResolvePlayerIdentifier', {
        'identifier': 'ali',
      });
      expect((third.status, third.code), (429, 'PLAYER_RATE_LIMIT'));
      expect(int.parse(third.headers['retry-after']!), greaterThan(0));
    });
  });

  group('resolve', () {
    test('mobile normalization variants all find the account', () async {
      final fake = _fake();
      for (final input in [
        '09121234567',
        '+989121234567',
        '00989121234567',
        '989121234567',
        '۰۹۱۲۱۲۳۴۵۶۷',
        '0912 123-4567',
      ]) {
        final r = await _call(fake, 'general/auth/ResolvePlayerIdentifier', {
          'identifier': input,
        });
        expect(r.map['exists'], isTrue, reason: input);
        expect(r.map['identifierKind'], 1);
      }
    });

    test('kinds, otp eligibility and masking', () async {
      final fake = _fake();
      final mobile = await _call(fake, 'general/auth/ResolvePlayerIdentifier', {
        'identifier': '9121234567',
      });
      expect(mobile.map['canUseOtp'], isTrue);
      expect(mobile.map['otpChannel'], 'sms');
      expect(mobile.map['otpDestination'], '***4567');
      final email = await _call(fake, 'general/auth/ResolvePlayerIdentifier', {
        'identifier': 'Ali@Example.com',
      });
      expect(email.map['identifierKind'], 2);
      expect(email.map['otpChannel'], 'email');
      expect(email.map['otpDestination'], 'a***@example.com');
      final name = await _call(fake, 'general/auth/ResolvePlayerIdentifier', {
        'identifier': 'ali',
      });
      expect(name.map['identifierKind'], 3);
      expect(name.map['exists'], isTrue);
      final unknown = await _call(
        fake,
        'general/auth/ResolvePlayerIdentifier',
        {'identifier': '09350000000'},
      );
      expect(unknown.map['exists'], isFalse);
      final invalid = await _call(
        fake,
        'general/auth/ResolvePlayerIdentifier',
        {'identifier': 'a b'},
      );
      expect(
        (invalid.status, invalid.code),
        (400, 'INVALID_PLAYER_IDENTIFIER'),
      );
    });

    test('inactive email is unknown, inactive mobile has no otp', () async {
      final fake = UsersBackendFake()
        ..addAccount(
          userName: 'off',
          mobile: '9120000001',
          email: 'off@example.com',
          password: _strong,
          isActive: false,
        );
      final email = await _call(
        fake,
        'general/auth/ResolvePlayerIdentifier',
        {'identifier': 'off@example.com'},
        JsonMethod.post,
        {'x-player-auth': '1', 'origin': _origin},
      );
      expect(email.map['exists'], isFalse);
      final mobile = await _call(fake, 'general/auth/ResolvePlayerIdentifier', {
        'identifier': '9120000001',
      });
      expect(mobile.map['exists'], isTrue);
      expect(mobile.map['canUseOtp'], isFalse);
    });

    test('two verified accounts on one email are ambiguous', () async {
      final fake = _fake()
        ..addAccount(
          userName: 'ali2',
          email: 'ali@example.com',
          password: _strong,
        );
      final r = await _call(fake, 'general/auth/ResolvePlayerIdentifier', {
        'identifier': 'ali@example.com',
      });
      expect((r.status, r.code), (409, 'PLAYER_IDENTIFIER_AMBIGUOUS'));
    });
  });

  group('password login and session', () {
    test('success opens the session, Me works, Logout clears it', () async {
      final fake = _fake();
      final login = await _call(fake, 'general/auth/PlayerLogin', {
        'method': 1,
        'identifier': '09121234567',
        'password': _strong,
        'remember': true,
      });
      expect(login.map['mustChangePassword'], isFalse);
      expect(fake.signedIn, isTrue);
      expect(fake.rememberCookie, isTrue);
      expect(fake.cookieEvents, contains('set:AuthToken'));
      final me = await _call(
        fake,
        'general/auth/Me',
        null,
        JsonMethod.get,
        const {},
      );
      expect(me.map['userType'], 4);
      expect(me.map['fullName'], 'ali');
      await _call(fake, 'general/auth/Logout');
      expect(fake.signedIn, isFalse);
      final gone = await _call(
        fake,
        'general/auth/Me',
        null,
        JsonMethod.get,
        const {},
      );
      expect((gone.status, gone.code), (401, 'SESSION_INVALID'));
    });

    test(
      'wrong password is uniform and the fifth failure locks 30 s',
      () async {
        final fake = _fake();
        Future<_R> attempt() => _call(fake, 'general/auth/PlayerLogin', {
          'method': 1,
          'identifier': 'ali',
          'password': 'wrong',
          'remember': false,
        });
        for (var i = 0; i < 4; i++) {
          expect((await attempt()).code, 'INVALID_CREDENTIALS');
        }
        final locked = await attempt();
        expect((locked.status, locked.code), (429, 'PLAYER_RATE_LIMIT'));
        expect(locked.headers['retry-after'], '30');
        fake.advance(const Duration(seconds: 31));
        final ok = await _call(fake, 'general/auth/PlayerLogin', {
          'method': 1,
          'identifier': 'ali',
          'password': _strong,
          'remember': false,
        });
        expect(ok.status, 200);
      },
    );

    test('request shape errors are INVALID_LOGIN_REQUEST', () async {
      final fake = _fake();
      for (final body in <Map<String, Object?>>[
        {'method': 1, 'identifier': 'ali'},
        {'method': 1, 'identifier': 'ali', 'userName': 'ali', 'password': 'x'},
        {'method': 1, 'identifier': 'ali', 'password': 'x', 'code': 'P-1'},
      ]) {
        final r = await _call(fake, 'general/auth/PlayerLogin', body);
        expect(r.code, 'INVALID_LOGIN_REQUEST', reason: '$body');
      }
      final method = await _call(fake, 'general/auth/PlayerLogin', {
        'method': 9,
      });
      expect(method.code, 'INVALID_LOGIN_METHOD');
    });

    test('forced change: ticket, policy, unchanged, then a session', () async {
      final fake = UsersBackendFake()
        ..addAccount(
          userName: 'neo',
          mobile: '9120000002',
          password: _strong,
          mustChangePassword: true,
        );
      final login = await _call(fake, 'general/auth/PlayerLogin', {
        'method': 1,
        'identifier': 'neo',
        'password': _strong,
        'remember': false,
      });
      expect(login.map['mustChangePassword'], isTrue);
      final ticket = login.map['changeTicket']! as String;
      expect(ticket, startsWith('player.'));
      expect(fake.signedIn, isFalse);
      final weak = await _call(fake, 'general/auth/ChangeInitialPassword', {
        'changeTicket': ticket,
        'newPassword': 'short',
        'remember': false,
      });
      expect((weak.status, weak.code), (400, 'PASSWORD_RULE'));
      final same = await _call(fake, 'general/auth/ChangeInitialPassword', {
        'changeTicket': ticket,
        'newPassword': _strong,
        'remember': false,
      });
      expect(same.code, 'PASSWORD_UNCHANGED');
      final done = await _call(fake, 'general/auth/ChangeInitialPassword', {
        'changeTicket': ticket,
        'newPassword': 'Newpass1!x',
        'remember': false,
      });
      expect(done.status, 200);
      expect(fake.signedIn, isTrue);
      final reuse = await _call(fake, 'general/auth/ChangeInitialPassword', {
        'changeTicket': ticket,
        'newPassword': 'Another1!x',
        'remember': false,
      });
      expect(reuse.code, 'INVALID_PASSWORD_GRANT');
    });

    test('password policy follows the backend rule', () async {
      final fake = _fake();
      Future<Map<String, Object?>> check(String password) async => (await _call(
        fake,
        'general/auth/CheckPlayerPassword',
        {'password': password},
      )).map;
      expect((await check('Abcdef1!'))['accepted'], isTrue); // 8 is enough
      expect((await check('Abcde1!'))['characters'], isFalse);
      // A Persian letter is a letter, not a symbol.
      final persian = await check('Abcdefg1ب');
      expect(persian['symbol'], isFalse);
      expect(persian['accepted'], isFalse);
      // A Persian digit counts as a digit.
      expect((await check('Abcdefg۱!'))['number'], isTrue);
      expect((await check('abcdefg1!'))['mixedCase'], isFalse);
      expect((await check('Password1!'))['accepted'], isFalse); // common
    });
  });

  group('otp sign-in', () {
    test('send, verify the full code, session opens', () async {
      final fake = _fake();
      final challenge = await _sendLogin(fake, '09121234567', _req1);
      expect(fake.lastCode, 'P-10000');
      final login = await _call(fake, 'general/auth/PlayerLogin', {
        'method': 2,
        'challengeId': challenge,
        'code': fake.lastCode,
        'remember': false,
      });
      expect(login.status, 200, reason: '${login.json}');
      expect(fake.signedIn, isTrue);
      final replay = await _call(fake, 'general/auth/PlayerLogin', {
        'method': 2,
        'challengeId': challenge,
        'code': fake.lastCode,
        'remember': false,
      });
      expect(replay.code, 'INVALID_OR_EXPIRED_CODE');
    });

    test('response carries prefix, digits, expiry and cooldown', () async {
      final fake = _fake();
      final sent = await _call(fake, 'general/auth/SendPlayerLoginCode', {
        'identifier': 'ali',
        'requestId': _req1,
      });
      expect(sent.map['codePrefix'], 'P-');
      expect(sent.map['codeDigits'], 5);
      expect(sent.map['resendAfterSeconds'], 60);
      expect(DateTime.parse(sent.map['expiresAtUtc']! as String).isUtc, isTrue);
    });

    test(
      'prefix is case sensitive, digits are normalized, malformed burns',
      () async {
        final fake = _fake();
        final challenge = await _sendLogin(fake, 'ali', _req1);
        Future<_R> verify(String code) =>
            _call(fake, 'general/auth/PlayerLogin', {
              'method': 2,
              'challengeId': challenge,
              'code': code,
              'remember': false,
            });
        expect((await verify('p-10000')).code, 'INVALID_OR_EXPIRED_CODE');
        expect((await verify('10000')).code, 'INVALID_OR_EXPIRED_CODE');
        expect((await verify('P-1 0000')).code, 'INVALID_OR_EXPIRED_CODE');
        expect((await verify('P-100000')).code, 'INVALID_OR_EXPIRED_CODE');
        // Four failures so far: Persian digits with outer spaces still verify.
        final ok = await verify(' P-۱۰۰۰۰ ');
        expect(ok.status, 200, reason: '${ok.json}');
      },
    );

    test('the fifth wrong code kills the challenge for good', () async {
      final fake = _fake();
      final challenge = await _sendLogin(fake, 'ali', _req1);
      Future<_R> wrong(String code) => _call(fake, 'general/auth/PlayerLogin', {
        'method': 2,
        'challengeId': challenge,
        'code': code,
        'remember': false,
      });
      for (var i = 0; i < 4; i++) {
        expect((await wrong('P-00000')).code, 'INVALID_OR_EXPIRED_CODE');
      }
      final fifth = await wrong('P-00000');
      expect((fifth.status, fifth.code), (429, 'PLAYER_RATE_LIMIT'));
      expect(fifth.headers['retry-after'], '900');
      fake.advance(const Duration(seconds: 120));
      final right = await wrong(fake.lastCode!);
      expect(right.status, 429);
      expect(fake.signedIn, isFalse);
    });

    test('an expired code is rejected', () async {
      final fake = _fake();
      final challenge = await _sendLogin(fake, 'ali', _req1);
      fake.advance(const Duration(seconds: 301));
      final r = await _call(fake, 'general/auth/PlayerLogin', {
        'method': 2,
        'challengeId': challenge,
        'code': fake.lastCode,
        'remember': false,
      });
      expect(r.code, 'INVALID_OR_EXPIRED_CODE');
    });

    test(
      'requestId: replay returns the same challenge, conflict is 409',
      () async {
        final fake = _fake();
        final first = await _sendLogin(fake, 'ali', _req1);
        final replay = await _sendLogin(fake, 'ali', _req1);
        expect(replay, first);
        expect(fake.sentCodes, hasLength(1));
        final conflict = await _call(fake, 'general/auth/SendPlayerLoginCode', {
          // Same requestId, another destination (email instead of mobile).
          'identifier': 'ali@example.com',
          'requestId': _req1,
        });
        expect(
          (conflict.status, conflict.code),
          (409, 'PLAYER_REQUEST_CONFLICT'),
        );
      },
    );

    test(
      'cooldown answers 429; an early resend kills the valid code',
      () async {
        final fake = _fake();
        final first = await _sendLogin(fake, 'ali', _req1);
        final early = await _call(fake, 'general/auth/SendPlayerLoginCode', {
          'identifier': 'ali',
          'requestId': _req2,
        });
        expect((early.status, early.code), (429, 'PLAYER_RATE_LIMIT'));
        expect(
          int.parse(early.headers['retry-after']!),
          inInclusiveRange(1, 60),
        );
        // The refused attempt row is now the newest: the still-valid first
        // code no longer signs in (audit 07 §5).
        final login = await _call(fake, 'general/auth/PlayerLogin', {
          'method': 2,
          'challengeId': first,
          'code': fake.lastCode,
          'remember': false,
        });
        expect(login.code, 'INVALID_OR_EXPIRED_CODE');
      },
    );

    test('a resend after the cooldown invalidates the old challenge', () async {
      final fake = _fake();
      final first = await _sendLogin(fake, 'ali', _req1);
      final oldCode = fake.lastCode;
      fake.advance(const Duration(seconds: 61));
      final second = await _sendLogin(fake, 'ali', _req2);
      expect(second, isNot(first));
      final stale = await _call(fake, 'general/auth/PlayerLogin', {
        'method': 2,
        'challengeId': first,
        'code': oldCode,
        'remember': false,
      });
      expect(stale.code, 'INVALID_OR_EXPIRED_CODE');
      final fresh = await _call(fake, 'general/auth/PlayerLogin', {
        'method': 2,
        'challengeId': second,
        'code': fake.lastCode,
        'remember': false,
      });
      expect(fresh.status, 200);
    });

    test('ineligible accounts: 403 by identifier, neutral by mobile', () async {
      final fake = UsersBackendFake()
        ..addAccount(
          userName: 'nomob',
          mobile: '9120000003',
          password: _strong,
          mobileVerified: false,
        );
      final byIdentifier = await _call(
        fake,
        'general/auth/SendPlayerLoginCode',
        {'identifier': 'nomob', 'requestId': _req1},
      );
      expect(byIdentifier.code, 'PLAYER_OTP_UNAVAILABLE');
      final neutral = await _call(fake, 'general/auth/SendPlayerLoginCode', {
        'mobile': '09120000003',
        'requestId': _req2,
      });
      expect(neutral.status, 200);
      expect(fake.sentCodes, isEmpty);
      final verify = await _call(fake, 'general/auth/PlayerLogin', {
        'method': 2,
        'challengeId': neutral.map['challengeId'],
        'code': 'P-12345',
        'remember': false,
      });
      expect(verify.code, 'INVALID_OR_EXPIRED_CODE');
    });

    test(
      'the flow cookie lives 900 s and a lost cookie breaks the code',
      () async {
        final fake = _fake();
        final challenge = await _sendLogin(fake, 'ali', _req1);
        expect(
          fake.cookieEvents.where((e) => e == 'set:PlayerPreAuth'),
          hasLength(1),
        );
        fake.advance(const Duration(seconds: 901));
        final r = await _call(fake, 'general/auth/PlayerLogin', {
          'method': 2,
          'challengeId': challenge,
          'code': fake.lastCode,
          'remember': false,
        });
        expect(r.code, 'INVALID_OR_EXPIRED_CODE');
        expect(
          fake.cookieEvents.where((e) => e == 'set:PlayerPreAuth'),
          hasLength(2),
        );
      },
    );
  });

  group('forgot password', () {
    test('send reveals nothing: always 200 with the masked input', () async {
      final fake = _fake();
      final known = await _call(
        fake,
        'general/auth/SendPlayerPasswordResetCode',
        {'identifier': '09121234567', 'requestId': _req1},
      );
      final unknown = await _call(
        fake,
        'general/auth/SendPlayerPasswordResetCode',
        {'identifier': '09350000000', 'requestId': _req2},
      );
      expect(known.status, 200);
      expect(known.map, {'maskedDestination': '***4567'});
      expect(unknown.map, {'maskedDestination': '***0000'});
      expect(fake.sentCodes, hasLength(1));
      // A cooldown refusal is swallowed too.
      final early = await _call(
        fake,
        'general/auth/SendPlayerPasswordResetCode',
        {'identifier': '09121234567', 'requestId': _req3},
      );
      expect(early.status, 200);
    });

    test('username identifier and missing requestId are refused', () async {
      final fake = _fake();
      final name = await _call(
        fake,
        'general/auth/SendPlayerPasswordResetCode',
        {'identifier': 'ali', 'requestId': _req1},
      );
      expect(name.code, 'RESET_CONTACT_REQUIRED');
      final none = await _call(
        fake,
        'general/auth/SendPlayerPasswordResetCode',
        {'identifier': '09121234567'},
      );
      expect(none.code, 'INVALID_CODE_REQUEST');
    });

    test('verify, ticket, new password opens the session', () async {
      final fake = _fake();
      await _call(fake, 'general/auth/SendPlayerPasswordResetCode', {
        'identifier': 'ali@example.com',
        'requestId': _req1,
      });
      final wrong = await _call(
        fake,
        'general/auth/VerifyPlayerPasswordResetCode',
        {'identifier': 'ali@example.com', 'code': 'P-00000'},
      );
      expect((wrong.status, wrong.code), (400, 'RESET_CODE_INVALID'));
      final verified = await _call(
        fake,
        'general/auth/VerifyPlayerPasswordResetCode',
        {'identifier': 'ali@example.com', 'code': fake.lastCode},
      );
      final ticket = verified.map['ticket']! as String;
      expect(ticket, startsWith('reset.'));
      final weak = await _call(fake, 'general/auth/ResetPlayerPassword', {
        'ticket': ticket,
        'newPassword': 'weak',
        'remember': false,
      });
      expect(weak.code, 'PASSWORD_RULE');
      final done = await _call(fake, 'general/auth/ResetPlayerPassword', {
        'ticket': ticket,
        'newPassword': 'Brandnew1!x',
        'remember': true,
      });
      expect(done.status, 200);
      expect(fake.signedIn, isTrue);
      expect(fake.accountByUserName('ali')!.password, 'Brandnew1!x');
      final again = await _call(fake, 'general/auth/ResetPlayerPassword', {
        'ticket': ticket,
        'newPassword': 'Brandnew2!x',
        'remember': false,
      });
      expect(again.code, 'RESET_TICKET_INVALID');
    });

    test('the fifth wrong reset code is a 429', () async {
      final fake = _fake();
      await _call(fake, 'general/auth/SendPlayerPasswordResetCode', {
        'identifier': '09121234567',
        'requestId': _req1,
      });
      _R? last;
      for (var i = 0; i < 5; i++) {
        last = await _call(fake, 'general/auth/VerifyPlayerPasswordResetCode', {
          'identifier': '09121234567',
          'code': 'P-00000',
        });
      }
      expect((last!.status, last.code), (429, 'PLAYER_RATE_LIMIT'));
    });
  });

  group('phone registration', () {
    Future<String> sendAndVerify(UsersBackendFake fake, String mobile) async {
      final sent = await _call(fake, 'general/player-registration/SendCode', {
        'mobile': mobile,
        'requestId': _req1,
      });
      expect(sent.status, 200, reason: '${sent.json}');
      final challenge = sent.map['challengeId']! as String;
      final verify = await _call(
        fake,
        'general/player-registration/VerifyCode',
        {'challengeId': challenge, 'code': fake.lastCode},
      );
      expect(verify.status, 200, reason: '${verify.json}');
      return challenge;
    }

    test('full journey: Complete opens no session, PlayerLogin does', () async {
      final fake = _fake();
      final challenge = await sendAndVerify(fake, '9351112233');
      final check = await _call(
        fake,
        'general/player-registration/CheckUserName',
        {'challengeId': challenge, 'userName': 'Newbie'},
      );
      expect(check.map['available'], isTrue);
      expect((check.map['suggestions']! as List), hasLength(3));
      final taken = await _call(
        fake,
        'general/player-registration/SaveUserName',
        {'challengeId': challenge, 'userName': 'ali'},
      );
      expect(taken.code, 'PLAYER_IDENTITY_TAKEN_OR_PROOF_USED');
      final bad = await _call(
        fake,
        'general/player-registration/SaveUserName',
        {'challengeId': challenge, 'userName': '1abc'},
      );
      expect(bad.code, 'INVALID_REGISTRATION_REQUEST');
      await _call(fake, 'general/player-registration/SaveUserName', {
        'challengeId': challenge,
        'userName': 'newbie',
      });
      final weak = await _call(fake, 'general/player-registration/Complete', {
        'challengeId': challenge,
        'password': 'weak',
      });
      expect(weak.code, 'PASSWORD_RULE');
      final done = await _call(fake, 'general/player-registration/Complete', {
        'challengeId': challenge,
        'password': _strong,
      });
      expect(done.map, {'registered': true, 'loginRequired': true});
      expect(fake.signedIn, isFalse);
      final replay = await _call(fake, 'general/player-registration/Complete', {
        'challengeId': challenge,
        'password': _strong,
      });
      expect(replay.map['registered'], isTrue);
      expect(fake.accountCount, 2);
      final login = await _call(fake, 'general/auth/PlayerLogin', {
        'method': 1,
        'identifier': '9351112233',
        'password': _strong,
        'remember': false,
      });
      expect(login.status, 200);
      expect(fake.signedIn, isTrue);
    });

    test('Current follows the steps and masks the contact', () async {
      final fake = _fake();
      final none = await _call(
        fake,
        'general/player-registration/Current',
        null,
        JsonMethod.get,
      );
      expect(none.map['found'], isFalse);
      final challenge = await sendAndVerify(fake, '9351112233');
      var current = await _call(
        fake,
        'general/player-registration/Current',
        null,
        JsonMethod.get,
      );
      expect(current.map['step'], 2);
      expect(current.map['mobileMasked'], '***2233');
      expect(current.map['challengeId'], challenge);
      expect(current.map['codePrefix'], 'P-');
      await _call(fake, 'general/player-registration/SaveUserName', {
        'challengeId': challenge,
        'userName': 'newbie',
      });
      current = await _call(
        fake,
        'general/player-registration/Current',
        null,
        JsonMethod.get,
      );
      expect(current.map['step'], 3);
      expect(current.map['userName'], 'newbie');
      // The expiry is written as Iran wall clock without an offset.
      expect((current.map['expiresAtUtc']! as String).endsWith('Z'), isFalse);
    });

    test('registered mobile, wrong code and a skipped verify', () async {
      final fake = _fake();
      final dup = await _call(fake, 'general/player-registration/SendCode', {
        'mobile': '09121234567',
        'requestId': _req1,
      });
      expect(dup.code, 'PLAYER_CONTACT_REGISTERED');
      final sent = await _call(fake, 'general/player-registration/SendCode', {
        'mobile': '09351112233',
        'requestId': _req2,
      });
      final challenge = sent.map['challengeId']! as String;
      final early = await _call(
        fake,
        'general/player-registration/SaveUserName',
        {'challengeId': challenge, 'userName': 'newbie'},
      );
      expect(early.code, 'INVALID_OR_EXPIRED_CODE');
      final wrong = await _call(
        fake,
        'general/player-registration/VerifyCode',
        {'challengeId': challenge, 'code': 'P-00000'},
      );
      expect(wrong.code, 'INVALID_OR_EXPIRED_CODE');
      final username = await _call(
        fake,
        'general/player-registration/SendCode',
        {'identifier': 'justaname', 'requestId': _req3},
      );
      expect(username.code, 'REGISTRATION_CONTACT_REQUIRED');
    });

    test('Complete needs a saved username and a verified code', () async {
      final fake = _fake();
      final challenge = await sendAndVerify(fake, '9351112233');
      final r = await _call(fake, 'general/player-registration/Complete', {
        'challengeId': challenge,
        'password': _strong,
      });
      expect(r.code, 'INVALID_REGISTRATION_REQUEST');
    });
  });

  group('email registration', () {
    test('draft first, VerifyCode creates the account, no session', () async {
      final fake = _fake();
      final sent = await _call(fake, 'general/player-registration/SendCode', {
        'identifier': 'new@example.com',
        'requestId': _req1,
      });
      final challenge = sent.map['challengeId']! as String;
      await _call(fake, 'general/player-registration/SaveUserName', {
        'challengeId': challenge,
        'userName': 'emailer',
      });
      final badAvatar = await _call(
        fake,
        'general/player-registration/SavePassword',
        {'challengeId': challenge, 'password': _strong, 'idAvatar': 11},
      );
      expect(badAvatar.code, 'INVALID_AVATAR');
      await _call(fake, 'general/player-registration/SavePassword', {
        'challengeId': challenge,
        'password': _strong,
        'idAvatar': 4,
      });
      expect(fake.accountCount, 1);
      final verify = await _call(
        fake,
        'general/player-registration/VerifyCode',
        {'challengeId': challenge, 'code': fake.lastCode},
      );
      expect(verify.status, 200);
      expect(fake.accountCount, 2);
      expect(fake.accountByUserName('emailer')!.avatar, 4);
      expect(fake.signedIn, isFalse);
      final login = await _call(fake, 'general/auth/PlayerLogin', {
        'method': 1,
        'identifier': 'new@example.com',
        'password': _strong,
        'remember': false,
      });
      expect(login.status, 200);
    });

    test(
      'a resend loses the draft: nothing is created until it is saved again',
      () async {
        final fake = _fake();
        final first = await _call(
          fake,
          'general/player-registration/SendCode',
          {'identifier': 'new@example.com', 'requestId': _req1},
        );
        final firstChallenge = first.map['challengeId']! as String;
        await _call(fake, 'general/player-registration/SaveUserName', {
          'challengeId': firstChallenge,
          'userName': 'emailer',
        });
        await _call(fake, 'general/player-registration/SavePassword', {
          'challengeId': firstChallenge,
          'password': _strong,
          'idAvatar': 2,
        });
        fake.advance(const Duration(seconds: 61));
        final second = await _call(
          fake,
          'general/player-registration/SendCode',
          {'identifier': 'new@example.com', 'requestId': _req2},
        );
        final secondChallenge = second.map['challengeId']! as String;
        final oldVerify = await _call(
          fake,
          'general/player-registration/VerifyCode',
          {'challengeId': firstChallenge, 'code': 'P-10000'},
        );
        expect(oldVerify.code, 'INVALID_OR_EXPIRED_CODE');
        final verify = await _call(
          fake,
          'general/player-registration/VerifyCode',
          {'challengeId': secondChallenge, 'code': fake.lastCode},
        );
        expect(verify.status, 200);
        expect(fake.accountCount, 1, reason: 'no draft, no account');
        await _call(fake, 'general/player-registration/SaveUserName', {
          'challengeId': secondChallenge,
          'userName': 'emailer',
        });
        await _call(fake, 'general/player-registration/SavePassword', {
          'challengeId': secondChallenge,
          'password': _strong,
          'idAvatar': 2,
        });
        final again = await _call(
          fake,
          'general/player-registration/VerifyCode',
          {'challengeId': secondChallenge, 'code': fake.lastCode},
        );
        expect(again.status, 200);
        expect(fake.accountCount, 2);
      },
    );
  });

  group('session faults and rotation', () {
    Future<UsersBackendFake> signedIn() async {
      final fake = _fake();
      await _call(fake, 'general/auth/PlayerLogin', {
        'method': 1,
        'identifier': 'ali',
        'password': _strong,
        'remember': false,
      });
      return fake;
    }

    Future<_R> me(UsersBackendFake fake) =>
        _call(fake, 'general/auth/Me', null, JsonMethod.get, const {});

    test('rotation changes the token on authenticated responses', () async {
      final fake = await signedIn();
      fake.rotateOnAuthenticated = true;
      final before = fake.authToken;
      expect((await me(fake)).status, 200);
      expect(fake.authToken, isNot(before));
      expect(fake.rotations, 1);
      expect(fake.cookieEvents, contains('rotate:AuthToken'));
    });

    test('revoked session is SESSION_INVALID', () async {
      final fake = await signedIn();
      fake.revokeSession();
      final r = await me(fake);
      expect((r.status, r.code), (401, 'SESSION_INVALID'));
    });

    test('AUTH_ERROR and AUTH_UNAVAILABLE are not session loss', () async {
      final fake = await signedIn();
      fake.authErrorOnNextAuthenticated = true;
      final error = await me(fake);
      expect((error.status, error.code), (401, 'AUTH_ERROR'));
      expect(fake.signedIn, isTrue);
      fake.authServiceDown = true;
      final down = await me(fake);
      expect((down.status, down.code), (503, 'AUTH_UNAVAILABLE'));
      expect(down.headers['retry-after'], '5');
      expect(fake.signedIn, isTrue);
    });

    test('calls are recorded for assertions', () async {
      final fake = _fake();
      await _call(fake, 'general/auth/ResolvePlayerIdentifier', {
        'identifier': 'ali',
      });
      final recorded = fake.callsTo('general/auth/ResolvePlayerIdentifier');
      expect(recorded, hasLength(1));
      expect(recorded.single.headers['x-player-auth'], '1');
      expect(recorded.single.body['identifier'], 'ali');
    });
  });
}
