import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

import '../../support/users_backend_fake.dart';

const _origin = 'https://player.test';
const _strong = 'Abcdefg1!x';
const _email = 'new.person@example.com';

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

List<String> _passwordCalls(UsersBackendFake fake) => fake.calls
    .where(
      (c) =>
          c.body.containsKey('password') || c.body.containsKey('newPassword'),
    )
    .map((c) => c.action)
    .toList();

void main() {
  group('email sign-in availability (D-464)', () {
    test('an email that can receive a code offers it', () async {
      final status = await _client(_fake())
          .resolveEmail('ali@example.com', null);
      expect(status.registered, isTrue);
      expect(status.canUseCode, isTrue);
      expect(status.toDomain(), EmailAccountStatus.registeredWithCode);
    });

    test('an unknown email is not registered', () async {
      final status = await _client(_fake()).resolveEmail(_email, null);
      expect(status.toDomain(), EmailAccountStatus.notRegistered);
    });

    test('two accounts on one email are ambiguous', () async {
      final fake = _fake()
        ..addAccount(
          userName: 'ali2',
          email: 'ali@example.com',
          password: _strong,
        );
      await expectLater(
        _client(fake).resolveEmail('ali@example.com', null),
        _fault(AuthDataFault.ambiguousIdentifier),
      );
    });
  });

  group('email registration in the Figma order (D-463)', () {
    test('draft first, the code last: the password is sent twice', () async {
      final fake = _fake();
      final client = _client(fake);
      await client.resolveEmail(_email, null);
      final challenge = await client.sendEmailRegistrationCode(
        _email,
        true,
        null,
      );
      expect(challenge.prefix, 'P-');
      final send = fake.callsTo('general/player-registration/SendCode').single;
      expect(send.body['identifier'], _email);
      expect(send.body.containsKey('mobile'), isFalse);
      expect((await client.checkUsername('emailer', null)).available, isTrue);
      await client.saveEmailDraft('Emailer', _strong, null);
      expect(fake.accountCount, 1, reason: 'no account before the code');
      expect(fake.signedIn, isFalse);
      await client.verifyRegistration(
        challenge.id,
        fake.lastCode!.substring(2),
        null,
      );
      expect(fake.signedIn, isTrue);
      expect(fake.accountCount, 2);
      final account = fake.accountByUserName('emailer')!;
      expect(account.email, _email);
      // The password went to SavePassword and to PlayerLogin, nowhere else.
      expect(_passwordCalls(fake), [
        'general/player-registration/SavePassword',
        'general/auth/PlayerLogin',
      ]);
      expect(fake.callsTo('general/player-registration/Complete'), isEmpty);
      final login = fake.callsTo('general/auth/PlayerLogin').single.body;
      expect(login['identifier'], _email);
      expect(login['remember'], isTrue);
      // The order of the registration calls.
      final order = fake.calls
          .map((c) => c.action)
          .where(
            (a) =>
                a.endsWith('SendCode') ||
                a.endsWith('SaveUserName') ||
                a.endsWith('SavePassword') ||
                a.endsWith('VerifyCode') ||
                a.endsWith('PlayerLogin'),
          )
          .toList();
      expect(order, [
        'general/player-registration/SendCode',
        'general/player-registration/SaveUserName',
        'general/player-registration/SavePassword',
        'general/player-registration/VerifyCode',
        'general/auth/PlayerLogin',
      ]);
    });

    test('no avatar is sent (Q-25)', () async {
      final fake = _fake();
      final client = _client(fake);
      await client.sendEmailRegistrationCode(_email, false, null);
      await client.saveEmailDraft('emailer', _strong, null);
      final save = fake
          .callsTo('general/player-registration/SavePassword')
          .single;
      expect(save.body.keys.toSet(), {'challengeId', 'password'});
    });

    test('the held password is used once and then gone', () async {
      final fake = _fake();
      final client = _client(fake);
      final challenge = await client.sendEmailRegistrationCode(
        _email,
        false,
        null,
      );
      await client.saveEmailDraft('emailer', _strong, null);
      await client.verifyRegistration(
        challenge.id,
        fake.lastCode!.substring(2),
        null,
      );
      // A second call cannot sign in again: no password is kept.
      await client
          .verifyRegistration(challenge.id, fake.lastCode!.substring(2), null)
          .then<void>((_) {}, onError: (Object _) {});
      expect(fake.callsTo('general/auth/PlayerLogin'), hasLength(1));
    });

    test('without a saved draft the code is never sent', () async {
      final fake = _fake();
      final client = _client(fake);
      final challenge = await client.sendEmailRegistrationCode(
        _email,
        false,
        null,
      );
      final before = fake.calls.length;
      await expectLater(
        client.verifyRegistration(
          challenge.id,
          fake.lastCode!.substring(2),
          null,
        ),
        _fault(AuthDataFault.flowExpired),
      );
      expect(fake.calls.length, before);
      expect(fake.accountCount, 1);
    });

    test('a restart loses the held password, so verify is refused', () async {
      final fake = _fake();
      final first = _client(fake);
      final challenge = await first.sendEmailRegistrationCode(
        _email,
        false,
        null,
      );
      await first.saveEmailDraft('emailer', _strong, null);
      // The process dies: a new client has no draft and no registration email.
      final second = _client(fake);
      expect(await second.resumeRegistration(), isNull);
      await expectLater(
        second.verifyRegistration(
          challenge.id,
          fake.lastCode!.substring(2),
          null,
        ),
        _fault(AuthDataFault.invalidCode),
        reason: 'the new client knows no prefix for this challenge either',
      );
    });

    test('a resend is a new attempt and re-saves the draft for it', () async {
      final fake = _fake();
      final client = _client(fake);
      final first = await client.sendEmailRegistrationCode(_email, false, null);
      await client.saveEmailDraft('emailer', _strong, null);
      final firstCode = fake.lastCode!.substring(2);
      fake.advance(const Duration(seconds: 61));
      final second = await client.resendEmailRegistrationCode(
        _email,
        false,
        null,
      );
      expect(second.id, isNot(first.id));
      expect(
        fake.callsTo('general/player-registration/SaveUserName'),
        hasLength(2),
      );
      expect(
        fake.callsTo('general/player-registration/SavePassword'),
        hasLength(2),
      );
      final ids = fake
          .callsTo('general/player-registration/SendCode')
          .map((c) => c.body['requestId'])
          .toSet();
      expect(ids, hasLength(2), reason: 'a deliberate resend has a new id');
      await expectLater(
        client.verifyRegistration(first.id, firstCode, null),
        _fault(AuthDataFault.invalidCode),
      );
      await client.verifyRegistration(
        second.id,
        fake.lastCode!.substring(2),
        null,
      );
      expect(fake.signedIn, isTrue);
      expect(fake.accountByUserName('emailer'), isNotNull);
    });

    test('a resend with no draft yet does not invent one', () async {
      final fake = _fake();
      final client = _client(fake);
      await client.sendEmailRegistrationCode(_email, false, null);
      fake.advance(const Duration(seconds: 61));
      await client.resendEmailRegistrationCode(_email, false, null);
      expect(fake.callsTo('general/player-registration/SaveUserName'), isEmpty);
      expect(fake.callsTo('general/player-registration/SavePassword'), isEmpty);
    });

    test('an expired code is never sent', () async {
      final fake = _fake();
      final client = _client(fake);
      final challenge = await client.sendEmailRegistrationCode(
        _email,
        false,
        null,
      );
      await client.saveEmailDraft('emailer', _strong, null);
      fake.advance(const Duration(seconds: 301));
      await expectLater(
        client.verifyRegistration(
          challenge.id,
          fake.lastCode!.substring(2),
          null,
        ),
        _fault(AuthDataFault.codeExpired),
      );
      expect(fake.callsTo('general/player-registration/VerifyCode'), isEmpty);
    });

    test(
      'a taken username and a weak password map, and keep no draft',
      () async {
        final fake = _fake();
        final client = _client(fake);
        final challenge = await client.sendEmailRegistrationCode(
          _email,
          false,
          null,
        );
        await expectLater(
          client.saveEmailDraft('ali', _strong, null),
          _fault(AuthDataFault.usernameTaken),
        );
        await expectLater(
          client.saveEmailDraft('emailer', 'weak', null),
          _fault(AuthDataFault.passwordRule),
        );
        // Neither call kept a password, so verify is still refused.
        await expectLater(
          client.verifyRegistration(
            challenge.id,
            fake.lastCode!.substring(2),
            null,
          ),
          _fault(AuthDataFault.flowExpired),
        );
      },
    );

    test('a registered email is refused at the send', () async {
      final fake = _fake();
      await expectLater(
        _client(fake).sendEmailRegistrationCode('ali@example.com', false, null),
        _fault(AuthDataFault.contactRegistered),
      );
    });

    test(
      'a verified code with a failing sign-in keeps the password for a retry',
      () async {
        final fake = _fake();
        final flaky = _FlakyLogin(fake);
        final client = UsersApiClient(
          base: Uri.parse('https://player.test/api/persons'),
          origin: _origin,
          transport: flaky,
          clock: () => fake.now,
        );
        final challenge = await client.sendEmailRegistrationCode(
          _email,
          false,
          null,
        );
        await client.saveEmailDraft('emailer', _strong, null);
        final code = fake.lastCode!.substring(2);
        flaky.failNextLogin = true;
        await expectLater(
          client.verifyRegistration(challenge.id, code, null),
          _fault(AuthDataFault.loginAfterRegister),
        );
        // The account exists, the player is not signed in, and the held
        // password is still there for one retry.
        expect(fake.accountCount, 2);
        expect(fake.signedIn, isFalse);
        await client.verifyRegistration(challenge.id, code, null);
        expect(fake.signedIn, isTrue);
        // The failed attempt never reached the fake; one sign-in did.
        expect(fake.callsTo('general/auth/PlayerLogin'), hasLength(1));
        // After the successful sign-in the password is gone.
        await client
            .verifyRegistration(challenge.id, code, null)
            .then<void>((_) {}, onError: (Object _) {});
        expect(fake.callsTo('general/auth/PlayerLogin'), hasLength(1));
      },
    );

    test('logout drops the held password', () async {
      final fake = _fake();
      final client = _client(fake);
      final challenge = await client.sendEmailRegistrationCode(
        _email,
        false,
        null,
      );
      await client.saveEmailDraft('emailer', _strong, null);
      await client.logout();
      // The server may accept a repeated code check, but with the password
      // gone nothing can sign in.
      await client
          .verifyRegistration(challenge.id, fake.lastCode!.substring(2), null)
          .then<void>((_) {}, onError: (Object _) {});
      expect(fake.signedIn, isFalse);
      expect(fake.callsTo('general/auth/PlayerLogin'), isEmpty);
    });
  });

  group('email code sign-in', () {
    test('PlayerLogin method 2 with the email, no password', () async {
      final fake = _fake();
      final client = _client(fake);
      await client.resolveEmail('ali@example.com', null);
      final challenge = await client.sendLoginCode(
        'ali@example.com',
        true,
        null,
      );
      await client.verifyLoginCode(
        challenge.id,
        fake.lastCode!.substring(2),
        null,
      );
      expect(fake.signedIn, isTrue);
      final login = fake.callsTo('general/auth/PlayerLogin').single.body;
      expect(login['method'], 2);
      expect(login.containsKey('password'), isFalse);
      expect(fake.sentCodes.single.contact, 'ali@example.com');
    });
  });

  group('email forgot password', () {
    test('send, verify, new password opens the session once', () async {
      final fake = _fake();
      final client = _client(fake);
      final challenge = await client.sendResetCode(
        'ali@example.com',
        false,
        null,
      );
      expect(challenge.destination, 'a***@example.com');
      await client.verifyResetCode(
        challenge.id,
        fake.lastCode!.substring(2),
        null,
      );
      await client.createPassword('Brandnew1!x', null);
      expect(fake.signedIn, isTrue);
      expect(fake.accountByUserName('ali')!.password, 'Brandnew1!x');
      expect(_passwordCalls(fake), ['general/auth/ResetPlayerPassword']);
    });
  });
}

/// Fails the next `PlayerLogin` like a dropped connection, then behaves.
final class _FlakyLogin implements JsonHttpTransport {
  _FlakyLogin(this.inner);
  final UsersBackendFake inner;
  bool failNextLogin = false;

  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) {
    if (failNextLogin && uri.path.endsWith('general/auth/PlayerLogin')) {
      failNextLogin = false;
      return Future.value(
        const JsonHttpResponse(
          status: 503,
          body: '{"status":503,"errorCode":"AUTH_DEPENDENCY_UNAVAILABLE"}',
        ),
      );
    }
    return inner.send(
      uri: uri,
      method: method,
      headers: headers,
      body: body,
      timeout: timeout,
      attachAbort: attachAbort,
    );
  }
}
