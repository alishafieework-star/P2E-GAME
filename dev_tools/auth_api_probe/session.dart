// Development-only host tool (D-037–D-042: removable, no runtime, pubspec or CI reference).
//
// One long-lived auth session that drives the app's real UsersApiClient + IoJsonTransport
// (cookies stay in memory, exactly as in the app) step by step, so an OTP that arrives on a
// real phone can be typed in between steps. Commands are read from a text file, one per
// line, appended while the session runs. Passwords and codes are never printed.
//
// Usage: dart run dev_tools/auth_api_probe/session.dart <commands file> [http://127.0.0.1:8998]
//
// Commands:
//   me | username | logout
//   resolve-phone <+98...>     resolve-email <email>
//   send-phone <+98...>        (registration code for a new number, login code otherwise)
//   verify <digits>            (code of the last challenge: registration or login)
//   check <username>           complete <username> <password>
//   signin <identifier> <password>
//   send-login <identifier>
//   send-reset <identifier>    verify-reset <digits>    new-password <password>
//   email-send <email>         email-draft <username> <password>
//   quit
// ignore_for_file: implementation_imports
import 'dart:async';
import 'dart:io';

import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/features/auth/src/data/remote/users_api_client.dart';
import 'package:mygame_p2e/features/auth/src/data/sources.dart';

Future<void> main(List<String> args) async {
  final commands = File(args.first);
  final host = args.length > 1 ? args[1] : 'http://127.0.0.1:8998';
  final transport = IoJsonTransport(cookies: MemorySessionCookieStore());
  final client = UsersApiClient(
    base: Uri.parse('$host/api/persons'),
    origin: Uri.parse(host).origin,
    transport: transport,
  );
  String? challenge;
  var done = 0;
  print('session ready on $host, reading ${commands.path}');

  String show(OtpChallengeDto c) =>
      'challenge prefix=${c.prefix} digits=${c.length} '
      'resendAfter=${c.resendSeconds}s expires=${c.expires.toIso8601String()} '
      'to=${c.destination}';

  Future<Object?> run(List<String> p) async {
    switch (p.first) {
      case 'me':
        return 'playerId=${await client.verifiedPlayerId()}';
      case 'username':
        return 'userName=${await client.playerUserName(null)}';
      case 'logout':
        await client.logout();
        return 'logged out';
      case 'resolve-phone':
        final s = await client.resolvePhone(p[1], null);
        return 'status=${s.status.name} exists=${client.identifierExists} '
            'canUseOtp=${client.canUseOtp} wire=${client.wireIdentifier}';
      case 'resolve-email':
        final s = await client.resolveEmail(p[1], null);
        return 'registered=${s.registered} canUseCode=${s.canUseCode}';
      case 'send-phone':
        final c = await client.sendPhoneCode(p[1], true, null);
        challenge = c.id;
        return show(c);
      case 'verify':
        await client.verifyLoginCode(challenge!, p[1], null);
        return 'code accepted';
      case 'check':
        final r = await client.checkUsername(p[1], null);
        return 'available=${r.available} suggestions=${r.suggestions}';
      case 'complete':
        await client.completeRegistration({
          'username': p[1],
          'password': p[2],
          'remember': true,
        }, null);
        return 'registered and signed in';
      case 'signin':
        await client.signIn(p[1], p[2], true, null);
        return 'signed in';
      case 'send-login':
        final c = await client.sendLoginCode(p[1], true, null);
        challenge = c.id;
        return show(c);
      case 'send-reset':
        final c = await client.sendResetCode(p[1], true, null);
        challenge = c.id;
        return show(c);
      case 'verify-reset':
        await client.verifyResetCode(challenge!, p[1], null);
        return 'reset ticket received';
      case 'new-password':
        await client.createPassword(p[1], null);
        return 'password set, session opened';
      case 'email-send':
        final c = await client.sendEmailRegistrationCode(p[1], true, null);
        challenge = c.id;
        return show(c);
      case 'email-draft':
        await client.saveEmailDraft(p[1], p[2], null);
        return 'draft saved';
      default:
        return 'unknown command';
    }
  }

  while (true) {
    final lines = commands.existsSync()
        ? commands.readAsLinesSync().where((l) => l.trim().isNotEmpty).toList()
        : const <String>[];
    while (done < lines.length) {
      final parts = lines[done++].trim().split(RegExp(r'\s+'));
      if (parts.first == 'quit') {
        transport.close();
        print('bye');
        exit(0);
      }
      final label = parts.first; // arguments may hold a password or code
      final stamp = DateTime.now().toIso8601String().substring(11, 19);
      try {
        print('$stamp PASS  $label -> ${await run(parts)}');
      } on AuthDataException catch (e) {
        print(
          '$stamp FAULT $label -> ${e.fault.name}'
          '${e.retryAfter == null ? '' : ' retryAfter=${e.retryAfter}'}',
        );
      } on Object catch (e) {
        print('$stamp ERROR $label -> $e');
      }
    }
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
}
