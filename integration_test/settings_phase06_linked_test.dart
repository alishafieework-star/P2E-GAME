import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/startup/startup_controller.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart'
    show accountMenuGatewayProvider, accountOperationsProvider;
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

class _Ready extends StartupController {
  @override
  StartupState build() => StartupState.ready;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android Linked Accounts disconnect uses confirmed authenticated HTTP',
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

      expect(
        find.byKey(const ValueKey('account.linked.google.disconnect')),
        findsOneWidget,
      );
      final before = await gateway.load();
      final beforeRows = before['linkedAccounts'] as List;
      expect(
        beforeRows.where((row) => (row as Map)['connected'] == true),
        hasLength(3),
      );
      final scope = container.read(sessionScopeProvider);
      await tester.tap(
        find.byKey(const ValueKey('account.linked.google.disconnect')),
      );
      await tester.pumpAndSettle();
      Finder button(String id) => find.byWidgetPredicate(
        (widget) => widget is AppButton && widget.elementId == id,
      );
      await tester.tap(button('account.linked.disconnect.secondary'));
      await tester.pumpAndSettle();
      expect(
        ((await gateway.load())['linkedAccounts'] as List).first['connected'],
        isTrue,
      );
      await tester.tap(
        find.byKey(const ValueKey('account.linked.google.disconnect')),
      );
      await tester.pumpAndSettle();
      await tester.tap(button('account.linked.disconnect.primary'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('account.linked.google.disconnect')),
        findsNothing,
      );
      final after = await gateway.load();
      final rows = after['linkedAccounts'] as List;
      expect(rows.first['connected'], isFalse);
      expect(
        rows.where((row) => (row as Map)['connected'] == true),
        hasLength(2),
      );
      expect(container.read(sessionScopeProvider), scope);
      expect(container.read(sessionControllerProvider), SessionStatus.signedIn);
      debugPrint(
        'Native Linked Accounts: Cancel preserved state; explicit disconnect and actual cookie-authenticated HTTP readback passed; app session unchanged',
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
