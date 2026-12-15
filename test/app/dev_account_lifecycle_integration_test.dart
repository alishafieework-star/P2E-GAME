import 'dart:convert';
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/app/auth_bindings.dart';
import 'package:mygame_p2e/app/home_bindings.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/platform/game_details_store.dart';
import 'package:mygame_p2e/app/platform/game_play_history_store.dart';
import 'package:mygame_p2e/app/platform/account_game_play_history.dart';
import 'package:mygame_p2e/app/platform/isolated_session_transport.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/platform/session_recovery_store.dart';
import 'package:mygame_p2e/app/platform/transports.dart';
import 'package:mygame_p2e/app/platform/webview_data_cleanup.dart';
import 'package:mygame_p2e/core/storage/account_json_store.dart';
import 'package:mygame_p2e/core/storage/memory_json_store.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/auth/auth.dart';
import 'package:mygame_p2e/features/auth/auth_session_data.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/games/games_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_switcher_sheet.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/formatting/phone_input.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

import '../support/dev_session_http_client.dart';

final _base = Uri.parse('https://development.example/');
const _first = '+989110001111', _second = '+989110002111';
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

final class _WebCleanup implements WebViewDataCleanup {
  _WebCleanup(this.events);
  final List<String> events;
  bool fail = false;
  @override
  Future<void> clear() async {
    events.add('web');
    if (fail) throw StateError('Controlled native cleanup failure');
  }
}

final class _Host {
  final backend = DevSessionHttpBackend();
  final cookies = MemorySessionCookieStore();
  final cache = MemoryJsonStore(), recovery = MemoryJsonStore();
  final playHistory = MemoryJsonStore();
  final events = <String>[];
  final clients = <DevSessionHttpClient>[];
  late final webCleanup = _WebCleanup(events);
  late final ProviderContainer container;
  late final IoJsonTransport active;
  late final DevSessionIdentity first;
  IoJsonTransport transport(SessionCookieStore store) => IoJsonTransport(
    cookies: store,
    clientFactory: () {
      final client = DevSessionHttpClient(backend);
      clients.add(client);
      return client;
    },
  );
  Future<void> initialize({
    bool publishSignedIn = true,
    bool useServerBookmarks = false,
  }) async {
    await cookies.writeAll({
      _base.host: {'AuthToken': _login(_first)},
    });
    active = transport(cookies);
    first = await HttpDevSessionClient(active, _base).current();
    final config = AppConfig(
      environment: AppEnvironment.dev,
      fakeApiBase: _base.toString(),
    );
    final overrides = [
      ...authBindings(config),
      ...homeBindings(config),
      jsonHttpTransportProvider.overrideWithValue(active),
      sessionCookieStoreProvider.overrideWithValue(cookies),
      isolatedSessionTransportProvider.overrideWithValue(transport),
      gameDetailsCacheStoreProvider.overrideWithValue(cache),
      gamePlayHistoryStoreProvider.overrideWithValue(playHistory),
      sessionRecoveryStoreProvider.overrideWithValue(recovery),
      if (!useServerBookmarks)
        gameBookmarkStoreProvider.overrideWithValue(
          JsonGameBookmarkStore(MemoryJsonStore()),
        ),
      webViewDataCleanupProvider.overrideWithValue(webCleanup),
    ];
    container = ProviderContainer(
      overrides: {for (final override in overrides) override.origin: override}
          .values
          .toList(),
    );
    if (publishSignedIn) {
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
    }
    container.read(activeGameSessionsProvider).register(() async {
      expect(clients.first.closed, isTrue);
      events.add('game');
    });
    backend.beforeResponse = (_, uri) async {
      if (uri.path.endsWith('/push/unbind')) events.add('push');
      if (uri.path.endsWith('/pending/reconcile')) events.add('pending');
    };
  }

  Future<AccountRoster> load() =>
      container.read(accountSessionsProvider)!.load();
  Future<void> addSecond() async {
    final addition = container.read(addAccountSessionProvider)!;
    final keep = container.listen(addAccountSessionProvider, (_, _) {});
    try {
      await addition.requestCode(_second);
      await addition.verifyAndSwitch(DevOtpApi.acceptedCode);
    } finally {
      keep.close();
    }
  }

