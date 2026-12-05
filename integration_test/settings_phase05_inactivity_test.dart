import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/home_bindings.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/platform/transports.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/startup/startup_controller.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_inactivity_sheet.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/settings_group.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

class _Ready extends StartupController {
  @override
  StartupState build() => StartupState.ready;
}

/// Explicit client result-loss fixture after a real confirmed HTTP commit.
/// This is not a fabricated server success or a claim of a dropped TCP packet.
class _LostOnce implements AccountOperations {
  _LostOnce(this.gateway);
  final HttpAccountMenuGateway gateway;
  final assignments = <AccountMenuData>[];
  @override
  Future<void> submit(
    AccountOperation operation,
    AccountMenuData values,
  ) async {
    expect(operation, AccountOperation.setDeviceInactivity);
    assignments.add(values);
    await gateway.submit(operation, values);
    if (assignments.length == 1) {
      throw StateError('Diagnostic client result loss after HTTP commit');
    }
  }
}

Finder button(String id) =>
    find.byWidgetPredicate((w) => w is AppButton && w.elementId == id);
Finder row() => find.byWidgetPredicate(
  (w) => w is SettingsRow && w.elementId == 'account.devices.inactivity',
);
Finder option(int months) => find.byWidgetPredicate(
  (w) =>
      w is AppRadio<int> &&
      w.elementId == 'account.devices.inactivity.option-$months',
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android inactivity Cancel and committed-result-loss Retry require authenticated readback',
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
      final io = IoJsonTransport(cookies: MemorySessionCookieStore());
      addTearDown(io.close);
      expect(
        (await io.send(
          uri: base.resolve('auth/phone/password'),
          method: JsonMethod.post,
          body: {'phone': '+989120001111', 'password': DevOtpApi.phonePassword},
          timeout: const Duration(seconds: 30),
        )).status,
        200,
      );
      final identity = await HttpDevSessionClient(io, base).current();
      final gateway = HttpAccountMenuGateway(io, base);
      final initial = await gateway.load();
      final deviceCount = (initial['devices'] as List).length;
      final operations = _LostOnce(gateway);
      final container = ProviderContainer(
        overrides: [
          ...homeBindings(
            AppConfig(
              environment: AppEnvironment.dev,
              backendMode: BackendMode.fake,
              fakeApiBase: base.toString(),
              fakeMediaBase: 'http://127.0.0.1:8788',
            ),
          ).where((override) => override.origin != accountOperationsProvider),
          jsonHttpTransportProvider.overrideWithValue(io),
          accountOperationsProvider.overrideWithValue(operations),
          startupControllerProvider.overrideWith(_Ready.new),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
      container.read(sessionScopeProvider.notifier).advance(identity.id);
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      final scope = container.read(sessionScopeProvider);
      final subscription = container.listen(appRouterProvider, (_, _) {});
      addTearDown(subscription.close);
      final router = subscription.read();
      router.go('/account');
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
      Future<void> until(bool Function() done) async {
        for (var i = 0; i < 150 && !done(); i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(done(), isTrue);
      }

      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await until(() => container.read(accountMenuDataProvider).value != null);
      router.push<void>('/account/devices');
      await until(() => row().evaluate().isNotEmpty);
      await tester.pumpAndSettle();
      expect(tester.widget<SettingsRow>(row()).value, '6 months');
      await tap(row());
      await until(
        () => find.byType(AccountInactivitySheet).evaluate().isNotEmpty,
      );
      await tap(option(1));
      await tap(button('account.devices.inactivity.cancel'));
      expect((await gateway.load())['inactivitySignOutMonths'], 6);
      expect(operations.assignments, isEmpty);
      debugPrint('INACTIVITY_NATIVE_CANCEL_DISCARDED_DRAFT_WITHOUT_WRITE');
      await tap(row());
      await until(
        () => find.byType(AccountInactivitySheet).evaluate().isNotEmpty,
      );
      await tap(option(3));
      final s = AppLocalizations.of(
        tester.element(find.byType(AccountInactivitySheet)),
      );
      await tap(button('account.devices.inactivity.save'));
      await until(
        () =>
            button('account.devices.inactivity.save').evaluate().isNotEmpty &&
            tester
                    .widget<AppButton>(
                      button('account.devices.inactivity.save'),
                    )
                    .label ==
                s.accountDetailRetry &&
            tester
                    .widget<AppButton>(
                      button('account.devices.inactivity.save'),
                    )
                    .onPressed !=
                null,
      );
      expect((await gateway.load())['inactivitySignOutMonths'], 3);
      expect(find.byType(AccountInactivitySheet), findsOneWidget);
      expect(
        tester
            .widget<AppRadioGroup<int>>(find.byType(AppRadioGroup<int>))
            .value,
        3,
      );
      await tap(button('account.devices.inactivity.save'));
      await until(() => find.byType(AccountInactivitySheet).evaluate().isEmpty);
      await tester.pumpAndSettle();
      final confirmed = await gateway.load();
      expect(confirmed['inactivitySignOutMonths'], 3);
      expect(tester.widget<SettingsRow>(row()).value, '3 months');
      expect(operations.assignments, [
        {'months': 3},
        {'months': 3},
      ]);
      expect((confirmed['devices'] as List).length, deviceCount);
      expect(container.read(sessionScopeProvider), scope);
      expect(container.read(sessionControllerProvider), SessionStatus.signedIn);
      expect((await HttpDevSessionClient(io, base).current()).id, identity.id);
      expect(tester.takeException(), isNull);
      debugPrint(
        'INACTIVITY_NATIVE_RETRY_CONFIRMED_POLICY_READBACK_NO_LOCAL_SESSION_EXPIRY',
      );
    },
  );
}
