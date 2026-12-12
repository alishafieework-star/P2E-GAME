import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

/// P2 (D-461): the token layer of the shared transport. These tests use real
/// loopback sockets, like `json_http_transport_test.dart`.
void main() {
  setUpAll(() {
    HttpOverrides.global = _LiveHttp();
  });

  final t0 = DateTime.utc(2026, 12, 12, 9);
  const host = '127.0.0.1';

  group('session and persistent cookies (S-TOK-08)', () {
    test('a session cookie stays in memory, Max-Age cookies persist', () async {
      final store = MemorySessionCookieStore();
      var now = t0;
      final transport = IoJsonTransport(
        cookies: store,
        persistSessionCookies: false,
        clock: () => now,
      );
      addTearDown(transport.close);
      final seen = <String?>[];
      final server = await _serve((request) {
        seen.add(request.headers.value('cookie'));
        if (seen.length == 1) {
          request.response.headers
            ..add('set-cookie', 'AuthToken=t1; Path=/; HttpOnly')
            ..add('set-cookie', 'AuthRemember=0; Path=/; HttpOnly')
            ..add('set-cookie', 'PlayerPreAuth=f1; Path=/; Max-Age=900');
        }
        request.response.close();
      });
      addTearDown(server.close);
      final uri = Uri.parse('http://$host:${server.port}/x');
      await transport.send(uri: uri, method: JsonMethod.get);
      final stored = store.jars[host]!;
      expect(
        stored.keys,
        containsAll(['PlayerPreAuth', sessionCookieExpiryKey]),
      );
      expect(stored.containsKey('AuthToken'), isFalse);
      expect(stored.containsKey('AuthRemember'), isFalse);
      final expiry =
          jsonDecode(stored[sessionCookieExpiryKey]!) as Map<String, dynamic>;
      expect(
        expiry['PlayerPreAuth'],
        t0.add(const Duration(seconds: 900)).millisecondsSinceEpoch ~/ 1000,
      );
      // The session cookie still travels in this process.
      await transport.send(uri: uri, method: JsonMethod.get);
      expect(seen[1], contains('AuthToken=t1'));
      expect(seen[1], contains('PlayerPreAuth=f1'));

      // A restart restores only what persisted, and drops it once expired.
      now = t0.add(const Duration(seconds: 600));
      final restarted = IoJsonTransport(
        cookies: store,
        persistSessionCookies: false,
        clock: () => now,
      );
      addTearDown(restarted.close);
      await restarted.send(uri: uri, method: JsonMethod.get);
      expect(seen[2], 'PlayerPreAuth=f1');
      now = t0.add(const Duration(seconds: 901));
      final late = IoJsonTransport(
        cookies: store,
        persistSessionCookies: false,
        clock: () => now,
      );
      addTearDown(late.close);
      await late.ready;
      expect(store.jars, isEmpty, reason: 'expired cookies leave the store');
    });

    test('remembered cookies persist 10 days and expire at restore', () async {
      final store = MemorySessionCookieStore();
      var now = t0;
      final transport = IoJsonTransport(
        cookies: store,
        persistSessionCookies: false,
        clock: () => now,
      );
      addTearDown(transport.close);
      final seen = <String?>[];
      final server = await _serve((request) {
        seen.add(request.headers.value('cookie'));
        if (seen.length == 1) {
          request.response.headers
            ..add(
              'set-cookie',
              'AuthToken=t1; Path=/; Max-Age=864000; HttpOnly',
            )
            ..add('set-cookie', 'AuthRemember=1; Path=/; Max-Age=864000');
        }
        request.response.close();
      });
      addTearDown(server.close);
      final uri = Uri.parse('http://$host:${server.port}/x');
      await transport.send(uri: uri, method: JsonMethod.get);
      expect(store.jars[host]!['AuthToken'], 't1');

      now = t0.add(const Duration(days: 9));
      final day9 = IoJsonTransport(
        cookies: store,
        persistSessionCookies: false,
        clock: () => now,
      );
      addTearDown(day9.close);
      await day9.send(uri: uri, method: JsonMethod.get);
      expect(seen.last, 'AuthToken=t1; AuthRemember=1');

      now = t0.add(const Duration(days: 11));
      final day11 = IoJsonTransport(
        cookies: store,
        persistSessionCookies: false,
        clock: () => now,
      );
      addTearDown(day11.close);
      await day11.ready;
      expect(store.jars, isEmpty);
    });

    test('Expires is honoured when there is no Max-Age', () async {
      final store = MemorySessionCookieStore();
      final transport = IoJsonTransport(
        cookies: store,
        persistSessionCookies: false,
        clock: () => t0,
      );
      addTearDown(transport.close);
      final server = await _serve((request) {
        request.response.headers.add(
          'set-cookie',
          'AuthToken=t1; Path=/; Expires=${HttpDate.format(t0.add(const Duration(days: 1)))}',
        );
        request.response.close();
      });
      addTearDown(server.close);
      await transport.send(
        uri: Uri.parse('http://$host:${server.port}/x'),
        method: JsonMethod.get,
      );
      final expiry = jsonDecode(
        store.jars[host]![sessionCookieExpiryKey]!,
      ) as Map<String, dynamic>;
      expect(
        expiry['AuthToken'],
        t0.add(const Duration(days: 1)).millisecondsSinceEpoch ~/ 1000,
      );
    });

    test('Max-Age 0 deletes the cookie from the jar and the store', () async {
      final store = MemorySessionCookieStore();
      final transport = IoJsonTransport(cookies: store, clock: () => t0);
      addTearDown(transport.close);
      var hits = 0;
      final seen = <String?>[];
      final server = await _serve((request) {
        seen.add(request.headers.value('cookie'));
        request.response.headers.add(
          'set-cookie',
          hits++ == 0
              ? 'AuthToken=t1; Path=/; Max-Age=864000'
              : 'AuthToken=; Path=/; Max-Age=0',
        );
        request.response.close();
      });
      addTearDown(server.close);
      final uri = Uri.parse('http://$host:${server.port}/x');
      await transport.send(uri: uri, method: JsonMethod.get);
      await transport.send(uri: uri, method: JsonMethod.get);
      expect(store.jars, isEmpty);
      await transport.send(uri: uri, method: JsonMethod.get);
      expect(seen.last, isNull);
    });

    test(
      'stored cookies without an expiry are dropped unless legacy mode',
      () async {
        Future<MemorySessionCookieStore> legacy() async {
          final store = MemorySessionCookieStore();
          await store.writeAll({
            host: {'AuthToken': 'old', 'AuthRemember': '1'},
          });
          return store;
        }

        final strictStore = await legacy();
        final strict = IoJsonTransport(
          cookies: strictStore,
          persistSessionCookies: false,
          clock: () => t0,
        );
        addTearDown(strict.close);
        await strict.ready;
        expect(strictStore.jars, isEmpty);

        final looseStore = await legacy();
        final loose = IoJsonTransport(cookies: looseStore, clock: () => t0);
        addTearDown(loose.close);
        await loose.ready;
        expect(looseStore.jars[host]!['AuthToken'], 'old');
      },
    );
  });

  group('storage failures never break networking (S-TOK-10)', () {
    test('a failing read starts signed out and still sends requests', () async {
      final store = _FlakyStore(failRead: true);
      final transport = IoJsonTransport(cookies: store, clock: () => t0);
      addTearDown(transport.close);
      final server = await _serve((request) {
        request.response.statusCode = 200;
        request.response.write('{"ok":true}');
        request.response.close();
      });
      addTearDown(server.close);
      await transport.ready;
      final response = await transport.send(
        uri: Uri.parse('http://$host:${server.port}/x'),
        method: JsonMethod.get,
      );
      expect(response.status, 200);
      expect(store.clears, greaterThanOrEqualTo(1));
    });

    test(
      'a failing durable write never publishes the new token (D-311)',
      () async {
        final store = _FlakyStore(
          failWrite: true,
          seed: {
            host: {'AuthToken': 't1'},
          },
        );
        final transport = IoJsonTransport(cookies: store, clock: () => t0);
        addTearDown(transport.close);
        var hits = 0;
        final seen = <String?>[];
        final server = await _serve((request) {
          seen.add(request.headers.value('cookie'));
          if (hits++ == 0) {
            request.response.headers.add(
              'set-cookie',
              'AuthToken=t2; Path=/; Max-Age=864000',
            );
          }
          request.response.statusCode = 200;
          request.response.close();
        });
        addTearDown(server.close);
        final uri = Uri.parse('http://$host:${server.port}/x');
        await expectLater(
          transport.send(uri: uri, method: JsonMethod.get),
          throwsA(isA<NetworkFailure>()),
        );
        // The old token is still the one in force; this reply has no cookie.
        final second = await transport.send(uri: uri, method: JsonMethod.get);
        expect(second.status, 200);
        expect(seen, ['AuthToken=t1', 'AuthToken=t1']);
      },
    );
  });

  group('401 ends the session only for SESSION_INVALID (S-TOK-09)', () {
    Future<
      ({IoJsonTransport transport, int Function() expired, List<String?> seen})
    >
    signedIn(int status, String body) async {
      final store = MemorySessionCookieStore();
      await store.writeAll({
        host: {'AuthToken': 't1', 'AuthRemember': '1'},
      });
      var expired = 0;
      final transport = IoJsonTransport(
        cookies: store,
        onUnauthorized: () => expired++,
        clock: () => t0,
      );
      addTearDown(transport.close);
      final seen = <String?>[];
      final server = await _serve((request) {
        seen.add(request.headers.value('cookie'));
        request.response.statusCode = status;
        request.response.write(body);
        request.response.close();
      });
      addTearDown(server.close);
      await transport.send(
        uri: Uri.parse('http://$host:${server.port}/me'),
        method: JsonMethod.get,
      );
      await transport.send(
        uri: Uri.parse('http://$host:${server.port}/me'),
        method: JsonMethod.get,
      );
      return (transport: transport, expired: () => expired, seen: seen);
    }

    String envelope(int status, String code) =>
        jsonEncode({'status': status, 'data': null, 'errorCode': code});

    test('SESSION_INVALID clears the session once', () async {
      final r = await signedIn(401, envelope(401, 'SESSION_INVALID'));
      expect(r.expired(), 1);
      expect(r.seen[1], isNull);
    });

    test(
      'a 401 with no body is still a lost session (legacy servers)',
      () async {
        final r = await signedIn(401, '');
        expect(r.expired(), 1);
      },
    );

    test('AUTH_ERROR, INVALID_CREDENTIALS and 503 keep the session', () async {
      for (final (status, code) in [
        (401, 'AUTH_ERROR'),
        (401, 'INVALID_CREDENTIALS'),
        (503, 'AUTH_UNAVAILABLE'),
      ]) {
        final r = await signedIn(status, envelope(status, code));
        expect(r.expired(), 0, reason: code);
        expect(r.seen[1], 'AuthToken=t1; AuthRemember=1', reason: code);
      }
    });

    test('a stale 401 cannot wipe a newer rotated token', () async {
      final store = MemorySessionCookieStore();
      await store.writeAll({
        host: {'AuthToken': 't1'},
      });
      var expired = 0;
      final transport = IoJsonTransport(
        cookies: store,
        onUnauthorized: () => expired++,
        clock: () => t0,
      );
      addTearDown(transport.close);
      final release = Completer<void>();
      final seen = <String?>[];
      final server = await _serve((request) async {
        seen.add(request.headers.value('cookie'));
        if (request.uri.path == '/slow') {
          await release.future;
          request.response.statusCode = 401;
          request.response.write(
            jsonEncode({'status': 401, 'errorCode': 'SESSION_INVALID'}),
          );
        } else if (request.uri.path == '/rotate') {
          request.response.headers.add(
            'set-cookie',
            'AuthToken=t2; Path=/; Max-Age=864000',
          );
        }
        await request.response.close();
      });
      addTearDown(server.close);
      final base = 'http://$host:${server.port}';
      final slow = transport.send(
        uri: Uri.parse('$base/slow'),
        method: JsonMethod.get,
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await transport.send(
        uri: Uri.parse('$base/rotate'),
        method: JsonMethod.get,
      );
      release.complete();
      expect((await slow).status, 401);
      expect(expired, 0);
      await transport.send(
        uri: Uri.parse('$base/after'),
        method: JsonMethod.get,
      );
      expect(seen.last, 'AuthToken=t2');
    });
  });

  group('rotation and redirects (S-TOK-07, S-NET-04)', () {
    test(
      'a Set-Cookie that arrives after the caller timed out is absorbed',
      () async {
        final store = MemorySessionCookieStore();
        await store.writeAll({
          host: {'AuthToken': 't1', 'AuthRemember': '1'},
        });
        final transport = IoJsonTransport(cookies: store, clock: () => t0);
        addTearDown(transport.close);
        final seen = <String?>[];
        final server = await _serve((request) async {
          seen.add(request.headers.value('cookie'));
          if (request.uri.path == '/late') {
            await Future<void>.delayed(const Duration(milliseconds: 300));
            request.response.headers.add(
              'set-cookie',
              'AuthToken=t2; Path=/; Max-Age=864000',
            );
          }
          await request.response.close();
        });
        addTearDown(server.close);
        final base = 'http://$host:${server.port}';
        await expectLater(
          transport.send(
            uri: Uri.parse('$base/late'),
            method: JsonMethod.get,
            timeout: const Duration(milliseconds: 100),
          ),
          throwsA(isA<TimeoutFailure>()),
        );
        await Future<void>.delayed(const Duration(milliseconds: 600));
        await transport.send(
          uri: Uri.parse('$base/next'),
          method: JsonMethod.get,
        );
        expect(seen.last, 'AuthToken=t2; AuthRemember=1');
        expect(store.jars[host]!['AuthToken'], 't2');
      },
    );

    test('redirects are not followed and carry no cookie elsewhere', () async {
      final store = MemorySessionCookieStore();
      await store.writeAll({
        host: {'AuthToken': 't1'},
      });
      final transport = IoJsonTransport(cookies: store, clock: () => t0);
      addTearDown(transport.close);
      var targetHits = 0;
      final target = await _serve((request) {
        targetHits++;
        request.response.close();
      });
      addTearDown(target.close);
      final origin = await _serve((request) {
        request.response.statusCode = 302;
        request.response.headers.set(
          'location',
          'http://localhost:${target.port}/landing',
        );
        request.response.close();
      });
      addTearDown(origin.close);
      final response = await transport.send(
        uri: Uri.parse('http://$host:${origin.port}/x'),
        method: JsonMethod.get,
      );
      expect(response.status, 302);
      expect(targetHits, 0);
    });
  });
}

class _LiveHttp extends HttpOverrides {}

Future<HttpServer> _serve(FutureOr<void> Function(HttpRequest) handler) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((request) => unawaited(Future.sync(() => handler(request))));
  return server;
}

final class _FlakyStore implements SessionCookieStore {
  _FlakyStore({
    this.failRead = false,
    this.failWrite = false,
    this.seed = const {},
  });

  final Map<String, Map<String, String>> seed;

  final bool failRead;
  final bool failWrite;
  int clears = 0;

  @override
  Future<Map<String, Map<String, String>>> readAll() async {
    if (failRead) throw PlatformException(code: 'keystore');
    return seed;
  }

  @override
  Future<void> writeAll(Map<String, Map<String, String>> cookies) async {
    if (failWrite) throw PlatformException(code: 'keystore');
  }

  @override
  Future<void> clear() async {
    clears++;
  }
}
