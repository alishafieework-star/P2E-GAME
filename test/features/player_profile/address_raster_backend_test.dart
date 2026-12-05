import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/session/session.dart';

import '../../support/raster_map_fixture.dart';

Map<String, Object?> capability([String id = 'render-a']) => {
  'status': 'ready',
  'variant': 'raster_xyz_v1',
  'id': id,
  'provider': 'neshan',
  'initialZoom': 14,
  'minZoom': 2,
  'maxZoom': 18,
  'tilePixels': 256,
  'attribution': {
    'variant': 'text',
    'text': 'Diagnostic tiles; no provider data',
  },
};

class _ActualHttp extends HttpOverrides {}

IoJsonTransport client() => IoJsonTransport(
  cookies: MemorySessionCookieStore(),
  client: HttpOverrides.runWithHttpOverrides(HttpClient.new, _ActualHttp()),
);

class _Pending implements JsonHttpTransport {
  final reply = Completer<JsonHttpResponse>();
  int calls = 0, aborts = 0;
  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function())? attachAbort,
  }) {
    calls++;
    expect(uri.path, '/v1/missions/address-map/tile');
    expect(method, JsonMethod.post);
    attachAbort?.call(() => aborts++);
    return reply.future;
  }
}

class _Menu implements AccountMenuGateway {
  Future<AccountMenuData> next = Future.value({
    'addressMapRendering': capability(),
  });
  @override
  Future<AccountMenuData> load() => next;
  @override
  Future<AccountMenuData> save(AccountMenuData values) =>
      throw UnimplementedError();
}

