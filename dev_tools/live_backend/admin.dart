// Development-only host tool (D-037–D-042: removable, no runtime, pubspec or CI
// reference). Local hub only.
//
// One admin session that runs a list of requests against the local backend, so a
// live test can set the content it needs (layout, banners, players) and restore
// it afterwards. The admin password comes from the environment and is never
// printed or written; cookies stay in memory.
//
// Usage: HUB_ADMIN_PASSWORD=<password> dart run dev_tools/live_backend/admin.dart \
//   <steps.json> [http://127.0.0.1:4011] [user=HubSuperAdmin]
//
// steps.json: [{"method":"GET|POST","path":"/api/...","body":{...},"show":true}]
// ignore_for_file: implementation_imports
import 'dart:convert';
import 'dart:io';

import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

Future<void> main(List<String> args) async {
  final password = Platform.environment['HUB_ADMIN_PASSWORD'];
  if (args.isEmpty || password == null) {
    stderr.writeln('usage: admin.dart <steps.json> [host] [user]');
    exit(64);
  }
  final host = args.length > 1 ? args[1] : 'http://127.0.0.1:4011';
  final user = args.length > 2 ? args[2] : 'HubSuperAdmin';
  final steps = (jsonDecode(File(args[0]).readAsStringSync()) as List)
      .cast<Map<String, Object?>>();
  final transport = IoJsonTransport(cookies: MemorySessionCookieStore());

  Future<JsonHttpResponse> send(String method, String path, Object? body) =>
      transport.send(
        uri: Uri.parse('$host$path'),
        method: method == 'POST' ? JsonMethod.post : JsonMethod.get,
        headers: {
          'accept': 'application/json',
          'origin': Uri.parse(host).origin,
          'x-player-auth': '1',
        },
        body: body,
        timeout: const Duration(seconds: 60),
      );

  final login = await send('POST', '/api/persons/general/auth/AdminLogin', {
    'userName': user,
    'password': password,
    'remember': false,
  });
  if (login.status != 200) {
    stderr.writeln('admin sign-in failed: ${login.status} ${login.body}');
    exit(1);
  }
  stdout.writeln('admin signed in');
  var failed = 0;
  for (final step in steps) {
    final method = step['method'] as String? ?? 'GET';
    final path = step['path']! as String;
    final response = await send(method, path, step['body']);
    stdout.writeln('$method $path -> ${response.status}');
    if (response.status != 200) failed++;
    if (step['show'] == true || response.status != 200) {
      stdout.writeln(response.body);
    }
  }
  await send('POST', '/api/persons/general/auth/Logout', <String, Object?>{});
  transport.close();
  exit(failed == 0 ? 0 : 1);
}
