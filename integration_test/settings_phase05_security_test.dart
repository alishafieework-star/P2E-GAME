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
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/settings_group.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/settings_password_field.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

class _Ready extends StartupController {
  @override
  StartupState build() => StartupState.ready;
}

Finder _row(String label) => find.widgetWithText(SettingsRow, label);
Finder _button(String id) => find.byWidgetPredicate(
  (widget) => widget is AppButton && widget.elementId == id,
);
Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android Devices and Two-step use actual HTTP and native keyboard',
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
      router.go('/account/security');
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
      final s = AppLocalizations.of(tester.element(_row('Devices')));
      await _tap(tester, _row(s.accountSettingsDevices));
      expect(router.state.uri.path, '/account/devices');
      await _tap(tester, _row('Chrome on Windows'));
      await _tap(tester, _button('account.devices.sign-out-session.cancel'));
      expect(find.text('Chrome on Windows'), findsOneWidget);
      await _tap(tester, _row('Chrome on Windows'));
      await _tap(tester, _button('account.devices.sign-out-session.confirm'));
      expect(find.text('Chrome on Windows'), findsNothing);
      expect((await gateway.load())['activeDeviceCount'], 2);
      debugPrint('Native session revocation confirmed over real HTTP');
      await _tap(tester, _row('Galaxy A71'));
      expect(router.state.uri.path, '/account/signout');
      await _tap(tester, find.text(s.accountDetailStay));
      expect(router.state.uri.path, '/account/devices');
      router.go('/account/security');
      await tester.pumpAndSettle();
      await _tap(tester, _row(s.accountFlowTwoStep));
      await _tap(tester, _row(s.accountFlowChangePassword));
      final field = find.byType(SettingsPasswordField);
      await _tap(tester, field);
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (MediaQuery.viewInsetsOf(tester.element(field)).bottom > 0) break;
      }
      expect(
        MediaQuery.viewInsetsOf(tester.element(field)).bottom,
        greaterThan(0),
      );
      await tester.pumpAndSettle();
      final fieldContext = tester.element(field);
      final keyboardTop =
          MediaQuery.sizeOf(fieldContext).height -
          MediaQuery.viewInsetsOf(fieldContext).bottom;
      expect(tester.getBottomLeft(field).dy, lessThan(keyboardTop));
      expect(
        tester
            .widget<AppButton>(_button('account.two-step.password.continue'))
            .onPressed,
        isNull,
      );
      debugPrint('PHASE05_TWO_STEP_NATIVE_KEYBOARD_READY');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 8)),
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await _tap(tester, _button('account.two-step.password.cancel'));
      await _tap(tester, _row(s.accountTwoStepTurnOff));
      await _tap(tester, _button('account.two-step.confirm-off.cancel'));
      expect((await gateway.load())['twoStepVerification'], isTrue);
      await _tap(tester, _row(s.accountTwoStepTurnOff));
      await _tap(tester, _button('account.two-step.confirm-off.confirm'));
      expect(router.state.uri.path, '/account/two-step');
      expect(find.text(s.accountSettingsOff), findsOneWidget);
      expect((await gateway.load())['twoStepVerification'], isFalse);
      expect(_row(s.accountFlowChangePassword), findsNothing);
      debugPrint(
        'Native Two-step Off confirmed over real HTTP on original page',
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
