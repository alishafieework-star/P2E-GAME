import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

class _LiveHttp extends HttpOverrides {}

void main() {
  setUpAll(() => HttpOverrides.global = _LiveHttp());

  test(
    'a 401 on an outdated token is sent once more, without signing out',
    () async {
      final store = MemorySessionCookieStore();
      await store.writeAll({
        '127.0.0.1': {'AuthToken': 'old'},
      });
      var signedOut = 0;
      final transport = IoJsonTransport(
        cookies: store,
        onUnauthorized: () => signedOut++,
      );
      addTearDown(transport.close);
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(server.close);
      final seen = <String?>[];
      final firstArrived = Completer<void>();
      final release = Completer<void>();
      server.listen((request) async {
        final cookie = request.headers.value(HttpHeaders.cookieHeader);
        seen.add(cookie);
        final path = request.uri.path;
        if (path == '/rotate') {
          request.response.headers.add('set-cookie', 'AuthToken=new; Path=/');
          request.response.write('{}');
        } else if (cookie!.contains('AuthToken=old')) {
          firstArrived.complete();
          await release.future;
          request.response.statusCode = 401;
          request.response.write('{"errorCode":"SESSION_INVALID"}');
        } else {
          request.response.write('{}');
        }
        await request.response.close();
      });
      final base = 'http://127.0.0.1:${server.port}';
      final slow = transport.send(
        uri: Uri.parse('$base/slow'),
        method: JsonMethod.get,
      );
      await firstArrived.future;
      await transport.send(
        uri: Uri.parse('$base/rotate'),
        method: JsonMethod.get,
      );
      release.complete();
      final response = await slow;
      expect(response.status, 200);
      expect(signedOut, 0);
      expect(seen.where((c) => c!.contains('AuthToken=new')), hasLength(1));
    },
  );

  test('a 401 on the current token still ends the session', () async {
    final store = MemorySessionCookieStore();
    await store.writeAll({
      '127.0.0.1': {'AuthToken': 'only'},
    });
    var signedOut = 0;
    final transport = IoJsonTransport(
      cookies: store,
      onUnauthorized: () => signedOut++,
    );
    addTearDown(transport.close);
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(server.close);
    var hits = 0;
    server.listen((request) async {
      hits++;
      request.response.statusCode = 401;
      request.response.write('{"errorCode":"SESSION_INVALID"}');
      await request.response.close();
    });
    final response = await transport.send(
      uri: Uri.parse('http://127.0.0.1:${server.port}/x'),
      method: JsonMethod.get,
    );
    expect(response.status, 401);
    expect(hits, 1);
    expect(signedOut, 1);
  });
}
