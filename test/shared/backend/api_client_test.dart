import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/backend/api_client.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

final class _Transport implements JsonHttpTransport {
  _Transport(this.answer);
  final Future<JsonHttpResponse> Function(Uri uri, Map<String, String> headers)
  answer;
  int calls = 0;

  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) {
    calls++;
    return answer(uri, headers);
  }
}

JsonHttpResponse _reply(int status, String body, {String? etag}) =>
    JsonHttpResponse(status: status, body: body, headers: {'etag': ?etag});

void main() {
  test('root drops /api/persons and keeps a server prefix', () {
    expect(
      ApiClient.rootOf('http://127.0.0.1:8998/api/persons').toString(),
      'http://127.0.0.1:8998',
    );
    expect(
      ApiClient.rootOf('https://x.test/hub/api/persons').toString(),
      'https://x.test/hub',
    );
  });

  test('sends player headers and If-None-Match, keeps 304', () async {
    Map<String, String>? seen;
    Uri? asked;
    final client = ApiClient(
      transport: _Transport((uri, headers) async {
        asked = uri;
        seen = headers;
        return _reply(304, '', etag: '"hl-1.2"');
      }),
      root: Uri.parse('https://x.test'),
      origin: 'https://player.test',
    );
    final response = await client.get(
      '/api/apps/player/home-layout/Get?page=home',
      etag: '"hl-1.2"',
    );
    expect(
      asked.toString(),
      'https://x.test/api/apps/player/home-layout/Get?page=home',
    );
    expect(seen?['x-player-auth'], '1');
    expect(seen?['origin'], 'https://player.test');
    expect(seen?['if-none-match'], '"hl-1.2"');
    expect(response.notModified, isTrue);
  });

  test('identical GETs in flight share one request', () async {
    final gate = Completer<JsonHttpResponse>();
    final transport = _Transport((_, _) => gate.future);
    final client = ApiClient(
      transport: transport,
      root: Uri.parse('https://x.test'),
    );
    final a = client.get('/api/a');
    final b = client.get('/api/a');
    gate.complete(_reply(200, '{"status":200,"data":1}'));
    expect((await a).data, 1);
    expect((await b).data, 1);
    expect(transport.calls, 1);
  });

  test('maps gateway text, empty 404, business codes and auth outage', () {
    AppFailure failure(int status, String body) {
      try {
        ApiClient.decode(_reply(status, body));
      } on AppFailure catch (error) {
        return error;
      }
      fail('expected a failure');
    }

    expect(
      failure(502, 'The service is not running. TraceId: a'),
      isA<ServerFailure>(),
    );
    expect(failure(200, '<html>login to wifi</html>'), isA<ServerFailure>());
    expect(failure(404, ''), isA<VersionUnsupportedFailure>());
    expect(
      failure(401, '{"errorCode":"SESSION_INVALID"}'),
      isA<UnauthorizedFailure>(),
    );
    expect(
      failure(403, '{"errorCode":"FORBIDDEN_ROLE"}'),
      isA<ForbiddenFailure>(),
    );
    expect(
      failure(404, '{"errorCode":"HOME_SECTION_MISSING"}'),
      isA<BusinessFailure>().having(
        (f) => f.code,
        'code',
        'HOME_SECTION_MISSING',
      ),
    );
    expect(
      failure(503, '{"errorCode":"AUTH_UNAVAILABLE"}'),
      isA<ServerFailure>(),
    );
    expect(
      failure(503, '{"errorCode":"STREAK_CLAIM_UNCONFIRMED"}'),
      isA<BusinessFailure>(),
    );
  });

  test('a file URL only comes from a GUID', () {
    final client = ApiClient(
      transport: _Transport((_, _) async => _reply(200, '{}')),
      root: Uri.parse('https://x.test'),
    );
    const guid = '3f2504e0-4f89-11d3-9a0c-0305e82c3301';
    expect(
      client.fileUrl(guid).toString(),
      'https://x.test/api/file-management/general/Thumbnail/$guid',
    );
    expect(client.fileUrl('https://evil.test/a.png'), isNull);
    expect(client.fileUrl('../x'), isNull);
    expect(client.fileUrl('00000000-0000-0000-0000-000000000000'), isNull);
    expect(client.fileUrl(null), isNull);
  });
}
