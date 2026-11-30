import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/home_bindings.dart';
import 'package:mygame_p2e/app/platform/dev_add_account.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/platform/remembered_account_sessions.dart';
import 'package:mygame_p2e/app/platform/transports.dart';
import 'package:mygame_p2e/app/platform/session_recovery_store.dart';
import 'package:mygame_p2e/app/platform/game_details_store.dart';
import 'package:mygame_p2e/core/storage/memory_json_store.dart';
import 'package:mygame_p2e/features/games/games_data.dart';
import 'package:mygame_p2e/app/platform/webview_data_cleanup.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/auth/auth_session_data.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';

import '../../support/dev_session_http_client.dart';

final _base = Uri.parse('https://development.example/');
const _firstPhone = '+989110001111', _nextPhone = '+989110002111';

final class _Host {
  _Host({RememberedAccountSessionStore? remembered})
    : remembered = remembered ?? MemoryRememberedAccountSessionStore();
  final backend = DevSessionHttpBackend();
  final clients = <DevSessionHttpClient>[];
  final cookies = MemorySessionCookieStore();
  final RememberedAccountSessionStore remembered;
  late final IoJsonTransport active;
  late final DevAddAccount addition;
  Future<void> Function()? beforeSwitch;
  int shutdowns = 0, switches = 0;
  IoJsonTransport transport(SessionCookieStore store) => IoJsonTransport(
    cookies: store,
    clientFactory: () {
      final client = DevSessionHttpClient(backend);
      clients.add(client);
      return client;
    },
  );
  Future<void> initialize() async {
    final response = DevOtpApi.handle(
      OtpApiRequest(
        method: 'POST',
        path: '/auth/phone/password',
        body: jsonEncode({
          'phone': _firstPhone,
          'password': DevOtpApi.phonePassword,
        }),
      ),
    );
    expect(response.status, 200);
    await cookies.writeAll({
      _base.host: {
        'AuthToken': Cookie.fromSetCookieValue(response.headers['set-cookie']!)
            .value,
      },
    });
    active = transport(cookies);
    // Ensure the active credential restore completes before the flow starts.
    expect((await identity()).contact, _firstPhone);
    addition = DevAddAccount(
      _base,
      active,
      (_) => switches++,
      candidateTransport: transport,
      activeCookies: cookies,
      remembered: remembered,
      beforeSwitch: (_) async {
        shutdowns++;
        await beforeSwitch?.call();
      },
    );
  }

  Future<DevSessionIdentity> identity() =>
      HttpDevSessionClient(active, _base).current();
  void close() {
    addition.dispose();
    active.close();
  }
}

final class _FailingRememberedStore implements RememberedAccountSessionStore {
  final delegate = MemoryRememberedAccountSessionStore();
  bool fail = true;
  @override
  Future<List<RememberedAccountSession>> read() => delegate.read();
  @override
  Future<void> remember(RememberedAccountSession record) async {
    if (fail && record.identity.contact == _nextPhone) {
      throw StateError('Controlled cache write failure');
    }
    await delegate.remember(record);
  }

  @override
  Future<void> forget(String id) => delegate.forget(id);
}

