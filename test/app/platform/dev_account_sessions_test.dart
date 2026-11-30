import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/dev_account_sessions.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/remembered_account_sessions.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/data/http_account_menu_gateway.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';

import '../../support/dev_session_http_client.dart';

final _base = Uri.parse('https://development.example/');
String _signIn(String phone) {
  final response = DevOtpApi.handle(
    OtpApiRequest(
      method: 'POST',
      path: '/auth/phone/password',
      body: jsonEncode({'phone': phone, 'password': DevOtpApi.phonePassword}),
    ),
  );
  expect(response.status, 200);
  return Cookie.fromSetCookieValue(response.headers['set-cookie']!).value;
}

class _Host {
  final backend = DevSessionHttpBackend();
  final cookies = MemorySessionCookieStore();
  final store = MemoryRememberedAccountSessionStore();
  final events = <String>[];
  bool allowed = true;
  Object? cleanupFailure;
  late final IoJsonTransport active;
  late final DevAccountSessions sessions;
  late String firstToken, secondToken;
  late DevSessionIdentity first, second;

  IoJsonTransport transport(SessionCookieStore store) => IoJsonTransport(
    cookies: store,
    clientFactory: () => DevSessionHttpClient(backend),
  );
  Future<void> initialize() async {
    firstToken = _signIn('+989110001111');
    await cookies.writeAll({
      _base.host: {'AuthToken': firstToken},
    });
    active = transport(cookies);
    first = await HttpDevSessionClient(active, _base).current();
    secondToken = _signIn('+989110002111');
    final other = MemorySessionCookieStore();
    await other.writeAll({
      _base.host: {'AuthToken': secondToken},
    });
    final otherTransport = transport(other);
    try {
      second = await HttpDevSessionClient(otherTransport, _base).current();
    } finally {
      otherTransport.close();
    }
    await store.remember(
      RememberedAccountSession(
        identity: second,
        cookies: await other.readAll(),
      ),
    );
    sessions = DevAccountSessions(
      base: _base,
      active: active,
      activeCookies: cookies,
      remembered: store,
      candidateTransport: transport,
      canCommit: () => allowed,
      beforeChange: (next) async {
        events.add('before:${next?.id ?? 'auth'}');
        // A rejected candidate401 must not clear the active jar before teardown.
        expect((await cookies.readAll())[_base.host]?['AuthToken'], isNotEmpty);
        if (cleanupFailure case final failure?) throw failure;
      },
      onChanged: (next) async => events.add('after:${next?.id ?? 'auth'}'),
    );
  }

  void close() {
    sessions.dispose();
    active.close();
  }
}

