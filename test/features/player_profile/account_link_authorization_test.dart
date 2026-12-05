import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/missions/src/data/linked_authorization_fixture.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

final class _LiveHttp extends HttpOverrides {}

HttpClient _http() =>
    HttpOverrides.runWithHttpOverrides(HttpClient.new, _LiveHttp());

class _Session implements AccountLinkBrowserSession {
  final done = Completer<void>();
  @override
  bool get isClosed => done.isCompleted;
  @override
  Future<void> get closed => done.future;
  @override
  Future<void> close() async {
    if (!done.isCompleted) done.complete();
  }
}

class _Browser implements AccountLinkBrowser {
  _Browser(this.visit);
  final Future<void> Function(Uri, _Session) visit;
  int opens = 0;
  _Session? session;
  @override
  Future<AccountLinkBrowserSession> open(Uri url) async {
    opens++;
    session = _Session();
    await visit(url, session!);
    return session!;
  }
}

class _Transport implements JsonHttpTransport {
  _Transport(this.delegate);
  final JsonHttpTransport delegate;
  String? loseOnce;
  String? mismatchOnce;
  final bodies = <String, List<Object?>>{};
  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) async {
    bodies.putIfAbsent(uri.path, () => []).add(body);
    final result = await delegate.send(
      uri: uri,
      method: method,
      headers: headers,
      body: body,
      timeout: timeout,
      attachAbort: attachAbort,
    );
    if (uri.path.endsWith('/$loseOnce')) {
      loseOnce = null;
      return const JsonHttpResponse(status: 503, body: '{}');
    }
    if (uri.path.endsWith('/$mismatchOnce')) {
      mismatchOnce = null;
      final data = jsonDecode(result.body) as Map;
      data['provider'] = 'other';
      return JsonHttpResponse(status: 200, body: jsonEncode(data));
    }
    return result;
  }
}

Future<
  ({
    Uri base,
    _Transport transport,
    HttpAccountMenuGateway gateway,
    HttpServer server,
  })
>
_server() async {
  DevOtpApi.debugReset();
  DevMissionsApi.debugReset();
  final server = await bindDevApiServer(
    loadAsset: (_) async => null,
    mediaBase: 'http://127.0.0.1:8788',
    port: 0,
  );
  addTearDown(() => server.close(force: true));
  final base = Uri.parse('http://127.0.0.1:${server.port}/');
  final io = IoJsonTransport(
    cookies: MemorySessionCookieStore(),
    client: _http(),
  );
  addTearDown(io.close);
  final login = await io.send(
    uri: base.resolve('auth/phone/password'),
    method: JsonMethod.post,
    body: {'phone': '+989120001111', 'password': DevOtpApi.phonePassword},
  );
  expect(login.status, 200);
  final transport = _Transport(io);
  return (
    base: base,
    transport: transport,
    gateway: HttpAccountMenuGateway(transport, base),
    server: server,
  );
}

Future<({int status, String body, Map<String, String> fields})> _page(
  Uri url, {
  Map<String, String>? fields,
}) async {
  final http = _http();
  try {
    final request = await http.openUrl(fields == null ? 'GET' : 'POST', url);
    // Deliberately separate unauthenticated browser client: no app cookies/header.
    if (fields != null) {
      request.headers.contentType = ContentType(
        'application',
        'x-www-form-urlencoded',
      );
      request.write(Uri(queryParameters: fields).query);
    }
    final response = await request.close();
    final body = await utf8.decoder.bind(response).join();
    final hidden = {
      for (final m in RegExp(
        'name="(ticket|state)" value="([a-f0-9]+)"',
      ).allMatches(body))
        m[1]!: m[2]!,
    };
    return (status: response.statusCode, body: body, fields: hidden);
  } finally {
    http.close(force: true);
  }
}

Future<void> _approve(Uri url) async {
  final page = await _page(url);
  expectSync(page.status, 200);
  expectSync(page.body, contains('Development connection test'));
  expectSync(page.body, isNot(contains('type="password"')));
  final response = await _page(
    url.replace(queryParameters: {'op': url.queryParameters['op']!}),
    fields: {...page.fields, 'decision': 'approve'},
  );
  expectSync(response.status, 200);
}

