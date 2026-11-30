import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/features/auth/auth_session_data.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';

import '../../support/dev_session_http_client.dart';

class _ControlledStore implements SessionCookieStore {
  final memory = MemorySessionCookieStore();
  Completer<void>? entered, release, readRelease;
  bool failWrites = false;
  @override
  Future<Map<String, Map<String, String>>> readAll() async {
    final snapshot = await memory.readAll();
    await readRelease?.future;
    return snapshot;
  }

  @override
  Future<void> writeAll(Map<String, Map<String, String>> cookies) async {
    if (failWrites) throw StateError('Controlled durable write failure');
    if (entered != null && !entered!.isCompleted) {
      entered!.complete();
      await release!.future;
    }
    await memory.writeAll(cookies);
  }

  @override
  Future<void> clear() => memory.clear();
}

final _base = Uri.parse('https://development.example/');
String _login(String phone) {
  final response = DevOtpApi.handle(
    OtpApiRequest(
      method: 'POST',
      path: '/auth/phone/password',
      body: jsonEncode({'phone': phone, 'password': DevOtpApi.phonePassword}),
    ),
  );
  return Cookie.fromSetCookieValue(response.headers['set-cookie']!).value;
}

void main() {
  setUp(DevOtpApi.debugReset);
  test(
    'failed durable adoption never publishes candidate credentials in memory',
    () async {
      final store = _ControlledStore();
      final first = _login('+989110001111'), second = _login('+989110002111');
      await store.memory.writeAll({
        _base.host: {'AuthToken': first},
      });
      final backend = DevSessionHttpBackend();
      final transport = IoJsonTransport(
        cookies: store,
        clientFactory: () => DevSessionHttpClient(backend),
      );
      addTearDown(transport.close);
      final before = await HttpDevSessionClient(transport, _base).current();
      final candidate = MemorySessionCookieStore();
      await candidate.writeAll({
        _base.host: {'AuthToken': second},
      });
      store.failWrites = true;
      await expectLater(
        transport.adoptDevelopmentSession(
          _base,
          candidate,
          canCommit: () => true,
        ),
        throwsStateError,
      );
      expect(
        (await HttpDevSessionClient(transport, _base).current()).id,
        before.id,
      );
      expect((await store.memory.readAll())[_base.host]?['AuthToken'], first);
      expect(transport.sessionRevision, 0);
    },
  );
  for (final logout in [false, true]) {
    test(
      'in-flight adoption cannot survive ${logout ? 'logout' : 'a revoked transition lease'}',
      () async {
        final store = _ControlledStore();
        final first = _login('+989110001111'), second = _login('+989110002111');
        await store.memory.writeAll({
          _base.host: {'AuthToken': first},
        });
        final backend = DevSessionHttpBackend();
        final transport = IoJsonTransport(
          cookies: store,
          clientFactory: () => DevSessionHttpClient(backend),
        );
        addTearDown(transport.close);
        final before = await HttpDevSessionClient(transport, _base).current();
        final candidate = MemorySessionCookieStore();
        await candidate.writeAll({
          _base.host: {'AuthToken': second},
        });
        store.entered = Completer();
        store.release = Completer();
        var allowed = true;
        final adopting = transport.adoptDevelopmentSession(
          _base,
          candidate,
          canCommit: () => allowed,
        );
        await store.entered!.future;
        allowed = false;
        final clearing = logout
            ? transport.clearSession()
            : Future<void>.value();
        store.release!.complete();
        expect(await adopting, isFalse);
        await clearing;
        if (logout) {
          expect(await store.memory.readAll(), isEmpty);
        } else {
          expect(
            (await store.memory.readAll())[_base.host]?['AuthToken'],
            first,
          );
          expect(
            (await HttpDevSessionClient(transport, _base).current()).id,
            before.id,
          );
        }
      },
    );
  }
  test('logout during initial durable restore cannot resurrect an earlier cookie jar', () async {
    final store = _ControlledStore();
    await store.memory.writeAll({
      _base.host: {'AuthToken': _login('+989110001111')},
    });
    store.readRelease = Completer();
    final transport = IoJsonTransport(
      cookies: store,
      clientFactory: () => DevSessionHttpClient(DevSessionHttpBackend()),
    );
    addTearDown(transport.close);
    await Future<void>.delayed(Duration.zero);
    await transport.clearSession();
    store.readRelease!.complete();
    await transport.ready;
    expect(await store.memory.readAll(), isEmpty);
    await expectLater(
      HttpDevSessionClient(transport, _base).current(),
      throwsA(isA<UnauthorizedFailure>()),
    );
  });
}
