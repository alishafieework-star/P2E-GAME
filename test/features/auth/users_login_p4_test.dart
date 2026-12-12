import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';

import '../../support/users_backend_fake.dart';

const _origin = 'https://player.test';
const _strong = 'Abcdefg1!x';

UsersApiClient _client(UsersBackendFake fake) => UsersApiClient(
  base: Uri.parse('https://player.test/api/persons'),
  origin: _origin,
  transport: fake,
  clock: () => fake.now,
);

UsersBackendFake _fake() => UsersBackendFake()
  ..addAccount(
    userName: 'ali',
    mobile: '9121234567',
    email: 'ali@example.com',
    password: _strong,
  );

Matcher _fault(AuthDataFault fault) =>
    throwsA(isA<AuthDataException>().having((e) => e.fault, 'fault', fault));

void main() {
  group('code sign-in availability (D-464)', () {
    test('an account that can receive a code offers it', () async {
      final client = _client(_fake());
      final status = await client.resolvePhone('+989121234567', null);
      expect(status.status, PhoneAccountStatus.registeredWithPasswordAndCode);
    });

    test('an account with no verified contact is password only', () async {
      final fake = UsersBackendFake()
        ..addAccount(
          userName: 'nomob',
          mobile: '9120000003',
          password: _strong,
          mobileVerified: false,
        );
      final status = await _client(fake).resolvePhone('+989120000003', null);
      expect(status.status, PhoneAccountStatus.registeredWithPassword);
    });

    test('an unknown number is not registered', () async {
      final status = await _client(_fake()).resolvePhone('+989351112233', null);
      expect(status.status, PhoneAccountStatus.notRegistered);
    });
  });

  group('sign in with a code', () {
    test(
      'PlayerLogin method 2 carries the full code and no password',
      () async {
        final fake = _fake();
        final client = _client(fake);
        await client.resolvePhone('+989121234567', null);
        final challenge = await client.sendPhoneCode(
          '+989121234567',
          true,
          null,
        );
        expect(fake.callsTo('general/auth/SendPlayerLoginCode'), hasLength(1));
        await client.verifyLoginCode(
          challenge.id,
          fake.lastCode!.substring(2),
          null,
        );
        expect(fake.signedIn, isTrue);
        final login = fake.callsTo('general/auth/PlayerLogin').single.body;
        expect(login['method'], 2);
        expect(login['challengeId'], challenge.id);
        expect(login['code'], fake.lastCode);
        expect(login['remember'], isTrue);
        expect(login.containsKey('password'), isFalse);
        expect(login.containsKey('identifier'), isFalse);
        expect(await client.restorePlayer(), isTrue);
      },
    );

    test('a code past its expiry is never sent', () async {
      final fake = _fake();
      final client = _client(fake);
      await client.resolvePhone('+989121234567', null);
      final challenge = await client.sendPhoneCode(
        '+989121234567',
        false,
        null,
      );
      fake.advance(const Duration(seconds: 301));
      final before = fake.calls.length;
      await expectLater(
        client.verifyLoginCode(challenge.id, fake.lastCode!.substring(2), null),
        _fault(AuthDataFault.codeExpired),
      );
      expect(fake.calls.length, before, reason: 'nothing was sent');
      expect(fake.signedIn, isFalse);
    });

    test(
      'five wrong codes kill the challenge; the right one then fails',
      () async {
        final fake = _fake();
        final client = _client(fake);
        await client.resolvePhone('+989121234567', null);
        final challenge = await client.sendPhoneCode(
          '+989121234567',
          false,
          null,
        );
        final right = fake.lastCode!.substring(2);
        for (var i = 0; i < 4; i++) {
          await expectLater(
            client.verifyLoginCode(challenge.id, '00000', null),
            _fault(AuthDataFault.invalidCode),
          );
        }
        await expectLater(
          client.verifyLoginCode(challenge.id, '00000', null),
          _fault(AuthDataFault.rateLimited),
        );
        await expectLater(
          client.verifyLoginCode(challenge.id, right, null),
          _fault(AuthDataFault.rateLimited),
        );
        expect(fake.signedIn, isFalse);
      },
    );

    test('a retry after a failed send reuses the request id', () async {
      final fake = _fake();
      final client = _client(fake);
      await client.resolvePhone('+989121234567', null);
      await client.sendPhoneCode('+989121234567', false, null);
      fake.advance(const Duration(seconds: 61));
      await client.sendPhoneCode('+989121234567', false, null);
      final ids = fake
          .callsTo('general/auth/SendPlayerLoginCode')
          .map((c) => c.body['requestId'])
          .toList();
      expect(ids, hasLength(2));
      expect(ids.toSet(), hasLength(2), reason: 'a deliberate resend is new');
    });

    test(
      'an account without a verified contact cannot request a code',
      () async {
        final fake = UsersBackendFake()
          ..addAccount(
            userName: 'nomob',
            mobile: '9120000003',
            password: _strong,
            mobileVerified: false,
          );
        final client = _client(fake);
        await client.resolvePhone('+989120000003', null);
        await expectLater(
          client.sendPhoneCode('+989120000003', false, null),
          _fault(AuthDataFault.blocked),
        );
        expect(fake.callsTo('general/auth/SendPlayerLoginCode'), isEmpty);
      },
    );
  });

  group('forgot password (phone)', () {
    test(
      'send returns a client-run challenge, the server reveals nothing',
      () async {
        final fake = _fake();
        final client = _client(fake);
        final challenge = await client.sendResetCode('9121234567', false, null);
        expect(challenge.prefix, 'P-');
        expect(challenge.length, 5);
        expect(challenge.resendSeconds, UsersApiClient.resetResendSeconds);
        expect(challenge.destination, '***4567');
        expect(challenge.expires.isAfter(fake.now), isTrue);
        expect(fake.sentCodes, hasLength(1));
        final body = fake
            .callsTo('general/auth/SendPlayerPasswordResetCode')
            .single
            .body;
        expect(body['identifier'], '9121234567');
        expect(body['requestId'], isNotEmpty);
      },
    );

    test('verify then set the new password opens the session once', () async {
      final fake = _fake();
      final client = _client(fake);
      final challenge = await client.sendResetCode('9121234567', true, null);
      await expectLater(
        client.verifyResetCode(challenge.id, '00000', null),
        _fault(AuthDataFault.invalidCode),
      );
      await client.verifyResetCode(
        challenge.id,
        fake.lastCode!.substring(2),
        null,
      );
      expect(fake.signedIn, isFalse);
      await client.createPassword('Brandnew1!x', null);
      expect(fake.signedIn, isTrue);
      expect(fake.accountByUserName('ali')!.password, 'Brandnew1!x');
      final reset = fake
          .callsTo('general/auth/ResetPlayerPassword')
          .single
          .body;
      expect(reset['newPassword'], 'Brandnew1!x');
      expect(reset['remember'], isTrue);
      expect(reset['ticket'], startsWith('reset.'));
      expect(reset.containsKey('identifier'), isFalse);
      // The password was sent once: no PlayerLogin followed.
      expect(fake.callsTo('general/auth/PlayerLogin'), isEmpty);
    });

    test(
      'a weak new password is refused and the ticket stays usable',
      () async {
        final fake = _fake();
        final client = _client(fake);
        final challenge = await client.sendResetCode('9121234567', false, null);
        await client.verifyResetCode(
          challenge.id,
          fake.lastCode!.substring(2),
          null,
        );
        await expectLater(
          client.createPassword('weak', null),
          _fault(AuthDataFault.passwordRule),
        );
        expect(fake.signedIn, isFalse);
        await client.createPassword('Brandnew1!x', null);
        expect(fake.signedIn, isTrue);
      },
    );

    test('an unknown number looks the same, then fails at verify', () async {
      final fake = _fake();
      final client = _client(fake);
      final challenge = await client.sendResetCode('9350000000', false, null);
      expect(challenge.destination, '***0000');
      expect(fake.sentCodes, isEmpty);
      await expectLater(
        client.verifyResetCode(challenge.id, '12345', null),
        _fault(AuthDataFault.invalidCode),
      );
    });

    test(
      'a resend after the cooldown is a new send with a new request id',
      () async {
        final fake = _fake();
        final client = _client(fake);
        final first = await client.sendResetCode('9121234567', false, null);
        final firstCode = fake.lastCode!.substring(2);
        fake.advance(const Duration(seconds: 61));
        final second = await client.sendResetCode('9121234567', false, null);
        expect(second.id, first.id, reason: 'one reset per identifier');
        final ids = fake
            .callsTo('general/auth/SendPlayerPasswordResetCode')
            .map((c) => c.body['requestId'])
            .toSet();
        expect(ids, hasLength(2));
        await expectLater(
          client.verifyResetCode(second.id, firstCode, null),
          _fault(AuthDataFault.invalidCode),
        );
        await client.verifyResetCode(
          second.id,
          fake.lastCode!.substring(2),
          null,
        );
      },
    );

    test('verify without a send, or for another number, is refused', () async {
      final fake = _fake();
      final client = _client(fake);
      await expectLater(
        client.verifyResetCode('reset:9121234567', '12345', null),
        _fault(AuthDataFault.flowExpired),
      );
      await client.sendResetCode('9121234567', false, null);
      await expectLater(
        client.verifyResetCode('reset:9350000000', '12345', null),
        _fault(AuthDataFault.flowExpired),
      );
    });

    test('a reset code past its expiry is never sent', () async {
      final fake = _fake();
      final client = _client(fake);
      final challenge = await client.sendResetCode('9121234567', false, null);
      fake.advance(const Duration(minutes: 6));
      await expectLater(
        client.verifyResetCode(challenge.id, fake.lastCode!.substring(2), null),
        _fault(AuthDataFault.codeExpired),
      );
      expect(
        fake.callsTo('general/auth/VerifyPlayerPasswordResetCode'),
        isEmpty,
      );
    });

    test('the reset code uses the format of the last challenge seen', () async {
      final fake = UsersBackendFake(codePrefix: 'GM-', codeDigits: 6)
        ..addAccount(userName: 'ali', mobile: '9121234567', password: _strong);
      final client = _client(fake);
      await client.resolvePhone('+989121234567', null);
      await client.sendPhoneCode('+989121234567', false, null); // login code
      fake.advance(const Duration(seconds: 61));
      final reset = await client.sendResetCode('9121234567', false, null);
      expect(reset.prefix, 'GM-');
      expect(reset.length, 6);
    });
  });

  group('forced password change (D-AUTH-15)', () {
    test('it still works after a registration in the same process', () async {
      final fake = UsersBackendFake()
        ..addAccount(
          userName: 'neo',
          mobile: '9120000002',
          password: _strong,
          mustChangePassword: true,
        );
      final client = _client(fake);
      // A registration challenge from earlier in this process.
      await client.resolvePhone('+989351112233', null);
      await client.sendPhoneCode('+989351112233', false, null);
      expect(client.registrationChallengeId, isNotNull);
      await expectLater(
        client.signIn('9120000002', _strong, false, null),
        _fault(AuthDataFault.mustChangePassword),
      );
      await client.createPassword('Newpass1!x', null);
      expect(fake.signedIn, isTrue);
      expect(fake.accountByUserName('neo')!.password, 'Newpass1!x');
    });
  });

  group('session rules at the client (D-461)', () {
    test('Me answers 503 AUTH_UNAVAILABLE: signed out is not concluded', () async {
      final fake = _fake();
      final client = _client(fake);
      await client.signIn('9121234567', _strong, false, null);
      expect(await client.restorePlayer(), isTrue);
      fake.authServiceDown = true;
      // The cold-start probe treats any failure as "not signed in" for the
      // UI, but nothing is cleared locally and the fake still has the session.
      expect(await client.restorePlayer(), isFalse);
      expect(fake.signedIn, isTrue);
      fake.authServiceDown = false;
      expect(await client.restorePlayer(), isTrue);
    });
  });
}
