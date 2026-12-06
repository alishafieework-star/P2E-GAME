import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/app/auth_bindings.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/home_bindings.dart';
import 'package:mygame_p2e/app/lifecycle/dev_session_lifecycle.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/game_details_store.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/platform/session_recovery_store.dart';
import 'package:mygame_p2e/app/platform/transports.dart';
import 'package:mygame_p2e/app/platform/webview_data_cleanup.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/startup/startup_controller.dart';
import 'package:mygame_p2e/core/storage/memory_json_store.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/settings_password_otp.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

/// Only startup's entry precondition is supplied. Actual HTTP, root bindings,
/// router, controller, native editor and native WebView cleanup remain real.
class _VerifiedEntry extends StartupController {
  @override
  StartupState build() =>
      ref.watch(sessionControllerProvider) == SessionStatus.signedIn
      ? StartupState.ready
      : StartupState.entry;
}

class _ObservedCleanup implements WebViewDataCleanup {
  int calls = 0;
  @override
  Future<void> clear() async {
    calls++;
    await const NativeWebViewDataCleanup().clear();
  }
}

Finder _button(String id) =>
    find.byWidgetPredicate((w) => w is AppButton && w.elementId == id);
Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(_button(id));
  await tester.tap(_button(id));
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'actual Android deletion uses server ACK, native keyboard and shared native teardown',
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
      final config = AppConfig(
        environment: AppEnvironment.dev,
        fakeApiBase: base.toString(),
      );
      final cleanup = _ObservedCleanup();
      final overrides = [
        ...authBindings(config),
        ...homeBindings(config),
        startupControllerProvider.overrideWith(_VerifiedEntry.new),
        jsonHttpTransportProvider.overrideWithValue(transport),
        gameDetailsCacheStoreProvider.overrideWithValue(MemoryJsonStore()),
        sessionRecoveryStoreProvider.overrideWithValue(MemoryJsonStore()),
        webViewDataCleanupProvider.overrideWithValue(cleanup),
      ];
      final container = ProviderContainer(
        overrides: {for (final override in overrides) override.origin: override}
            .values
            .toList(),
      );
      addTearDown(container.dispose);
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      await container.read(devSessionLifecycleProvider(base)).restore(identity);
      final keep = container.listen(appRouterProvider, (_, _) {});
      addTearDown(keep.close);
      final router = keep.read();
      router.go(AccountDeletionLocations.settings);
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
      await _tap(tester, 'account.settings.delete');
      await _tap(tester, 'account.deletion.intro.primary');
      await _tap(tester, 'account.deletion.reason.continue');
      await _tap(tester, 'account.deletion.send');
      final editor = find.descendant(
        of: find.byKey(const ValueKey('account.deletion.code.editor')),
        matching: find.byType(EditableText),
      );
      await tester.tap(find.byType(SettingsPasswordOtp));
      await tester.pumpAndSettle();
      for (
        var i = 0;
        i < 40 && View.of(tester.element(editor)).viewInsets.bottom == 0;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.widget<EditableText>(editor).focusNode.hasFocus, isTrue);
      expect(
        View.of(tester.element(editor)).viewInsets.bottom,
        greaterThan(0),
        reason: 'This device run requires a real visible native keyboard.',
      );
      debugPrint('PHASE10_DELETION_NATIVE_KEYBOARD_OBSERVED');
      final nativeView = View.of(tester.element(editor));
      expect(
        tester.getRect(_button('account.deletion.submit')).bottom,
        lessThanOrEqualTo(
          (nativeView.physicalSize.height - nativeView.viewInsets.bottom) /
              nativeView.devicePixelRatio,
        ),
      );
      await tester.enterText(editor, 'P00000');
      await tester.pumpAndSettle();
      await _tap(tester, 'account.deletion.submit');
      expect(find.text('That Code doesn’t match.'), findsOneWidget);
      expect(container.read(sessionControllerProvider), SessionStatus.signedIn);
      expect(cleanup.calls, 0);
      await tester.enterText(editor, DevAccountDeletionApi.code);
      await tester.pumpAndSettle();
      await _tap(tester, 'account.deletion.submit');
      expect(find.text('Your account is deleted'), findsOneWidget);
      for (
        var i = 0;
        i < 200 &&
            container.read(accountDeletionCompletionProvider).status ==
                DeletionCompletionStatus.cleanupPending;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(
        container.read(accountDeletionCompletionProvider).status,
        DeletionCompletionStatus.complete,
      );
      expect(
        container.read(sessionControllerProvider),
        SessionStatus.signedOut,
      );
      expect(container.read(sessionScopeProvider).userId, isNull);
      expect(cleanup.calls, 1);
      debugPrint('PHASE10_DELETION_NATIVE_ACK_AND_TEARDOWN_OBSERVED');
      await _tap(tester, 'account.deletion.result.start');
      expect(router.state.uri.path, '/entry');
      expect(find.text('Your account is deleted'), findsNothing);
      final check = IoJsonTransport(cookies: MemorySessionCookieStore());
      addTearDown(check.close);
      final denied = await check.send(
        uri: base.resolve('auth/phone/password'),
        method: JsonMethod.post,
        body: {'phone': '+989120001111', 'password': DevOtpApi.phonePassword},
      );
      expect(denied.status, isNot(200));
      debugPrint('PHASE10_DELETION_NATIVE_RESULT_AUTH_RETURN_VERIFIED');
    },
  );
}