void main() {
  test('Capability supports only bounded XYZ data and typed attribution, never URLs/keys', () {
    expect(AddressMapRendering.fromJson(null), isNull);
    expect(AddressMapRendering.fromJson({'status': 'unavailable'}), isNull);
    final parsed = AddressMapRendering.fromJson(capability())!;
    expect(parsed.configuration.initialZoom, 14);
    expect(parsed, AddressMapRendering.fromJson(capability()));
    for (final entry in <Map<String, Object?>>[
      {...capability(), 'variant': 'script'},
      {...capability(), 'provider': 'unknown'},
      {...capability(), 'tileUrl': 'https://example.invalid/tile'},
      {...capability(), 'apiKey': 'not-a-real-key'},
      {...capability(), 'initialZoom': 30},
      {...capability(), 'minZoom': -1},
      {...capability(), 'tilePixels': 128},
      {
        ...capability(),
        'attribution': {'variant': 'unknown', 'text': 'Unsupported'},
      },
      {
        ...capability(),
        'attribution': {'variant': 'text', 'text': ''},
      },
    ]) {
      expect(() => AddressMapRendering.fromJson(entry), throwsFormatException);
    }
  });

  test(
    'Source coalesces tile requests and rejects late bytes after dispose',
    () async {
      final pending = _Pending();
      var current = true;
      final source = HttpDevAddressRasterSource(
        transport: pending,
        base: Uri.parse('https://mock.test/'),
        rendering: AddressMapRendering.fromJson(capability())!,
        current: () => current,
      );
      final first = source.loadTile((z: 14, x: 0, y: 0));
      expect(identical(first, source.loadTile((z: 14, x: 0, y: 0))), isTrue);
      expect(pending.calls, 1);
      final assertion = expectLater(first, throwsStateError);
      current = false;
      source.dispose();
      expect(pending.aborts, 1);
      final fixture = FixtureRasterMapSource();
      final bytes = await fixture.loadTile((z: 14, x: 0, y: 0));
      pending.reply.complete(
        JsonHttpResponse(
          status: 200,
          body: jsonEncode({
            'renderingId': 'render-a',
            'z': 14,
            'x': 0,
            'y': 0,
            'mimeType': 'image/png',
            'data': base64Encode(bytes),
          }),
        ),
      );
      await assertion;
      expect(() => source.loadTile((z: 14, x: 0, y: 0)), throwsStateError);
    },
  );

  test('Source rejects mismatched receipts and invalid PNG bytes without publishing a tile', () async {
    final fixture = FixtureRasterMapSource();
    final good = {
      'renderingId': 'render-a',
      'z': 14,
      'x': 0,
      'y': 0,
      'mimeType': 'image/png',
      'data': base64Encode(await fixture.loadTile((z: 14, x: 0, y: 0))),
    };
    for (final body in [
      {...good, 'renderingId': 'foreign'},
      {...good, 'x': 1},
      {...good, 'mimeType': 'image/jpeg'},
      {...good, 'data': 'invalid base64!'},
      {
        ...good,
        'data': base64Encode([137, 80]),
      },
    ]) {
      final pending = _Pending();
      final source = HttpDevAddressRasterSource(
        transport: pending,
        base: Uri.parse('https://mock.test/'),
        rendering: AddressMapRendering.fromJson(capability())!,
        current: () => true,
      );
      final assertion = expectLater(
        source.loadTile((z: 14, x: 0, y: 0)),
        throwsFormatException,
      );
      pending.reply.complete(
        JsonHttpResponse(status: 200, body: jsonEncode(body)),
      );
      await assertion;
      source.dispose();
    }
  });

  test('Invalid indexes never send a request and expired rendering asks for capability refresh', () async {
    final pending = _Pending();
    var refreshes = 0;
    final source = HttpDevAddressRasterSource(
      transport: pending,
      base: Uri.parse('https://mock.test/'),
      rendering: AddressMapRendering.fromJson(capability())!,
      current: () => true,
      onConfigurationRejected: () => refreshes++,
    );
    for (final index in [
      (z: 1, x: 0, y: 0),
      (z: 19, x: 0, y: 0),
      (z: 14, x: -1, y: 0),
      (z: 14, x: 16384, y: 0),
    ]) {
      expect(() => source.loadTile(index), throwsFormatException);
    }
    expect(pending.calls, 0);
    final a = expectLater(
      source.loadTile((z: 14, x: 0, y: 0)),
      throwsStateError,
    );
    final b = expectLater(
      source.loadTile((z: 14, x: 1, y: 0)),
      throwsStateError,
    );
    pending.reply.complete(const JsonHttpResponse(status: 410, body: '{}'));
    await Future.wait([a, b]);
    expect(refreshes, 1);
    source.dispose();
  });

  test('Capability survives same-account refresh/error, rotates on new data and clears on account change', () async {
    final gateway = _Menu();
    final container = ProviderContainer(
      overrides: [accountMenuGatewayProvider.overrideWithValue(gateway)],
    );
    addTearDown(container.dispose);
    container.read(sessionScopeProvider.notifier).advance('account-a');
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
    final sub = container.listen(accountMapRenderingProvider, (_, _) {});
    addTearDown(sub.close);
    await container.read(accountMenuDataProvider.future);
    final original = container.read(accountMapRenderingProvider);
    expect(original?.id, 'render-a');
    final refresh = Completer<AccountMenuData>();
    gateway.next = refresh.future;
    container.invalidate(accountMenuDataProvider);
    expect(container.read(accountMapRenderingProvider), same(original));
    refresh.complete({'addressMapRendering': capability()});
    await container.read(accountMenuDataProvider.future);
    expect(container.read(accountMapRenderingProvider), same(original));
    gateway.next = Future.error(StateError('offline'));
    container.invalidate(accountMenuDataProvider);
    await expectLater(
      container.read(accountMenuDataProvider.future),
      throwsStateError,
    );
    expect(container.read(accountMapRenderingProvider), same(original));
    final next = Completer<AccountMenuData>();
    gateway.next = next.future;
    container.read(sessionScopeProvider.notifier).advance('account-b');
    expect(container.read(accountMapRenderingProvider), isNull);
    next.complete({'addressMapRendering': capability('render-b')});
    await container.read(accountMenuDataProvider.future);
    expect(container.read(accountMapRenderingProvider)?.id, 'render-b');
    gateway.next = Future.value({
      'addressMapRendering': {'status': 'unavailable'},
    });
    container.invalidate(accountMenuDataProvider);
    await container.read(accountMenuDataProvider.future);
    expect(container.read(accountMapRenderingProvider), isNull);
  });

  test('Real HTTP authenticates tiles, separates owners, rotates IDs and rejects client configuration injection', () async {
    DevOtpApi.debugReset();
    DevMissionsApi.debugReset();
    final server = await bindDevApiServer(
      loadAsset: (_) async => null,
      mediaBase: 'http://127.0.0.1:8788',
      port: 0,
    );
    addTearDown(() => server.close(force: true));
    final base = Uri.parse('http://127.0.0.1:${server.port}/');
    final first = client(), second = client(), public = client();
    for (final io in [first, second, public]) {
      addTearDown(io.close);
    }
    final identities = <String>[];
    for (final pair in [(first, '+989120001111'), (second, '+989120002222')]) {
      expect(
        (await pair.$1.send(
          uri: base.resolve('auth/phone/password'),
          method: JsonMethod.post,
          body: {'phone': pair.$2, 'password': DevOtpApi.phonePassword},
        )).status,
        200,
      );
      identities.add((await HttpDevSessionClient(pair.$1, base).current()).id);
    }
    final book = HttpAccountMenuGateway(first, base),
        other = HttpAccountMenuGateway(second, base);
    expect(
      AddressMapRendering.fromJson((await book.load())['addressMapRendering']),
      isNull,
    );
    final fixture = FixtureRasterMapSource();
    addTearDown(fixture.dispose);
    for (final id in identities) {
      DevAddressRasterFixture.install(
        id,
        fixture.configuration,
        'Diagnostic grid - no provider data',
        fixture.loadTile,
      );
    }
    final a = AddressMapRendering.fromJson(
      (await book.load())['addressMapRendering'],
    )!;
    final b = AddressMapRendering.fromJson(
      (await other.load())['addressMapRendering'],
    )!;
    expect(a.id, isNot(b.id));
    HttpDevAddressRasterSource source(
      IoJsonTransport io,
      AddressMapRendering rendering,
    ) => HttpDevAddressRasterSource(
      transport: io,
      base: base,
      rendering: rendering,
      current: () => true,
    );
    final owned = source(first, a),
        foreign = source(second, a),
        anonymous = source(public, a);
    for (final item in [owned, foreign, anonymous]) {
      addTearDown(item.dispose);
    }
    const index = (z: 14, x: 0, y: 0);
    expect(
      listEquals(await owned.loadTile(index), await fixture.loadTile(index)),
      isTrue,
    );
    await expectLater(foreign.loadTile(index), throwsStateError);
    await expectLater(anonymous.loadTile(index), throwsStateError);
    expect(
      (await HttpDevSessionClient(second, base).current()).id,
      identities.last,
    );
    expect(
      (await first.send(
        uri: base.resolve('v1/missions/account-menu'),
        method: JsonMethod.post,
        body: {'addressMapRendering': capability('client-forgery')},
      )).status,
      400,
    );
    DevAddressRasterFixture.install(
      identities.first,
      fixture.configuration,
      'New diagnostic rendition',
      fixture.loadTile,
    );
    await expectLater(owned.loadTile((z: 14, x: 1, y: 0)), throwsStateError);
    final rotated = AddressMapRendering.fromJson(
      (await book.load())['addressMapRendering'],
    )!;
    expect(rotated.id, isNot(a.id));
    final fresh = source(first, rotated);
    addTearDown(fresh.dispose);
    expect(await fresh.loadTile(index), isNotEmpty);
    DevAddressRasterFixture.expire(identities.first);
    expect(
      AddressMapRendering.fromJson((await book.load())['addressMapRendering']),
      isNull,
    );
    expect(
      AddressMapRendering.fromJson((await other.load())['addressMapRendering'])
          ?.id,
      b.id,
    );
  });
}
