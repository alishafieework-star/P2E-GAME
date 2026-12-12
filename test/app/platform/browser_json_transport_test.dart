import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mygame_p2e/app/platform/browser_json_transport.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

final _uri = Uri.parse('https://player.test/api/persons/general/auth/Me');

BrowserJsonTransport _transport(
  Future<http.Response> Function(http.Request) handler, {
  void Function()? onUnauthorized,
}) => BrowserJsonTransport(
  client: MockClient(handler),
  onUnauthorized: onUnauthorized,
);

void main() {
  test(
    'never forwards Origin or Cookie and adds no token of its own',
    () async {
      late http.Request seen;
      final transport = _transport((request) async {
        seen = request;
        return http.Response('{"status":200}', 200);
      });
      await transport.send(
        uri: _uri,
        method: JsonMethod.post,
        headers: {
          'Origin': 'https://player.test',
          'cookie': 'AuthToken=secret',
          'X-Player-Auth': '1',
        },
        body: {'a': 1},
      );
      expect(
        seen.headers.keys.map((k) => k.toLowerCase()),
        isNot(contains('origin')),
      );
      expect(
        seen.headers.keys.map((k) => k.toLowerCase()),
        isNot(contains('cookie')),
      );
      expect(seen.headers['X-Player-Auth'], '1');
      expect(seen.headers['content-type'], startsWith('application/json'));
      expect(seen.body, '{"a":1}');
      expect(seen.method, 'POST');
    },
  );

  test('a SESSION_INVALID 401 ends the session; other 401s do not', () async {
    var ended = 0;
    var body = '{"status":401,"errorCode":"SESSION_INVALID"}';
    final transport = _transport(
      (_) async => http.Response(body, 401),
      onUnauthorized: () => ended++,
    );
    final before = transport.sessionRevision;
    final response = await transport.send(uri: _uri, method: JsonMethod.get);
    expect(response.status, 401);
    expect(ended, 1);
    expect(transport.sessionRevision, greaterThan(before));
    for (final other in [
      '{"status":401,"errorCode":"AUTH_ERROR"}',
      '{"status":401,"errorCode":"INVALID_CREDENTIALS"}',
      '',
      'not json',
    ]) {
      body = other;
      await transport.send(uri: _uri, method: JsonMethod.get);
    }
    expect(ended, 1);
  });

  test('exposes only the allow-listed response headers', () async {
    final transport = _transport(
      (_) async => http.Response(
        '{}',
        200,
        headers: {'etag': '"1"', 'retry-after': '5', 'set-cookie': 'x=y'},
      ),
    );
    final response = await transport.send(uri: _uri, method: JsonMethod.get);
    expect(response.header('etag'), '"1"');
    expect(response.header('retry-after'), '5');
    expect(response.header('set-cookie'), isNull);
  });

  test('network failure is offline and a slow server times out', () async {
    final offline = _transport((_) async => throw http.ClientException('x'));
    await expectLater(
      offline.send(uri: _uri, method: JsonMethod.get),
      throwsA(isA<OfflineFailure>()),
    );
    final slow = _transport((_) => Completer<http.Response>().future);
    await expectLater(
      slow.send(
        uri: _uri,
        method: JsonMethod.get,
        timeout: const Duration(milliseconds: 20),
      ),
      throwsA(isA<TimeoutFailure>()),
    );
  });

  test('clearSession fences work that started before it', () async {
    final gate = Completer<http.Response>();
    final transport = _transport((_) => gate.future);
    final pending = transport.send(uri: _uri, method: JsonMethod.get);
    await transport.clearSession();
    gate.complete(http.Response('{"status":200}', 200));
    await expectLater(pending, throwsA(isA<UnauthorizedFailure>()));
  });

  test('after close nothing is sent', () async {
    var calls = 0;
    final transport = _transport((_) async {
      calls++;
      return http.Response('{}', 200);
    });
    transport.close();
    await expectLater(
      transport.send(uri: _uri, method: JsonMethod.get),
      throwsA(isA<UnauthorizedFailure>()),
    );
    expect(calls, 0);
  });
}