void main() {
  test('expired consent and explicit browser refusal never connect', () async {
    final h = await _server();
    final refusing = _Browser((url, _) async {
      final page = await _page(url);
      await _page(
        url.replace(queryParameters: {'op': url.queryParameters['op']!}),
        fields: {...page.fields, 'decision': 'cancel'},
      );
    });
    final adapter = HttpDevAccountLinkAuthorization(
      transport: h.transport,
      base: h.base,
      browser: refusing,
      current: () => true,
      delay: (_) async {},
    );
    addTearDown(adapter.dispose);
    await expectLater(
      adapter.authorize('steam'),
      throwsA(isA<AccountLinkCancelled>()),
    );
    final expiryBrowser = _Browser((url, _) async {
      final page = await _page(url);
      DevLinkedAuthorization.clock = () =>
          DateTime.now().add(const Duration(minutes: 4));
      expectSync(
        (await _page(
          url.replace(queryParameters: {'op': url.queryParameters['op']!}),
          fields: {...page.fields, 'decision': 'approve'},
        )).status,
        403,
      );
    });
    final expiring = HttpDevAccountLinkAuthorization(
      transport: h.transport,
      base: h.base,
      browser: expiryBrowser,
      current: () => true,
      delay: (_) async {},
    );
    addTearDown(expiring.dispose);
    await expectLater(expiring.authorize('steam'), throwsStateError);
    expect(expiring.pendingProviderId, isNull);
    expect(
      ((await h.gateway.load())['linkedAccounts'] as List).singleWhere(
        (r) => r['id'] == 'steam',
      )['connected'],
      isFalse,
    );
  });
  test('lost initiation response retries the identical request and proof challenge', () async {
    final h = await _server();
    h.transport.loseOnce = 'begin';
    final browser = _Browser((url, _) => _approve(url));
    final adapter = HttpDevAccountLinkAuthorization(
      transport: h.transport,
      base: h.base,
      browser: browser,
      current: () => true,
      delay: (_) async {},
    );
    addTearDown(adapter.dispose);
    await expectLater(adapter.authorize('steam'), throwsStateError);
    expect(adapter.pendingProviderId, 'steam');
    await adapter.authorize('steam');
    final requests = h.transport.bodies['/v1/missions/account-link/begin']!;
    expect(requests, hasLength(2));
    expect(requests.first, requests.last);
    expect(browser.opens, 1);
  });
  test('isolated browser callback plus app proof/readback connects only selected service', () async {
    final h = await _server();
    final browser = _Browser((url, _) => _approve(url));
    final adapter = HttpDevAccountLinkAuthorization(
      transport: h.transport,
      base: h.base,
      browser: browser,
      current: () => true,
      delay: (_) async {},
    );
    addTearDown(adapter.dispose);
    await adapter.authorize('steam');
    final rows = (await h.gateway.load())['linkedAccounts'] as List;
    expect(rows.singleWhere((r) => r['id'] == 'steam')['connected'], isTrue);
    expect(rows.singleWhere((r) => r['id'] == 'epic')['connected'], isFalse);
    expect(browser.opens, 1);
    expect(browser.session!.isClosed, isTrue);
    expect(adapter.pendingProviderId, 'steam');
    adapter.acknowledge('steam');
    expect(adapter.pendingProviderId, isNull);
  });

  test('closing browser cancels server operation without connecting or changing app session', () async {
    final h = await _server();
    final browser = _Browser((_, session) => session.close());
    final adapter = HttpDevAccountLinkAuthorization(
      transport: h.transport,
      base: h.base,
      browser: browser,
      current: () => true,
      delay: (_) async {},
    );
    addTearDown(adapter.dispose);
    await expectLater(
      adapter.authorize('steam'),
      throwsA(isA<AccountLinkCancelled>()),
    );
    expect(
      ((await h.gateway.load())['linkedAccounts'] as List).singleWhere(
        (r) => r['id'] == 'steam',
      )['connected'],
      isFalse,
    );
    expect(adapter.pendingProviderId, isNull);
  });

  test('lost finalize response retries same operation/proof without reopening browser', () async {
    final h = await _server();
    h.transport.loseOnce = 'finalize';
    final browser = _Browser((url, _) => _approve(url));
    final adapter = HttpDevAccountLinkAuthorization(
      transport: h.transport,
      base: h.base,
      browser: browser,
      current: () => true,
      delay: (_) async {},
    );
    addTearDown(adapter.dispose);
    await expectLater(adapter.authorize('steam'), throwsStateError);
    await adapter.authorize('steam');
    expect(browser.opens, 1);
    final requests = h.transport.bodies['/v1/missions/account-link/finalize']!;
    expect(requests, hasLength(2));
    expect(requests[0], requests[1]);
  });

  test('mismatched operation response rejects success', () async {
    final h = await _server();
    h.transport.mismatchOnce = 'status';
    final browser = _Browser((url, _) => _approve(url));
    final adapter = HttpDevAccountLinkAuthorization(
      transport: h.transport,
      base: h.base,
      browser: browser,
      current: () => true,
      delay: (_) async {},
    );
    addTearDown(adapter.dispose);
    await expectLater(adapter.authorize('steam'), throwsFormatException);
    expect(browser.opens, 0);
  });

  test(
    'scope replacement after consent cannot finalize old operation',
    () async {
      final h = await _server();
      bool current = true;
      final browser = _Browser((url, _) async {
        await _approve(url);
        current = false;
      });
      final adapter = HttpDevAccountLinkAuthorization(
        transport: h.transport,
        base: h.base,
        browser: browser,
        current: () => current,
        delay: (_) async {},
      );
      addTearDown(adapter.dispose);
      await expectLater(
        adapter.authorize('steam'),
        throwsA(isA<AccountLinkCancelled>()),
      );
      expect(h.transport.bodies['/v1/missions/account-link/finalize'], isNull);
      expect(browser.session!.isClosed, isTrue);
    },
  );

  test('callback validates operation ticket/state and finalize requires bound proof/authentication', () async {
    final h = await _server();
    final verifier = List.filled(64, 'a').join(),
        requestId = List.filled(64, 'b').join();
    Future<JsonHttpResponse> post(String action, Map<String, Object?> body) =>
        h.transport.send(
          uri: h.base.resolve('v1/missions/account-link/$action'),
          method: JsonMethod.post,
          body: body,
        );
    final begin = await post('begin', {
      'provider': 'steam',
      'requestId': requestId,
      'challenge': sha256.convert(utf8.encode(verifier)).toString(),
    });
    final data = jsonDecode(begin.body) as Map;
    final op = data['operation'];
    final url = Uri.parse(data['authorizationUrl'] as String);
    final page = await _page(url);
    final callback = url.replace(queryParameters: {'op': op as String});
    expect(
      (await _page(
        callback,
        fields: {...page.fields, 'state': 'wrong', 'decision': 'approve'},
      )).status,
      403,
    );
    expect(
      (await post('finalize', {'operation': op, 'verifier': verifier})).status,
      409,
    );
    expect(
      (await _page(
        callback,
        fields: {...page.fields, 'decision': 'approve'},
      )).status,
      200,
    );
    expect(
      (await _page(
        callback,
        fields: {...page.fields, 'decision': 'approve'},
      )).status,
      403,
    );
    expect(
      (await post('finalize', {
        'operation': op,
        'verifier': List.filled(64, 'c').join(),
      })).status,
      403,
    );
    final unauthorized = IoJsonTransport(
      cookies: MemorySessionCookieStore(),
      client: _http(),
    );
    addTearDown(unauthorized.close);
    expect(
      (await unauthorized.send(
        uri: h.base.resolve('v1/missions/account-link/finalize'),
        method: JsonMethod.post,
        body: {'operation': op, 'verifier': verifier},
      )).status,
      401,
    );
    expect(
      (await post('finalize', {'operation': op, 'verifier': verifier})).status,
      200,
    );
    expect(
      (await post('finalize', {'operation': op, 'verifier': verifier})).status,
      200,
    );
  });
}
