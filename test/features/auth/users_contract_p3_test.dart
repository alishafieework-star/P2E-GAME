import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/auth/src/data/remote/users_time.dart';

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

void main() {
  group('faultFor maps every backend code (D-461)', () {
    const matrix = <(String?, int, String?, AuthDataFault)>[
      ('PLAYER_RATE_LIMIT', 429, '30', AuthDataFault.rateLimited),
      ('PLAYER_BUSY', 429, '1', AuthDataFault.rateLimited),
      (null, 429, null, AuthDataFault.rateLimited),
      ('INVALID_CREDENTIALS', 401, null, AuthDataFault.invalidPassword),
      ('INVALID_OR_EXPIRED_CODE', 400, null, AuthDataFault.invalidCode),
      ('RESET_CODE_INVALID', 400, null, AuthDataFault.invalidCode),
      ('RESET_TICKET_INVALID', 400, null, AuthDataFault.flowExpired),
      ('INVALID_PASSWORD_GRANT', 400, null, AuthDataFault.flowExpired),
      ('INVALID_REGISTRATION_REQUEST', 400, null, AuthDataFault.flowExpired),
      ('PASSWORD_RULE', 400, null, AuthDataFault.passwordRule),
      ('PASSWORD_UNCHANGED', 400, null, AuthDataFault.passwordRule),
      ('CREDENTIALS_CHANGED', 409, null, AuthDataFault.credentialsChanged),
      ('PLAYER_CONTACT_REGISTERED', 409, null, AuthDataFault.contactRegistered),
      (
        'PLAYER_IDENTITY_TAKEN_OR_PROOF_USED',
        409,
        null,
        AuthDataFault.usernameTaken,
      ),
      (
        'PLAYER_IDENTIFIER_AMBIGUOUS',
        409,
        null,
        AuthDataFault.ambiguousIdentifier,
      ),
      ('ON_BREAK', 409, null, AuthDataFault.onBreak),
      ('PLAYER_OTP_UNAVAILABLE', 403, null, AuthDataFault.blocked),
      ('ORIGIN_OR_CSRF_REJECTED', 403, null, AuthDataFault.blocked),
      ('ORIGIN_MISMATCH', 403, null, AuthDataFault.blocked),
      ('REGISTRATION_CONTACT_REQUIRED', 400, null, AuthDataFault.blocked),
      ('RESET_CONTACT_REQUIRED', 400, null, AuthDataFault.blocked),
      ('PLAYER_REQUEST_CONFLICT', 409, null, AuthDataFault.blocked),
      ('PLAYER_REQUIRED', 403, null, AuthDataFault.blocked),
      // A dependency that is down is a server fault, Retry-After or not.
      ('AUTH_UNAVAILABLE', 503, '5', AuthDataFault.server),
      ('OTP_UNAVAILABLE', 503, null, AuthDataFault.server),
      ('AUTH_DEPENDENCY_UNAVAILABLE', 503, null, AuthDataFault.server),
      ('PLAYER_LIMITS_UNAVAILABLE', 503, null, AuthDataFault.server),
      // A model-binding 400 has no errorCode.
      (null, 400, null, AuthDataFault.server),
      ('SOMETHING_NEW', 500, null, AuthDataFault.server),
    ];
    for (final (code, status, retry, expected) in matrix) {
      test('$code $status -> ${expected.name}', () {
        expect(faultFor(code, status, retry), expected);
      });
    }
  });

  group('Users time (audit D-AUTH-14)', () {
    test('a value with Z or an offset is exact', () {
      expect(
        parseUsersTime('2026-12-12T09:00:00Z'),
        DateTime.utc(2026, 12, 12, 9),
      );
      expect(
        parseUsersTime('2026-12-12T12:30:00+03:30'),
        DateTime.utc(2026, 12, 12, 9),
      );
      expect(
        parseUsersTime('2026-12-12T05:00:00-04:00'),
        DateTime.utc(2026, 12, 12, 9),
      );
      expect(
        parseUsersTime('2026-12-12T09:00:00.123456Z'),
        DateTime.utc(2026, 12, 12, 9, 0, 0, 123, 456),
      );
    });

    test('a value without a zone is Iran wall-clock time (UTC+3:30)', () {
      expect(
        parseUsersTime('2026-12-12T12:30:00'),
        DateTime.utc(2026, 12, 12, 9),
      );
      expect(
        parseUsersTime('2026-12-12T00:10:00.5'),
        DateTime.utc(2026, 12, 11, 20, 40, 0, 500),
      );
    });

    test('the result is always UTC', () {
      expect(parseUsersTime('2026-12-12T12:30:00').isUtc, isTrue);
      expect(parseUsersTime('2026-12-12T09:00:00Z').isUtc, isTrue);
    });
  });

  group('UsersApiClient against the contract fake', () {
    test('Current resume reads the Iran-time expiry correctly', () async {
      final fake = _fake();
      final client = _client(fake);
      await client.resolvePhone('+989351112233', null);
      final challenge = await client.sendPhoneCode(
        '+989351112233',
        false,
        null,
      );
      final resume = await client.resumeRegistration();
      expect(resume, isNotNull);
      expect(resume!.step, 1);
      final resumed = resume.challenge!;
      expect(resumed.prefix, 'P-');
      expect(resumed.length, 5);
      // The server wrote the expiry as Iran local time with no offset; read
      // correctly it equals the real expiry within a second.
      expect(
        resumed.expires.difference(challenge.expires).inSeconds.abs(),
        lessThan(2),
      );
      expect(resumed.expires.isUtc, isTrue);
    });

    test(
      'a code is sent as prefix plus digits, never without a prefix',
      () async {
        final fake = _fake();
        final client = _client(fake);
        await client.resolvePhone('+989351112233', null);
        final challenge = await client.sendPhoneCode(
          '+989351112233',
          false,
          null,
        );
        expect(challenge.prefix, 'P-');
        final digits = fake.lastCode!.substring(2);
        await client.verifyRegistration(challenge.id, digits, null);
        final verify = fake.callsTo('general/player-registration/VerifyCode');
        expect(verify.single.body['code'], 'P-$digits');
      },
    );

    test('letters or an unknown challenge never reach the server', () async {
      final fake = _fake();
      final client = _client(fake);
      await client.resolvePhone('+989351112233', null);
      final challenge = await client.sendPhoneCode(
        '+989351112233',
        false,
        null,
      );
      final before = fake.calls.length;
      await expectLater(
        client.verifyRegistration(challenge.id, '12a45', null),
        throwsA(
          isA<AuthDataException>().having(
            (e) => e.fault,
            'fault',
            AuthDataFault.invalidCode,
          ),
        ),
      );
      await expectLater(
        client.verifyRegistration(
          '00000000-0000-4000-8000-0000000000ff',
          '12345',
          null,
        ),
        throwsA(isA<AuthDataException>()),
      );
      expect(fake.calls.length, before, reason: 'nothing was sent');
    });

    test(
      'wrong code is invalidCode, five wrong codes are rateLimited',
      () async {
        final fake = _fake();
        final client = _client(fake);
        await client.resolvePhone('+989351112233', null);
        final challenge = await client.sendPhoneCode(
          '+989351112233',
          false,
          null,
        );
        AuthDataFault? last;
        for (var i = 0; i < 5; i++) {
          try {
            await client.verifyRegistration(challenge.id, '00000', null);
          } on AuthDataException catch (error) {
            last = error.fault;
            if (i < 4) expect(last, AuthDataFault.invalidCode);
          }
        }
        expect(last, AuthDataFault.rateLimited);
      },
    );

    test('contact, username and password answers keep their reason', () async {
      final fake = _fake();
      final client = _client(fake);
      // Already registered mobile.
      await client.resolvePhone('+989121234567', null);
      // The status says "registered", so register a different number.
      await client.resolvePhone('+989351112233', null);
      final challenge = await client.sendPhoneCode(
        '+989351112233',
        false,
        null,
      );
      await client.verifyRegistration(
        challenge.id,
        fake.lastCode!.substring(2),
        null,
      );
      await expectLater(
        client.completeRegistration({
          'username': 'ali',
          'password': _strong,
          'phone': '+989351112233',
        }, null),
        throwsA(
          isA<AuthDataException>().having(
            (e) => e.fault,
            'fault',
            AuthDataFault.usernameTaken,
          ),
        ),
      );
    });

    test('the sign-in password reaches the fake once per attempt', () async {
      final fake = _fake();
      final client = _client(fake);
      await client.resolvePhone('+989121234567', null);
      await client.signIn('9121234567', _strong, false, null);
      expect(fake.callsTo('general/auth/PlayerLogin'), hasLength(1));
      expect(await client.restorePlayer(), isTrue);
    });
  });

  group('rule constants follow the backend (D-461)', () {
    test('username policy is 3 to 16 with a letter first', () {
      expect(UsernamePolicy.minLength, 3);
      expect(UsernamePolicy.maxLength, 16);
      for (final ok in ['abc', 'A1b', 'a' * 16, 'Nova2']) {
        expect(UsernamePolicy.hasLegalShape(ok), isTrue, reason: ok);
        expect(UsernamePolicy.matchesWire(ok), isTrue, reason: ok);
      }
      for (final bad in ['ab', 'a' * 17, '1abc', 'ab_c', 'ab c', '']) {
        expect(UsernamePolicy.hasLegalShape(bad), isFalse, reason: bad);
      }
      expect(UsernamePolicy.matchesWire('NOVA'), isTrue); // lower-cased first
    });

    test('the fake backend accepts exactly what the client accepts', () {
      for (final name in ['abc', 'nova2', 'a' * 16, 'ab', 'a' * 17, '1abc']) {
        expect(
          UsersBackendFake.validRegistrationUserName(name),
          UsernamePolicy.matchesWire(name),
          reason: name,
        );
      }
    });
  });
}
