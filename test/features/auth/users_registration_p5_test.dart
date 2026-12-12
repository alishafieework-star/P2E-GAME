import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/startup/remote_session_probe.dart';
import 'package:mygame_p2e/features/auth/auth.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

import '../../support/users_backend_fake.dart';

const _origin = 'https://player.test';
const _strong = 'Abcdefg1!x';
const _mobile = '+989351112233';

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

/// Sends and verifies the registration code for [_mobile].
Future<OtpChallengeDto> _verified(
  UsersApiClient client,
  UsersBackendFake fake,
) async {
  await client.resolvePhone(_mobile, null);
  final challenge = await client.sendPhoneCode(_mobile, false, null);
  await client.verifyRegistration(
    challenge.id,
    fake.lastCode!.substring(2),
    null,
  );
  return challenge;
}

void main() {
  group('phone registration through the real client (D-463)', () {
    test(
      'Complete then PlayerLogin: the password is sent exactly twice',
      () async {
        final fake = _fake();
        final client = _client(fake);
        await _verified(client, fake);
        final check = await client.checkUsername('newbie', null);
        expect(check.available, isTrue);
        await client.completeRegistration({
          'username': 'newbie',
          'password': _strong,
          'phone': _mobile,
          'remember': true,
        }, null);
        expect(fake.signedIn, isTrue);
        expect(fake.accountByUserName('newbie'), isNotNull);
        final withPassword = fake.calls
            .where((c) => c.body.containsKey('password'))
            .map((c) => c.action)
            .toList();
        expect(withPassword, [
          'general/player-registration/Complete',
          'general/auth/PlayerLogin',
        ]);
        // The order of the registration calls.
        final order = fake.calls
            .map((c) => c.action)
            .where(
              (a) =>
                  a.endsWith('SaveUserName') ||
                  a.endsWith('Complete') ||
                  a.endsWith('PlayerLogin'),
            )
            .toList();
        expect(order, [
          'general/player-registration/SaveUserName',
          'general/player-registration/Complete',
          'general/auth/PlayerLogin',
        ]);
        // Every other call stays free of the password, in body and headers.
        for (final call in fake.calls) {
          expect(call.headers.values.join(), isNot(contains(_strong)));
        }
      },
    );

    test(
      'the sign-in after Complete uses the real mobile and remember',
      () async {
        final fake = _fake();
        final client = _client(fake);
        await _verified(client, fake);
        await client.completeRegistration({
          'username': 'newbie',
          'password': _strong,
          'phone': _mobile,
          'remember': true,
        }, null);
        final login = fake.callsTo('general/auth/PlayerLogin').single.body;
        expect(login['method'], 1);
        expect(login['identifier'], '9351112233');
        expect(login['remember'], isTrue);
      },
    );

    test(
      'the avatar is not part of Complete (the picker comes later)',
      () async {
        final fake = _fake();
        final client = _client(fake);
        await _verified(client, fake);
        await client.completeRegistration({
          'username': 'newbie',
          'password': _strong,
          'phone': _mobile,
          'avatarCharacter': 4,
          'avatarTheme': 2,
        }, null);
        final complete = fake
            .callsTo('general/player-registration/Complete')
            .single
            .body;
        expect(complete.keys.toSet(), {'challengeId', 'password'});
        expect(fake.accountByUserName('newbie')!.avatar, 1);
      },
    );

    test(
      'a taken username, a weak password and a registered number map',
      () async {
        final fake = _fake();
        final client = _client(fake);
        await _verified(client, fake);
        await expectLater(
          client.completeRegistration({
            'username': 'ali',
            'password': _strong,
            'phone': _mobile,
          }, null),
          _fault(AuthDataFault.usernameTaken),
        );
        await expectLater(
          client.completeRegistration({
            'username': 'newbie',
            'password': 'weak',
            'phone': _mobile,
          }, null),
          _fault(AuthDataFault.passwordRule),
        );
        expect(fake.signedIn, isFalse);
        expect(fake.accountCount, 1);
        // The same mobile as an existing account is refused at the send.
        final other = _client(fake);
        await other.resolvePhone('+989121234567', null);
        // Resolve says the account exists, so registration is never offered;
        // a direct SendCode still answers with the registered-contact code.
        final direct = await fake.send(
          uri: Uri.parse(
            'https://player.test/api/persons/general/player-registration/SendCode',
          ),
          method: JsonMethod.post,
          headers: const {'x-player-auth': '1', 'origin': _origin},
          body: const {
            'mobile': '9121234567',
            'requestId': '77777777-7777-4777-8777-777777777777',
          },
        );
        expect(direct.status, 409);
      },
    );
  });

  group('resume after a restart (D-AUTH-04)', () {
    test('the next screen follows the last COMPLETED server step', () {
      OtpChallengeDto challenge() => OtpChallengeDto(
        id: 'c',
        prefix: 'P-',
        length: 5,
        resendSeconds: 0,
        expires: DateTime.utc(2030),
        destination: '***2233',
      );
      RegistrationResume resume(
        int step, {
        bool withChallenge = true,
        String name = '',
      }) => RegistrationResume(
        step: step,
        maskedMobile: '***2233',
        userName: name,
        challenge: withChallenge ? challenge() : null,
      );

      final one = resumeFlowFor(resume(1)) as AccountJourney;
      expect(one.step, AuthStep.verify);
      expect(one.challenge, isNotNull);
      expect(resumeFlowFor(resume(1, withChallenge: false)), isNull);

      final two = resumeFlowFor(resume(2)) as AccountJourney;
      expect(two.step, AuthStep.username);

      final three = resumeFlowFor(resume(3, name: 'newbie')) as AccountJourney;
      expect(three.step, AuthStep.createPassword);
      expect(three.username, 'newbie');
      expect(resumeFlowFor(resume(3)), isNull);

      // The account already exists and has no session: sign in from Entry.
      expect(resumeFlowFor(resume(4, name: 'newbie')), isNull);
    });

    test('a verified registration resumes at step 2 and can finish', () async {
      final fake = _fake();
      final before = _client(fake);
      await _verified(before, fake);
      // The process dies: a new client knows nothing but the server's state.
      final after = _client(fake);
      final resume = await after.resumeRegistration();
      expect(resume, isNotNull);
      expect(resume!.step, 2);
      expect(resume.maskedMobile, '***2233');
      expect(resumeFlowFor(resume), isA<AccountJourney>());
      expect(
        (resumeFlowFor(resume)! as AccountJourney).step,
        AuthStep.username,
      );
      await after.checkUsername('newbie', null);
      await after.completeRegistration({
        'username': 'newbie',
        'password': _strong,
        'phone': resume.maskedMobile, // only the masked mobile is known
      }, null);
      expect(fake.signedIn, isTrue);
      // The login used the username, because the mobile is masked.
      final login = fake.callsTo('general/auth/PlayerLogin').single.body;
      expect(login['identifier'], 'newbie');
    });

    test(
      'a username-saved registration resumes at step 3 and can finish',
      () async {
        final fake = _fake();
        final before = _client(fake);
        await _verified(before, fake);
        await before.checkUsername('newbie', null);
        final challengeId = before.registrationChallengeId!;
        await fake.send(
          uri: Uri.parse(
            'https://player.test/api/persons/general/player-registration/SaveUserName',
          ),
          method: JsonMethod.post,
          headers: const {'x-player-auth': '1', 'origin': _origin},
          body: {'challengeId': challengeId, 'userName': 'newbie'},
        );
        final after = _client(fake);
        final resume = await after.resumeRegistration();
        expect(resume!.step, 3);
        expect(resume.userName, 'newbie');
        await after.completeRegistration({
          'username': resume.userName,
          'password': _strong,
          'phone': resume.maskedMobile,
        }, null);
        expect(fake.signedIn, isTrue);
      },
    );

    test('a finished registration has nothing to resume into', () async {
      final fake = _fake();
      final first = _client(fake);
      await _verified(first, fake);
      await first.completeRegistration({
        'username': 'newbie',
        'password': _strong,
        'phone': _mobile,
      }, null);
      await first.logout();
      final after = _client(fake);
      final resume = await after.resumeRegistration();
      // The attempt is consumed: the server reports it as expired.
      expect(resume, isNull);
    });

    test('an expired flow cookie ends the resume', () async {
      final fake = _fake();
      final before = _client(fake);
      await _verified(before, fake);
      fake.advance(const Duration(seconds: 901));
      expect(await _client(fake).resumeRegistration(), isNull);
    });
  });

  group('failure messages (P5)', () {
    test('reasons from the data layer pick their own message', () {
      AuthMessage? field(Map<String, String> fields) =>
          AuthFailureMapper.map(ValidationFailure(fields)).field;
      expect(
        field({'identifier': 'blocked', 'reason': 'contact_registered'}),
        AuthMessage.contactRegistered,
      );
      expect(
        field({'identifier': 'blocked', 'reason': 'username_taken'}),
        AuthMessage.usernameTaken,
      );
      expect(
        field({'password': 'invalid', 'reason': 'password_rule'}),
        AuthMessage.passwordRejected,
      );
      expect(
        field({'password': 'invalid', 'reason': 'credentials_changed'}),
        AuthMessage.credentialsChanged,
      );
      expect(
        field({'identifier': 'blocked', 'reason': 'on_break'}),
        AuthMessage.onBreak,
      );
      expect(field({'otp': 'expired'}), AuthMessage.codeExpired);
      // Unchanged families.
      expect(field({'otp': 'invalid'}), AuthMessage.invalidCode);
      expect(field({'password': 'invalid'}), AuthMessage.invalidPassword);
      expect(field({'identifier': 'blocked'}), AuthMessage.blocked);
    });
  });
}
