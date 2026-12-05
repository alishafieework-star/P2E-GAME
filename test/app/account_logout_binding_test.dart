import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/app/auth_bindings.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/platform/users_api_provider.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/platform/transports.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:mygame_p2e/shared/tour/tour_replay.dart';
import 'package:p2e_design_system/design_system.dart';

import '../support/dev_session_http_client.dart';

const _config = AppConfig(
  environment: AppEnvironment.stage,
  remoteApiBase: 'https://player.example/api/users',
  remoteApiOrigin: 'https://player.example',
);
final _bind = UsersApiBind(_config.remoteApiBase, _config.remoteApiOrigin);
const _success = JsonHttpResponse(status: 200, body: '{"status":200}');

/// Scripted server boundary: no socket, cookie storage or real credentials.
final class _LogoutTransport implements JsonHttpTransport {
  final replies = <Future<JsonHttpResponse>>[];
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
    expect(uri.path, '/api/users/general/auth/Logout');
    expect(method, JsonMethod.post);
    expect(headers['x-player-auth'], '1');
    expect(headers['origin'], _config.remoteApiOrigin);
    expect(body, isNull);
    calls++;
    return replies.removeAt(0);
  }
}

void main() {
  test('development logout binding requires server confirmation before local cleanup', () async {
    DevOtpApi.debugReset();
    final login = DevOtpApi.handle(
      OtpApiRequest(
        method: 'POST',
        path: '/auth/phone/password',
        body: jsonEncode({
          'phone': '+989110001111',
          'password': DevOtpApi.phonePassword,
        }),
      ),
    );
    final token = Cookie.fromSetCookieValue(login.headers['set-cookie']!).value;
    final cookies = MemorySessionCookieStore();
    await cookies.writeAll({
      'development.example': {'AuthToken': token},
    });
    final backend = DevSessionHttpBackend();
    final transport = IoJsonTransport(
      cookies: cookies,
      clientFactory: () => DevSessionHttpClient(backend),
    );
    addTearDown(transport.close);
    const config = AppConfig(
      environment: AppEnvironment.dev,
      fakeApiBase: 'https://development.example/',
    );
    final container = ProviderContainer(
      overrides: [
        ...authBindings(config),
        jsonHttpTransportProvider.overrideWithValue(transport),
      ],
    );
    addTearDown(container.dispose);
    const profile = Profile(displayName: 'Active server account');
    container.read(profileSelectionProvider.notifier).apply(profile);
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
    expect(container.read(sessionScopeProvider).userId, isNull);
    final tourAccount = await container.read(
      tourReplaySessionIdentityProvider.future,
    );
    expect(tourAccount, DevOtpApi.identityForSession(token)!['id']);
    expect(container.read(tourReplayAccountProvider), tourAccount);
    final logout = container.read(accountMenuLogoutProvider)!;
    backend.beforeResponse = (_, uri) async {
      if (uri.path == '/auth/session/logout') {
        throw const SocketException('Controlled offline request');
      }
    };
    await expectLater(logout(), throwsA(isA<OfflineFailure>()));
    expect(container.read(sessionControllerProvider), SessionStatus.signedIn);
    expect(container.read(profileSelectionProvider), same(profile));
    expect(DevOtpApi.isValidSessionToken(token), isTrue);
    expect(
      (await cookies.readAll())['development.example']?['AuthToken'],
      token,
    );
    backend.beforeResponse = null;
    await logout();
    expect(backend.requests, 3);
    expect(DevOtpApi.isValidSessionToken(token), isFalse);
    expect(await cookies.readAll(), isEmpty);
    expect(container.read(sessionControllerProvider), SessionStatus.signedOut);
    expect(container.read(tourReplayAccountProvider), isNull);
    expect(container.read(profileSelectionProvider), isNull);
  });
  testWidgets(
    'existing confirmation retains route/account on failure and allows Retry',
    (tester) async {
      final transport = _LogoutTransport();
      final pending = Completer<JsonHttpResponse>();
      transport.replies.add(pending.future);
      var cleared = 0;
      final client = UsersApiClient(
        base: Uri.parse(_config.remoteApiBase),
        origin: _config.remoteApiOrigin,
        transport: transport,
        clearSession: () async => cleared++,
      );
      final container = ProviderContainer(
        overrides: [
          ...authBindings(_config),
          usersApiClientProvider(_bind).overrideWithValue(client),
          accountMenuDataProvider.overrideWith((_) async => null),
        ],
      );
      addTearDown(container.dispose);
      const profile = Profile(displayName: 'Current account');
      container.read(profileSelectionProvider.notifier).apply(profile);
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      final router = GoRouter(
        initialLocation: '/account/signout',
        routes: [
          GoRoute(
            path: '/account/signout',
            builder: (_, _) => const UiIdentityScope(
              routeName: 'account.signout',
              child: AccountDestinationScreen(AccountDestination.signout),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final s = AppLocalizations.of(
        tester.element(find.byType(AccountDestinationScreen)),
      );
      final exitControl = find.byWidgetPredicate(
        (widget) =>
            widget is AppButton &&
            widget.elementId == 'account.signout.sheet.primary',
      );
      await tester.tap(exitControl);
      await tester.pump();
      await tester.tap(exitControl);
      await tester.pump();
      expect(transport.calls, 1);
      pending.complete(const JsonHttpResponse(status: 503, body: ''));
      await tester.pumpAndSettle();
      expect(find.text(s.accountDetailError), findsOneWidget);
      expect(
        router.routeInformationProvider.value.uri.path,
        '/account/signout',
      );
      expect(container.read(sessionControllerProvider), SessionStatus.signedIn);
      expect(container.read(profileSelectionProvider), same(profile));
      expect(cleared, 0);
      transport.replies.add(Future.value(_success));
      await tester.tap(find.text(s.accountDetailExit));
      await tester.pumpAndSettle();
      expect(transport.calls, 2);
      expect(cleared, 1);
      expect(
        container.read(sessionControllerProvider),
        SessionStatus.signedOut,
      );
      expect(tester.takeException(), isNull);
    },
  );

  for (final (name, response, failure)
      in <(String, JsonHttpResponse?, AppFailure?)>[
        ('offline', null, const OfflineFailure()),
        ('timeout', null, const TimeoutFailure()),
        ('network', null, const NetworkFailure()),
        ('server', const JsonHttpResponse(status: 503, body: ''), null),
        (
          'rejected envelope',
          const JsonHttpResponse(status: 200, body: '{"status":400}'),
          null,
        ),
        (
          'malformed success',
          const JsonHttpResponse(status: 200, body: 'invalid'),
          null,
        ),
      ]) {
    test('$name retains account/client state until confirmed Retry', () async {
      final transport = _LogoutTransport();
      var cleared = 0;
      final client =
          UsersApiClient(
              base: Uri.parse(_config.remoteApiBase),
              origin: _config.remoteApiOrigin,
              transport: transport,
              clearSession: () async => cleared++,
            )
            ..registrationChallengeId = 'pending-challenge'
            ..changeTicket = 'pending-change'
            ..wireIdentifier = 'current-account'
            ..identifierExists = true
            ..canUseOtp = true;
      final container = ProviderContainer(
        overrides: [
          ...authBindings(_config),
          usersApiClientProvider(_bind).overrideWithValue(client),
        ],
      );
      addTearDown(container.dispose);
      const profile = Profile(displayName: 'Current account');
      container.read(profileSelectionProvider.notifier).apply(profile);
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      final logout = container.read(accountMenuLogoutProvider)!;
      // Queue errors immediately before the awaited call to avoid unhandled
      // asynchronous errors outside the request under test.
      transport.replies.add(
        failure == null ? Future.value(response!) : Future.error(failure),
      );
      await expectLater(logout(), throwsA(isA<AppFailure>()));
      expect(cleared, 0);
      expect(container.read(sessionControllerProvider), SessionStatus.signedIn);
      expect(container.read(profileSelectionProvider), same(profile));
      expect(client.registrationChallengeId, 'pending-challenge');
      expect(client.changeTicket, 'pending-change');
      expect(client.wireIdentifier, 'current-account');
      expect(client.identifierExists, isTrue);
      expect(client.canUseOtp, isTrue);

      final pending = Completer<JsonHttpResponse>();
      transport.replies.add(pending.future);
      final retry = logout();
      await Future<void>.delayed(Duration.zero);
      expect(cleared, 0);
      expect(container.read(sessionControllerProvider), SessionStatus.signedIn);
      expect(container.read(profileSelectionProvider), same(profile));
      pending.complete(_success);
      await retry;
      expect(transport.calls, 2);
      expect(cleared, 1);
      expect(
        container.read(sessionControllerProvider),
        SessionStatus.signedOut,
      );
      expect(container.read(profileSelectionProvider), isNull);
      expect(client.registrationChallengeId, isNull);
      expect(client.changeTicket, isNull);
      expect(client.wireIdentifier, isNull);
    });
  }
}
