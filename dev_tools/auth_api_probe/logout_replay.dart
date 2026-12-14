// Development-only host tool (removable, no runtime or CI reference).
//
// Security check: after Logout, a copy of the old session cookie must be refused.
// Usage: dart run dev_tools/auth_api_probe/logout_replay.dart <identifier> <password>
// ignore_for_file: implementation_imports, avoid_print
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/features/auth/src/data/remote/users_api_client.dart';

Future<void> main(List<String> args) async {
  const host = 'http://127.0.0.1:8998';
  UsersApiClient client(IoJsonTransport transport) => UsersApiClient(
    base: Uri.parse('$host/api/persons'),
    origin: host,
    transport: transport,
  );
  final store = MemorySessionCookieStore();
  final live = IoJsonTransport(cookies: store);
  final first = client(live);
  await first.signIn(args[0], args[1], true, null);
  print('signed in: playerId=${await first.verifiedPlayerId()}');
  // Keep a copy of the cookies, as a thief of the device storage would.
  final stolen = MemorySessionCookieStore();
  await stolen.writeAll(await store.readAll());
  final before = IoJsonTransport(cookies: stolen);
  print(
    'copy before logout: playerId=${await client(before).verifiedPlayerId()}',
  );
  final copy = MemorySessionCookieStore();
  await copy.writeAll(await store.readAll());
  await first.logout();
  print(
    'local store after logout is empty: ${(await store.readAll()).isEmpty}',
  );
  final after = IoJsonTransport(cookies: copy);
  print(
    'copy after logout: playerId=${await client(after).verifiedPlayerId()}',
  );
  live.close();
  before.close();
  after.close();
}
