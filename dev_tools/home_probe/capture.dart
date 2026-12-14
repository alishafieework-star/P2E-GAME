// Development-only host tool (D-037–D-042: removable, no runtime, pubspec or CI
// reference).
//
// Signs in with the app's real UsersApiClient + IoJsonTransport and records the
// real responses of every read the Welcome and Home screens need, for test
// fixtures (docs/api/home/fixtures). Personal fields are masked. Passwords and
// cookies are never printed or written.
//
// Usage: HOME_PROBE_ID=<username> HOME_PROBE_PASSWORD=<password> \
//   dart run dev_tools/home_probe/capture.dart [http://127.0.0.1:8998]
// ignore_for_file: implementation_imports
import 'dart:convert';
import 'dart:io';

import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/features/auth/src/data/remote/users_api_client.dart';
import 'package:mygame_p2e/features/auth/src/data/sources.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

const _outDir = 'docs/api/home/fixtures';

/// Keys whose values identify a person.
final _personal = RegExp(
  r'(mobile|email|username|fullname|firstname|lastname|family|nationalcode|'
  r'displayname|invitecode|birth|ownerid|idplayer)',
  caseSensitive: false,
);

Object? _mask(Object? value, [String key = '']) {
  if (value is Map) {
    return {
      for (final entry in value.entries)
        entry.key: _mask(entry.value, '${entry.key}'),
    };
  }
  if (value is List) return [for (final item in value) _mask(item, key)];
  if (_personal.hasMatch(key)) {
    if (value is String && value.isNotEmpty) return 'masked';
    if (value is int && value != 0) return 1;
  }
  return value;
}

Future<void> main(List<String> args) async {
  final host = args.isEmpty ? 'http://127.0.0.1:8998' : args.first;
  final id = Platform.environment['HOME_PROBE_ID'];
  final password = Platform.environment['HOME_PROBE_PASSWORD'];
  if (id == null || password == null) {
    stderr.writeln('set HOME_PROBE_ID and HOME_PROBE_PASSWORD');
    exit(64);
  }
  final transport = IoJsonTransport(cookies: MemorySessionCookieStore());
  final client = UsersApiClient(
    base: Uri.parse('$host/api/persons'),
    origin: Uri.parse(host).origin,
    transport: transport,
  );
  try {
    await client.signIn(id, password, true, null);
  } on AuthDataException catch (error) {
    stderr.writeln('sign-in failed: ${error.fault.name}');
    exit(1);
  }
  stdout.writeln('signed in');
  final avatar = int.tryParse(Platform.environment['HOME_PROBE_AVATAR'] ?? '');
  if (avatar != null) {
    final answer = await transport.send(
      uri: Uri.parse('$host/api/persons/player/profile/SelectAvatar'),
      method: JsonMethod.post,
      headers: {'x-player-auth': '1', 'origin': Uri.parse(host).origin},
      body: {'id': avatar},
    );
    stdout.writeln('avatar $avatar -> ${answer.status}');
    await client.logout();
    transport.close();
    exit(answer.status == 200 ? 0 : 1);
  }
  Directory(_outDir).createSync(recursive: true);

  Future<Map<String, Object?>?> read(
    String name,
    String path, {
    Map<String, String> headers = const {},
  }) async {
    final response = await transport.send(
      uri: Uri.parse('$host$path'),
      method: JsonMethod.get,
      headers: {
        'accept': 'application/json',
        'x-player-auth': '1',
        'origin': Uri.parse(host).origin,
        ...headers,
      },
      timeout: const Duration(seconds: 30),
    );
    Object? body;
    try {
      body = response.body.isEmpty ? null : jsonDecode(response.body);
    } on FormatException {
      body = {'nonJsonBytes': response.body.length};
    }
    final text = const JsonEncoder.withIndent('  ').convert({
      'request': path,
      'status': response.status,
      'etag': ?response.header('etag'),
      'body': _mask(body),
    });
    File('$_outDir/$name.json').writeAsStringSync('$text\n');
    stdout.writeln('$name -> ${response.status} (${response.body.length} B)');
    return body is Map<String, Object?> ? body : null;
  }

  final layout = await read('layout', '/api/apps/player/home-layout/Get');
  final data = layout?['data'];
  if (data is Map) {
    final sections = data['sections'];
    stdout.writeln('layout version ${data['version']}');
    if (sections is List) {
      for (final section in sections.whereType<Map<String, Object?>>()) {
        stdout.writeln(
          '  ${section['key']} ${section['source']} '
          '${section['layout'] ?? ''} ${section['card'] ?? ''}',
        );
        final request = section['request'];
        if (request is String && request.startsWith('/api/')) {
          await read('section-${section['source']}-${section['key']}', request);
        }
      }
    }
  }
  await read('wallet-summary', '/api/wallet/player/wallet/My/Summary');
  await read('profile-mine', '/api/persons/player/profile/Mine');
  await read('profile-avatars', '/api/persons/player/profile/Avatars');
  await read('inbox-unread', '/api/notification/player/inbox/Unread');
  await read(
    'inbox-list',
    '/api/notification/player/inbox/List?page=1&pageSize=20',
  );
  await read(
    'notice-latest',
    '/api/notification/player/notice-prefs/Latest?afterId=0',
  );
  await read(
    'reward-history',
    '/api/missions/player/mission-reward/History?category=2',
  );
  await client.logout();
  stdout.writeln('logged out');
  transport.close();
  exit(0);
}
