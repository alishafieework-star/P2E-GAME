// Development-only host tool (D-037–D-042: removable, no runtime, pubspec or CI reference).
//
// Drives the app's real UsersApiClient + IoJsonTransport (the same code the app runs)
// against the local backend through dev_tools/auth_gateway_proxy. Steps that need no
// OTP: identifier resolution for each kind, a wrong-password sign-in, Me without a
// session. Prints the outcome of each step, never passwords, codes or cookie values.
//
// Usage: dart run dev_tools/auth_api_probe/smoke.dart [http://127.0.0.1:8998]
// ignore_for_file: implementation_imports
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/features/auth/src/data/remote/users_api_client.dart';
import 'package:mygame_p2e/features/auth/src/data/sources.dart';

Future<void> main(List<String> args) async {
  final host = args.isEmpty ? 'http://127.0.0.1:8998' : args.first;
  final transport = IoJsonTransport(cookies: MemorySessionCookieStore());
  final client = UsersApiClient(
    base: Uri.parse('$host/api/persons'),
    origin: Uri.parse(host).origin,
    transport: transport,
  );

  Future<void> step(String name, Future<Object?> Function() run) async {
    try {
      final result = await run();
      print('PASS  $name -> $result');
    } on AuthDataException catch (error) {
      print(
        'FAULT $name -> ${error.fault.name}'
        '${error.retryAfter == null ? '' : ' retryAfter=${error.retryAfter}'}',
      );
    } on Object catch (error) {
      print('ERROR $name -> $error');
    }
  }

  await step('Me without session (expect null)', client.verifiedPlayerId);
  await step('Resolve phone +989120000001', () async {
    final status = await client.resolvePhone('+989120000001', null);
    return 'status=${status.status.name} exists=${client.identifierExists} '
        'canUseOtp=${client.canUseOtp} wire=${client.wireIdentifier}';
  });
  await step('Resolve email nobody@example.invalid', () async {
    final status = await client.resolveEmail('nobody@example.invalid', null);
    return 'registered=${status.registered} canUseCode=${status.canUseCode}';
  });
  await step(
    'Sign in unknown username, wrong password (expect invalidCredentials)',
    () => client.signIn('nobody123', 'Wrong#Pass123', false, null),
  );
  transport.close();
}