void main() {
  setUp(() {
    DevOtpApi.debugReset();
    DevMissionsApi.debugReset();
  });
  Future<_Host> host() async {
    final host = _Host();
    await host.initialize();
    addTearDown(host.close);
    return host;
  }

  test('roster contains server identities only, with live active identity and detached credential copies', () async {
    final h = await host();
    final roster = await h.sessions.load();
    expect(roster.activeId, h.first.id);
    expect(
      roster.accounts.map((a) => a.id),
      containsAll([h.first.id, h.second.id]),
    );
    expect(
      roster.accounts.map((a) => a.contact),
      containsAll([h.first.contact, h.second.contact]),
    );
    expect(() => roster.accounts.clear(), throwsUnsupportedError);
    final saved = (await h.store.read()).first;
    expect(
      () => saved.cookies[_base.host]!['AuthToken'] = 'replacement',
      throwsUnsupportedError,
    );
    expect(h.events, isEmpty);
  });
  test('network failure retains active credentials and does not run teardown; Retry verifies then adopts', () async {
    final h = await host();
    h.backend.beforeResponse = (token, _) async {
      if (token == h.secondToken) {
        throw const SocketException('Controlled offline test');
      }
    };
    await expectLater(
      h.sessions.select(h.second.id),
      throwsA(isA<OfflineFailure>()),
    );
    expect(
      (await HttpDevSessionClient(h.active, _base).current()).id,
      h.first.id,
    );
    expect(h.events, isEmpty);
    h.backend.beforeResponse = null;
    expect(
      await h.sessions.select(h.second.id),
      AccountSelectionResult.switched,
    );
    expect(
      (await HttpDevSessionClient(h.active, _base).current()).id,
      h.second.id,
    );
    expect(h.events, ['before:${h.second.id}', 'after:${h.second.id}']);
    expect(DevOtpApi.isValidSessionToken(h.firstToken), isTrue);
  });
  test('selected credentials partition actual account data and reauthentication keeps the same account namespace', () async {
    final h = await host();
    final menu = HttpAccountMenuGateway(h.active, _base);
    final first = await menu.load();
    expect(first['username'], h.first.username);
    expect(first['contact'], h.first.contact);
    await menu.save({'displayName': 'Only A profile edit'});
    await h.sessions.select(h.second.id);
    final second = await menu.load();
    expect(second['username'], h.second.username);
    expect(second['contact'], h.second.contact);
    expect(second['displayName'], isNot('Only A profile edit'));
    await h.sessions.select(h.first.id);
    expect((await menu.load())['displayName'], 'Only A profile edit');
    final newToken = _signIn(h.first.contact);
    final reauthenticated = MemorySessionCookieStore();
    await reauthenticated.writeAll({
      _base.host: {'AuthToken': newToken},
    });
    await h.active.adoptDevelopmentSession(
      _base,
      reauthenticated,
      canCommit: () => true,
    );
    expect(
      (await HttpDevSessionClient(h.active, _base).current()).id,
      h.first.id,
    );
    expect((await menu.load())['displayName'], 'Only A profile edit');
  });
  test('server-rejected candidate is isolated until the approved authentication transition', () async {
    final h = await host();
    DevOtpApi.revokeSession(h.secondToken);
    expect(
      await h.sessions.select(h.second.id),
      AccountSelectionResult.authenticationRequired,
    );
    expect(await h.cookies.readAll(), isEmpty);
    expect(h.events, ['before:auth', 'after:auth']);
    expect(DevOtpApi.isValidSessionToken(h.firstToken), isTrue);
  });
  test(
    'a late selected-account response cannot restore a logged-out session',
    () async {
      final h = await host();
      final entered = Completer<void>(), release = Completer<void>();
      h.backend.beforeResponse = (token, _) async {
        if (token == h.secondToken) {
          entered.complete();
          await release.future;
        }
      };
      final selecting = h.sessions.select(h.second.id);
      await entered.future;
      h.allowed = false;
      await h.active.clearSession();
      release.complete();
      await expectLater(selecting, throwsA(isA<UnauthorizedFailure>()));
      expect(await h.cookies.readAll(), isEmpty);
      expect(h.events, isEmpty);
    },
  );
  test('failed lifecycle preparation retains the current account and prevents adoption', () async {
    final h = await host();
    h.cleanupFailure = StateError('Controlled cleanup failure');
    await expectLater(h.sessions.select(h.second.id), throwsStateError);
    expect(
      (await HttpDevSessionClient(h.active, _base).current()).id,
      h.first.id,
    );
    expect(h.events, ['before:${h.second.id}']);
  });
  test(
    'parallel selections are rejected and disposal cancels the pending commit',
    () async {
      final h = await host();
      final entered = Completer<void>(), release = Completer<void>();
      h.backend.beforeResponse = (token, _) async {
        if (token == h.secondToken) {
          entered.complete();
          await release.future;
        }
      };
      final selecting = h.sessions.select(h.second.id);
      await entered.future;
      await expectLater(
        h.sessions.select(h.second.id),
        throwsA(isA<BusinessFailure>()),
      );
      h.sessions.dispose();
      release.complete();
      await expectLater(selecting, throwsA(isA<UnauthorizedFailure>()));
      expect(h.events, isEmpty);
      expect(
        (await h.cookies.readAll())[_base.host]?['AuthToken'],
        h.firstToken,
      );
    },
  );
}