final class _Cleanup implements WebViewDataCleanup {
  _Cleanup({required this.fail});
  final bool fail;
  final entered = Completer<void>(), release = Completer<void>();
  int calls = 0;
  @override
  Future<void> clear() async {
    calls++;
    entered.complete();
    await release.future;
    if (fail) throw StateError('Controlled cleanup failure');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(DevOtpApi.debugReset);
  Future<_Host> host() async {
    final host = _Host();
    await host.initialize();
    addTearDown(host.close);
    return host;
  }

  test('validated candidate awaits real shutdown before adopting and rejects rapid duplicate verification', () async {
    final h = await host();
    final entered = Completer<void>(), release = Completer<void>();
    h.beforeSwitch = () async {
      entered.complete();
      await release.future;
    };
    await h.addition.requestCode(_nextPhone);
    final switching = h.addition.verifyAndSwitch(DevOtpApi.acceptedCode);
    await entered.future;
    expect((await h.identity()).contact, _firstPhone);
    expect(h.switches, 0);
    await expectLater(
      h.addition.verifyAndSwitch(DevOtpApi.acceptedCode),
      throwsA(isA<BusinessFailure>()),
    );
    release.complete();
    await switching;
    expect((await h.identity()).contact, _nextPhone);
    expect(h.shutdowns, 1);
    expect(h.switches, 1);
  });

  test('invalid OTP and network failure preserve active identity; retry can succeed', () async {
    final h = await host();
    await h.addition.requestCode(_nextPhone);
    await expectLater(h.addition.verifyAndSwitch('WRONG'), throwsStateError);
    h.backend.beforeResponse = (_, uri) async {
      if (uri.path == '/auth/otp/verify') {
        throw const SocketException('Controlled offline');
      }
    };
    await expectLater(
      h.addition.verifyAndSwitch(DevOtpApi.acceptedCode),
      throwsA(isA<OfflineFailure>()),
    );
    expect(h.shutdowns, 0);
    expect(h.switches, 0);
    expect((await h.identity()).contact, _firstPhone);
    h.backend.beforeResponse = null;
    await h.addition.verifyAndSwitch(DevOtpApi.acceptedCode);
    expect((await h.identity()).contact, _nextPhone);
  });

  test('OTP acknowledgement followed by rejected candidate identity never starts shutdown', () async {
    final h = await host();
    await h.addition.requestCode(_nextPhone);
    h.backend.beforeResponse = (token, uri) async {
      if (uri.path == '/auth/session' && token != null) {
        final identity = DevOtpApi.identityForSession(token);
        if (identity?['contact'] == _nextPhone) {
          DevOtpApi.revokeSession(token);
        }
      }
    };
    await expectLater(
      h.addition.verifyAndSwitch(DevOtpApi.acceptedCode),
      throwsA(isA<UnauthorizedFailure>()),
    );
    expect(h.shutdowns, 0);
    expect(h.switches, 0);
    expect((await h.identity()).contact, _firstPhone);
  });

  test(
    'shutdown failure preserves old account and allows explicit retry',
    () async {
      final h = await host();
      await h.addition.requestCode(_nextPhone);
      h.beforeSwitch = () async => throw StateError('Controlled Stage failure');
      await expectLater(
        h.addition.verifyAndSwitch(DevOtpApi.acceptedCode),
        throwsStateError,
      );
      expect((await h.identity()).contact, _firstPhone);
      expect(h.switches, 0);
      h.beforeSwitch = null;
      await h.addition.verifyAndSwitch(DevOtpApi.acceptedCode);
      expect((await h.identity()).contact, _nextPhone);
      expect(h.shutdowns, 2);
      expect(h.switches, 1);
      final records = await h.remembered.read();
      expect(
        records.map((record) => record.identity.contact),
        containsAll([_firstPhone, _nextPhone]),
      );
      expect(
        records.every(
          (record) =>
              record.cookies[_base.host]?['AuthToken']?.isNotEmpty == true,
        ),
        isTrue,
      );
    },
  );

  for (final change in ['dispose', 'logout']) {
    test(
      '$change during awaited shutdown cannot adopt a late candidate',
      () async {
        final h = await host();
        final entered = Completer<void>(), release = Completer<void>();
        h.beforeSwitch = () async {
          entered.complete();
          await release.future;
        };
        await h.addition.requestCode(_nextPhone);
        final switching = h.addition.verifyAndSwitch(DevOtpApi.acceptedCode);
        final rejected = expectLater(
          switching,
          throwsA(isA<UnauthorizedFailure>()),
        );
        await entered.future;
        if (change == 'dispose') {
          h.addition.dispose();
        } else {
          await h.active.clearSession();
        }
        release.complete();
        await rejected;
        expect(h.switches, 0);
        if (change == 'dispose') {
          expect((await h.identity()).contact, _firstPhone);
        } else {
          expect(await h.cookies.readAll(), isEmpty);
          await expectLater(h.identity(), throwsA(isA<UnauthorizedFailure>()));
        }
      },
    );
  }

  test('changing active session after requesting OTP invalidates that flow before verification', () async {
    final h = await host();
    await h.addition.requestCode(_nextPhone);
    await h.active.clearSession();
    final requests = h.backend.requests;
    await expectLater(
      h.addition.verifyAndSwitch(DevOtpApi.acceptedCode),
      throwsA(isA<UnauthorizedFailure>()),
    );
    expect(h.backend.requests, requests);
    expect(h.shutdowns, 0);
    expect(h.switches, 0);
  });

  test('runtime home binding awaits registered game shutdown before credential exchange', () async {
    for (final scenario in ['success', 'cleanup-failure', 'logout']) {
      final h = await host();
      final cleanup = _Cleanup(fail: scenario == 'cleanup-failure');
      const paths = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        paths,
        (_) async => Directory.systemTemp.path,
      );
      addTearDown(() => messenger.setMockMethodCallHandler(paths, null));
      await HttpOverrides.runZoned(() async {
        final container = ProviderContainer(
          overrides: [
            ...homeBindings(
              AppConfig(
                environment: AppEnvironment.dev,
                fakeApiBase: _base.toString(),
              ),
            ).where((override) => override.origin != gameBookmarkStoreProvider),
            jsonHttpTransportProvider.overrideWithValue(h.active),
            sessionCookieStoreProvider.overrideWithValue(h.cookies),
            webViewDataCleanupProvider.overrideWithValue(cleanup),
            sessionRecoveryStoreProvider.overrideWithValue(MemoryJsonStore()),
            gameDetailsCacheStoreProvider.overrideWithValue(MemoryJsonStore()),
            gameBookmarkStoreProvider.overrideWithValue(
              JsonGameBookmarkStore(MemoryJsonStore()),
            ),
          ],
        );
        addTearDown(container.dispose);
        final subscription = container.listen(
          addAccountSessionProvider,
          (_, _) {},
        );
        addTearDown(subscription.close);
        final service = container.read(addAccountSessionProvider)!;
        final entered = Completer<void>(), release = Completer<void>();
        var calls = 0;
        final unregister = container.read(activeGameSessionsProvider).register(
          () async {
            calls++;
            entered.complete();
            await release.future;
          },
        );
        addTearDown(unregister);
        await service.requestCode(_nextPhone);
        final switching = service.verifyAndSwitch(DevOtpApi.acceptedCode);
        final outcome = scenario == 'success'
            ? switching
            : expectLater(
                switching,
                scenario == 'logout'
                    ? throwsA(isA<UnauthorizedFailure>())
                    : throwsStateError,
              );
        await entered.future;
        expect((await h.identity()).contact, _firstPhone);
        expect(calls, 1);
        expect(h.clients.first.closed, isTrue);
        expect(cleanup.calls, 0);
        if (scenario == 'logout') {
          await h.active.clearSession();
          release.complete();
          await outcome;
          expect(cleanup.calls, 0);
          expect(await h.cookies.readAll(), isEmpty);
          return;
        }
        release.complete();
        await cleanup.entered.future;
        expect((await h.identity()).contact, _firstPhone);
        cleanup.release.complete();
        await outcome;
        expect(cleanup.calls, 1);
        expect(
          (await h.identity()).contact,
          scenario == 'success' ? _nextPhone : _firstPhone,
        );
      }, createHttpClient: (_) => DevSessionHttpClient(h.backend));
    }
  });

  test('remembered-account cache failure cannot publish new credentials or start game teardown', () async {
    final store = _FailingRememberedStore();
    final h = _Host(remembered: store);
    await h.initialize();
    addTearDown(h.close);
    await h.addition.requestCode(_nextPhone);
    await expectLater(
      h.addition.verifyAndSwitch(DevOtpApi.acceptedCode),
      throwsStateError,
    );
    expect((await h.identity()).contact, _firstPhone);
    expect(h.switches, 0);
    expect(h.shutdowns, 0);
    store.fail = false;
    await h.addition.verifyAndSwitch(DevOtpApi.acceptedCode);
    expect((await h.identity()).contact, _nextPhone);
    expect(h.switches, 1);
  });
}
