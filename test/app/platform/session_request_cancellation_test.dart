import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/auth/auth_session_data.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

import '../../support/dev_session_http_client.dart';

final _base = Uri.parse('https://development.example/');
const _first = '+989110001111', _second = '+989110002111';
String _token(String phone) {
  final response = DevOtpApi.handle(
    OtpApiRequest(
      method: 'POST',
      path: '/auth/phone/password',
      body: jsonEncode({'phone': phone, 'password': DevOtpApi.phonePassword}),
    ),
  );
  return Cookie.fromSetCookieValue(response.headers['set-cookie']!).value;
}

final class _Store implements SessionCookieStore {
  final memory = MemorySessionCookieStore();
  Completer<void>? entered, release;
  bool failWrites = false;
  @override
  Future<Map<String, Map<String, String>>> readAll() => memory.readAll();
  @override
  Future<void> writeAll(Map<String, Map<String, String>> next) async {
    if (entered != null && !entered!.isCompleted) {
      entered!.complete();
      await release!.future;
    }
    if (failWrites) throw StateError('Controlled cookie write failure');
    await memory.writeAll(next);
  }

  @override
  Future<void> clear() => memory.clear();
}

final class _Host {
  final store = _Store(), backend = DevSessionHttpBackend();
  final clients = <DevSessionHttpClient>[];
  late final IoJsonTransport transport;
  Future<void> initialize() async {
    await store.memory.writeAll({
      _base.host: {'AuthToken': _token(_first)},
    });
    transport = IoJsonTransport(
      cookies: store,
      clientFactory: () {
        final client = DevSessionHttpClient(backend);
        clients.add(client);
        return client;
      },
    );
    await transport.ready;
  }

  Future<JsonHttpResponse> login() => transport.send(
    uri: _base.resolve('auth/phone/password'),
    method: JsonMethod.post,
    body: {'phone': _second, 'password': DevOtpApi.phonePassword},
  );
  Future<DevSessionIdentity> identity() =>
      HttpDevSessionClient(transport, _base).current();
}

void main() {
  setUp(DevOtpApi.debugReset);
  Future<_Host> host() async {
    final h = _Host();
    await h.initialize();
    addTearDown(h.transport.close);
    return h;
  }

  test('cancel aborts old response without logging out; next authenticated request uses preserved identity', () async {
    final h = await host();
    final entered = Completer<void>(), release = Completer<void>();
    h.backend.beforeResponse = (_, uri) async {
      if (uri.path == '/auth/phone/password') {
        entered.complete();
        await release.future;
      }
    };
    final before = await h.store.readAll();
    final revision = h.transport.sessionRevision;
    final pending = expectLater(h.login(), throwsA(isA<UnauthorizedFailure>()));
    await entered.future;
    await h.transport.cancelInFlight();
    expect(h.clients.first.closed, isTrue);
    expect(h.clients.length, 2);
    expect(h.transport.sessionRevision, revision);
    release.complete();
    await pending;
    expect(await h.store.readAll(), before);
    expect((await h.identity()).contact, _first);
  });

  test('cancel drains an in-flight durable cookie write and restores previous jar before returning', () async {
    final h = await host();
    final before = await h.store.readAll();
    h.store.entered = Completer<void>();
    h.store.release = Completer<void>();
    final pending = expectLater(h.login(), throwsA(isA<UnauthorizedFailure>()));
    await h.store.entered!.future;
    var drained = false;
    final cancellation = h.transport.cancelInFlight().then(
      (_) => drained = true,
    );
    await Future<void>.delayed(Duration.zero);
    expect(drained, isFalse);
    h.store.release!.complete();
    await cancellation;
    await pending;
    expect(await h.store.readAll(), before);
    expect((await h.identity()).contact, _first);
  });

  test('failed durable response-cookie write cannot publish replacement credentials in memory', () async {
    final h = await host();
    final before = await h.store.readAll();
    h.store.failWrites = true;
    await expectLater(h.login(), throwsStateError);
    h.store.failWrites = false;
    expect(await h.store.readAll(), before);
    expect((await h.identity()).contact, _first);
  });

  test('cancel while verified adoption is writing rejects adoption and restores original credentials', () async {
    final h = await host();
    final before = await h.store.readAll();
    final candidate = MemorySessionCookieStore();
    await candidate.writeAll({
      _base.host: {'AuthToken': _token(_second)},
    });
    h.store.entered = Completer<void>();
    h.store.release = Completer<void>();
    final adopting = h.transport.adoptDevelopmentSession(
      _base,
      candidate,
      canCommit: () => true,
    );
    await h.store.entered!.future;
    final cancellation = h.transport.cancelInFlight();
    h.store.release!.complete();
    expect(await adopting, isFalse);
    await cancellation;
    expect(await h.store.readAll(), before);
    expect((await h.identity()).contact, _first);
  });
}