  void close() {
    container.dispose();
    active.close();
  }
}

void main() {
  setUp(DevOtpApi.debugReset);
  Future<_Host> host({
    bool publishSignedIn = true,
    bool useServerBookmarks = false,
  }) async {
    final h = _Host();
    await h.initialize(
      publishSignedIn: publishSignedIn,
      useServerBookmarks: useServerBookmarks,
    );
    addTearDown(h.close);
    return h;
  }

  test(
    'the actual sign-in gate publishes the verified scope once before Home',
    () async {
      DevOtpApi.debugPendingReferences[_first] = {'payment-one': true};
      final h = await host(publishSignedIn: false);
      final started = Completer<void>();
      final release = Completer<void>();
      var lookups = 0;
      h.backend.beforeResponse = (_, uri) async {
        if (uri.path != '/auth/session') return;
        lookups++;
        if (!started.isCompleted) started.complete();
        await release.future;
      };
      final gate = h.container.read(playerSessionCheckProvider);
      final first = gate.allowsHome();
      final second = gate.allowsHome();
      await started.future;
      expect(identical(first, second), isTrue);
      expect(h.container.read(sessionScopeProvider).userId, isNull);
      release.complete();
      expect(await first, isTrue);
      expect(lookups, 1);
      expect(h.container.read(sessionScopeProvider).userId, h.first.id);
      expect(
        h.container.read(sessionControllerProvider),
        SessionStatus.signedOut,
      );
      expect(
        await h.container
            .read(pendingOperationJournalProvider)
            .visible(h.first.id),
        ['payment-one'],
      );
    },
  );

  test(
    'sign-in discards verification when the credential changes mid-request',
    () async {
      final h = await host(publishSignedIn: false);
      final started = Completer<void>();
      final release = Completer<void>();
      h.backend.beforeResponse = (_, uri) async {
        if (uri.path != '/auth/session') return;
        started.complete();
        await release.future;
      };
      final activation = h.container
          .read(playerSessionCheckProvider)
          .allowsHome();
      await started.future;
      await h.active.clearSession();
      release.complete();
      expect(await activation, isFalse);
      expect(h.container.read(sessionScopeProvider).userId, isNull);
      expect(
        h.container.read(sessionControllerProvider),
        SessionStatus.signedOut,
      );
    },
  );

  test('actual composition switches both ways, purges only old cache and restores only owning pending references', () async {
    DevOtpApi.debugPendingReferences[_first] = {'payment-one': true};
    DevOtpApi.debugPendingReferences[_second] = {'payment-two': true};
    final h = await host();
    await h.load();
    final oldCache = AccountJsonStore(h.cache, h.first.id);
    await oldCache.write('game/en/private', 'old-user-data');
    final now = DateTime.now();
    final day = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).toIso8601String().split('T').first;
    await oldCache.write(
      AccountGamePlayHistory.storageKey,
      jsonEncode({
        day: {'runner': const Duration(seconds: 90).inMicroseconds},
      }),
    );
    final retiredHistory = h.container.read(accountGamePlayHistoryProvider)!;
    await h.addSecond();
    final roster = await h.load();
    final secondId = roster.activeId;
    expect(secondId, isNot(h.first.id));
    expect(roster.accounts.length, 2);
    await expectLater(retiredHistory.readRecent(), throwsStateError);
    expect(
      (await h.container.read(accountGamePlayHistoryProvider)!.readRecent())
          .last
          .games,
      isEmpty,
    );
    expect(await oldCache.read('game/en/private'), isNull);
    final journal = h.container.read(pendingOperationJournalProvider);
    expect(await journal.references(h.first.id), ['payment-one']);
    expect(await journal.visible(h.first.id), isEmpty);
    expect(await journal.visible(secondId), ['payment-two']);
    final gameIndex = h.events.indexOf('game');
    expect(h.events.sublist(gameIndex, gameIndex + 3), ['game', 'web', 'push']);
    expect(h.events.indexOf('pending', gameIndex), greaterThan(gameIndex + 2));
    final secondCache = AccountJsonStore(h.cache, secondId);
    await secondCache.write('game/en/private', 'second-user-data');
    expect(
      await h.container.read(accountSessionsProvider)!.select(h.first.id),
      AccountSelectionResult.switched,
    );
    expect(h.container.read(sessionScopeProvider).userId, h.first.id);
    expect(
      (await h.container.read(accountGamePlayHistoryProvider)!.readRecent())
          .last
          .games,
      {'runner': const Duration(seconds: 90)},
    );
    expect(await journal.visible(h.first.id), ['payment-one']);
    expect(await journal.visible(secondId), isEmpty);
    expect(await journal.references(secondId), ['payment-two']);
    expect(await secondCache.read('game/en/private'), isNull);
  });

  test('push failure is durable and retried using that account credentials on activation', () async {
    final h = await host();
    await h.load();
    DevOtpApi.debugPushBoundAccounts.add(_first);
    DevOtpApi.debugPushUnbindFailures.add(_first);
    await h.addSecond();
    final retries = h.container.read(pushUnbindRetryProvider);
    expect(await retries.contains(h.first.id), isTrue);
    expect(DevOtpApi.debugPushBoundAccounts, contains(_first));
    DevOtpApi.debugPushUnbindFailures.remove(_first);
    await h.container.read(accountSessionsProvider)!.select(h.first.id);
    expect(await retries.contains(h.first.id), isFalse);
    expect(DevOtpApi.debugPushBoundAccounts, isNot(contains(_first)));
  });

  test('logout preserves pending journal; next verified sign-in removes only server-confirmed resolved references', () async {
    DevOtpApi.debugPendingReferences[_first] = {'payment-one': true};
    final h = await host();
    await h.load();
    final now = DateTime.now();
    final day = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).toIso8601String().split('T').first;
    await AccountJsonStore(h.playHistory, h.first.id).write(
      AccountGamePlayHistory.storageKey,
      jsonEncode({
        day: {'runner': const Duration(minutes: 2).inMicroseconds},
      }),
    );
    await h.container.read(accountMenuLogoutProvider)!();
    final journal = h.container.read(pendingOperationJournalProvider);
    expect(await journal.references(h.first.id), ['payment-one']);
    expect(await journal.visible(h.first.id), isEmpty);
    expect(
      h.container.read(sessionControllerProvider),
      SessionStatus.signedOut,
    );
    expect(h.container.read(sessionScopeProvider).userId, isNull);
    final next = MemorySessionCookieStore();
    await next.writeAll({
      _base.host: {'AuthToken': _login(_first)},
    });
    DevOtpApi.debugPendingReferences[_first]!['payment-one'] = false;
    await h.active.adoptDevelopmentSession(_base, next, canCommit: () => true);
    h.container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
    await h.load();
    expect(await journal.references(h.first.id), isEmpty);
    expect(
      (await h.container.read(accountGamePlayHistoryProvider)!.readRecent())
          .last
          .games,
      {'runner': const Duration(minutes: 2)},
    );
  });

  test('failed server logout retains verified identity, scope and pending visibility until Retry', () async {
    DevOtpApi.debugPendingReferences[_first] = {'payment-one': true};
    final h = await host();
    await h.load();
    final before = h.container.read(sessionScopeProvider);
    final oldCache = AccountJsonStore(h.cache, h.first.id);
    await oldCache.write('game/en/private', 'retain-until-confirmed');
    h.events.clear();
    var fail = true;
    h.backend.beforeResponse = (_, uri) async {
      if (fail && uri.path == '/auth/session/logout') {
        throw const SocketException('Controlled logout offline');
      }
    };
    final logout = h.container.read(accountMenuLogoutProvider)!;
    await expectLater(logout(), throwsA(isA<OfflineFailure>()));
    expect(h.events, isEmpty);
    expect(await oldCache.read('game/en/private'), 'retain-until-confirmed');
    expect(h.container.read(sessionControllerProvider), SessionStatus.signedIn);
    expect(h.container.read(sessionScopeProvider), before);
    expect(
      (await HttpDevSessionClient(h.active, _base).current()).id,
      h.first.id,
    );
    final journal = h.container.read(pendingOperationJournalProvider);
    expect(await journal.visible(h.first.id), ['payment-one']);
    fail = false;
    await logout();
    expect(
      h.container.read(sessionControllerProvider),
      SessionStatus.signedOut,
    );
    expect(await journal.visible(h.first.id), isEmpty);
    expect(await journal.references(h.first.id), ['payment-one']);
  });

  test('confirmed logout retries only local cleanup and does not resend revoked-session logout', () async {
    DevOtpApi.debugPendingReferences[_first] = {'payment-one': true};
    final h = await host();
    await h.load();
    expect(await h.container.read(accountLogoutPreflightProvider)!(), isTrue);
    var logoutRequests = 0;
    h.backend.beforeResponse = (_, uri) async {
      if (uri.path == '/auth/session/logout') logoutRequests++;
    };
    h.webCleanup.fail = true;
    final logout = h.container.read(accountMenuLogoutProvider)!;
    await expectLater(logout(), throwsStateError);
    expect(logoutRequests, 1);
    expect(h.container.read(accountLogoutCleanupProvider), isTrue);
    expect(h.container.read(sessionControllerProvider), SessionStatus.signedIn);
    await expectLater(logout(), throwsStateError);
    expect(logoutRequests, 1);
    h.webCleanup.fail = false;
    await logout();
    expect(logoutRequests, 1);
    expect(h.container.read(accountLogoutCleanupProvider), isFalse);
    expect(
      h.container.read(sessionControllerProvider),
      SessionStatus.signedOut,
    );
    expect(
      await h.container
          .read(pendingOperationJournalProvider)
          .references(h.first.id),
      ['payment-one'],
    );
  });

  test('confirmed logout never initializes a server bookmark read', () async {
    final h = await host(useServerBookmarks: true);
    await h.load();
    final requests = <String>[];
    h.backend.beforeResponse = (_, uri) async => requests.add(uri.path);

    await h.container.read(accountMenuLogoutProvider)!();

    expect(requests, contains('/auth/session/logout'));
    expect(requests, isNot(contains('/v1/games/account/bookmarks')));
    expect(
      h.container.read(sessionControllerProvider),
      SessionStatus.signedOut,
    );
    expect(h.container.read(sessionScopeProvider).userId, isNull);
  });

  test('cleanup Retry cannot erase credentials installed by an independent newer session', () async {
    final h = await host();
    await h.load();
    h.webCleanup.fail = true;
    final logout = h.container.read(accountMenuLogoutProvider)!;
    await expectLater(logout(), throwsStateError);
    final replacement = MemorySessionCookieStore();
    await replacement.writeAll({
      _base.host: {'AuthToken': _login(_second)},
    });
    await h.active.adoptDevelopmentSession(
      _base,
      replacement,
      canCommit: () => true,
    );
    h.webCleanup.fail = false;
    await expectLater(logout(), throwsA(isA<UnauthorizedFailure>()));
    expect(
      (await HttpDevSessionClient(h.active, _base).current()).contact,
      _second,
    );
  });

  testWidgets(
    'actual destination reaches Home after its own verified account-switch commit',
    (tester) async {
      final h = await host();
      await h.load();
      await h.addSecond();
      final roster = await h.load();
      // The Switch Account rows show the grouped phone (D-503).
      final firstContact = formatPhoneInput(
        roster.accounts
            .firstWhere((account) => account.id == h.first.id)
            .contact,
      );
      final router = GoRouter(
        initialLocation: '/account',
        routes: [
          GoRoute(path: '/home', builder: (_, _) => const SizedBox.expand()),
          GoRoute(path: '/account', builder: (_, _) => const SizedBox.expand()),
          GoRoute(
            path: '/account/switch',
            builder: (_, _) => const AccountDestinationScreen(
              AccountDestination.switchAccount,
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: h.container,
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (_, child) =>
                UiIdentityScope(routeName: 'account.fixture', child: child!),
          ),
        ),
      );
      unawaited(router.push<void>('/account/switch'));
      await tester.pumpAndSettle();
      expect(find.byType(AccountSwitcherSheet), findsOneWidget);
      await tester.tap(find.text(firstContact));
      await tester.pumpAndSettle();
      expect(h.container.read(sessionScopeProvider).userId, h.first.id);
      expect(router.routeInformationProvider.value.uri.path, '/home');
      expect(find.byType(AccountSwitcherSheet), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
