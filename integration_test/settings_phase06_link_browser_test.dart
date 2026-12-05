import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/platform/linked_account_browser.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/startup/startup_controller.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart'
    show
        accountMenuGatewayProvider,
        accountOperationsProvider,
        accountLinkAuthorizationProvider;
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

class _Ready extends StartupController {
  @override
  StartupState build() => StartupState.ready;
}

class _ObservedBrowser implements AccountLinkBrowser {
  _ObservedBrowser(this.scenario);
  final String scenario;
  @override
  Future<AccountLinkBrowserSession> open(Uri url) async {
    final session = await const NativeLinkedAccountBrowser().open(url);
    // The owned-emulator host observes actual Custom Tab content and operates
    // only this mock page's button or native Back. No second HTTP client can
    // silently approve a page that the browser failed to display.
    const run = String.fromEnvironment('SETTINGS_LINK_BROWSER_RUN');
    if (!RegExp(r'^[a-f0-9]{32}$').hasMatch(run)) {
      await session.close();
      throw StateError('A current host verification run is required');
    }
    debugPrint('NATIVE_LINK_BROWSER_OPENED_${scenario}_$run');
    return session;
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  for (final scenario in ['approve', 'cancel', 'close']) {
    testWidgets(
      'Android isolated browser $scenario preserves operation and app account',
      (tester) async {
        DevOtpApi.debugReset();
        DevMissionsApi.debugReset();
        final server = await bindDevApiServer(
          port: 0,
          mediaBase: 'http://127.0.0.1:8788',
          loadAsset: (key) async {
            try {
              return await rootBundle.load(key);
            } catch (_) {
              return null;
            }
          },
        );
        addTearDown(() => server.close(force: true));
        final base = Uri.parse('http://127.0.0.1:${server.port}/');
        final transport = IoJsonTransport(cookies: MemorySessionCookieStore());
        addTearDown(transport.close);
        final login = await transport.send(
          uri: base.resolve('auth/phone/password'),
          method: JsonMethod.post,
          body: {'phone': '+989120001111', 'password': DevOtpApi.phonePassword},
        );
        expect(login.status, 200);
        final identity = await HttpDevSessionClient(transport, base).current();
        final gateway = HttpAccountMenuGateway(transport, base);
        final container = ProviderContainer(
          overrides: [
            startupControllerProvider.overrideWith(_Ready.new),
            accountLinkAuthorizationProvider.overrideWith((ref) {
              final scope = ref.watch(sessionScopeProvider);
              final adapter = HttpDevAccountLinkAuthorization(
                transport: transport,
                base: base,
                browser: _ObservedBrowser(scenario),
                current: () =>
                    ref.mounted && ref.read(sessionScopeProvider) == scope,
              );
              ref.onDispose(adapter.dispose);
              return adapter;
            }),
            accountMenuGatewayProvider.overrideWithValue(gateway),
            accountOperationsProvider.overrideWithValue(gateway),
          ],
        );
        addTearDown(container.dispose);
        container.read(sessionScopeProvider.notifier).advance(identity.id);
        container
            .read(sessionControllerProvider.notifier)
            .update(SessionStatus.signedIn);
        final subscription = container.listen(appRouterProvider, (_, _) {});
        addTearDown(subscription.close);
        final router = subscription.read();
        router.go('/account/linked-accounts');
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              routerConfig: router,
              theme: container.read(appDarkThemeProvider),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pumpAndSettle();

        Finder button(String id) => find.byWidgetPredicate(
          (widget) => widget is AppButton && widget.elementId == id,
        );
        final scope = container.read(sessionScopeProvider);
        await tester.tap(button('account.linked.add'));
        await tester.pumpAndSettle();
        await tester.tap(button('account.linked.choose.primary'));
        await tester.pump();
        const success = 'Steam linked. Progress and friends will sync.';
        for (var i = 0; i < 600; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          if (scenario == 'approve'
              ? find.text(success).evaluate().isNotEmpty
              : button('account.linked.choose.primary').evaluate().isEmpty) {
            break;
          }
        }
        if (scenario == 'approve') {
          expect(find.text(success), findsOneWidget);
          for (
            var i = 0;
            i < 100 &&
                find
                    .byKey(const ValueKey('account.linked.steam.disconnect'))
                    .evaluate()
                    .isEmpty;
            i++
          ) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(
            find.byKey(const ValueKey('account.linked.steam.disconnect')),
            findsOneWidget,
          );
        } else {
          expect(button('account.linked.choose.primary'), findsNothing);
          expect(find.text(success), findsNothing);
          expect(
            find.byKey(const ValueKey('account.linked.steam.disconnect')),
            findsNothing,
          );
          expect(button('account.linked.add'), findsOneWidget);
          expect(
            container.read(accountLinkAuthorizationProvider)!.pendingProviderId,
            isNull,
          );
        }
        final rows = (await gateway.load())['linkedAccounts'] as List;
        expect(
          rows.singleWhere((row) => row['id'] == 'steam')['connected'],
          scenario == 'approve',
        );
        expect(container.read(sessionScopeProvider), scope);
        expect(
          container.read(sessionControllerProvider),
          SessionStatus.signedIn,
        );
        debugPrint(
          'NATIVE_LINK_BROWSER_${scenario}_SERVER_AND_SESSION_CONFIRMED',
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
