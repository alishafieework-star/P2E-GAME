import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/one_time_code_adapter.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/startup/startup_controller.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/settings_password_field.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/settings_password_otp.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/settings_password_text_link.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/platform/one_time_code.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

class _Ready extends StartupController {
  @override
  StartupState build() => StartupState.ready;
}

class _ObservedSms implements OneTimeCodePort {
  int messages = 0;
  bool unavailable = false;
  @override
  Stream<OneTimeCodeEvent> listen({String? sender}) =>
      const PlatformOneTimeCode().listen(sender: sender).map((event) {
        if (event is OneTimeCodeMessage) messages++;
        if (event is OneTimeCodeUnavailable) unavailable = true;
        debugPrint('Native SMS event kind: ${event.runtimeType}');
        return event;
      });
}

Finder _button(String id) => find.byWidgetPredicate(
  (w) =>
      (w is AppButton && w.elementId == id) ||
      (w is SettingsPasswordTextLink && w.elementId == id),
);
Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(_button(id));
  await tester.tap(_button(id));
  await tester.pumpAndSettle();
}

Future<void> _edit(WidgetTester tester, String id, String value) async {
  final field = find.byWidgetPredicate(
    (w) => w is SettingsPasswordField && w.elementId == id,
  );
  await tester.ensureVisible(field);
  await tester.tap(field);
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(ValueKey('$id.editor')), value);
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android current-password and Phone recovery commit through the real local HTTP server',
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
      final sms = _ObservedSms();
      final container = ProviderContainer(
        overrides: [
          startupControllerProvider.overrideWith(_Ready.new),
          accountMenuGatewayProvider.overrideWithValue(
            HttpAccountMenuGateway(transport, base),
          ),
          accountPasswordGatewayProvider.overrideWithValue(
            HttpAccountPasswordGateway(transport, base),
          ),
          oneTimeCodePortProvider.overrideWithValue(sms),
          oneTimeCodeAccessProvider.overrideWithValue(
            const PlatformOneTimeCodeAccess(),
          ),
          accountPasswordSmsParserProvider.overrideWithValue(
            const DevOtpSmsFormat().read,
          ),
          accountPasswordSmsSenderProvider.overrideWithValue('+9810000001950'),
        ],
      );
      addTearDown(container.dispose);
      container.read(sessionScopeProvider.notifier).advance(identity.id);
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      final sub = container.listen(appRouterProvider, (_, _) {});
      addTearDown(sub.close);
      final router = sub.read();
      router.go(AccountPasswordLocations.security);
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
      unawaited(router.push<void>(AccountPasswordLocations.current));
      await tester.pumpAndSettle();
      await _edit(tester, 'account.password.current', DevOtpApi.phonePassword);
      expect(
        tester
            .widget<EditableText>(
              find.byKey(const ValueKey('account.password.current.editor')),
            )
            .obscureText,
        isTrue,
      );
      await _tap(tester, 'account.password.continue');
      await _edit(tester, 'account.password.new', 'NativePassword8!');
      await _edit(tester, 'account.password.confirm', 'NativePassword8!');
      await _tap(tester, 'account.password.submit');
      expect(find.text('Password changed'), findsOneWidget);
      debugPrint('Native current-password flow confirmed over HTTP');
      final old = await transport.send(
        uri: base.resolve('auth/phone/password'),
        method: JsonMethod.post,
        body: {'phone': '+989120001111', 'password': DevOtpApi.phonePassword},
      );
      expect(old.status, 422);
      unawaited(router.push<void>(AccountPasswordLocations.current));
      await tester.pumpAndSettle();
      await _tap(tester, 'account.password.forgot');
      await tester.tap(find.text('Phone (SMS)'));
      await tester.pumpAndSettle();
      await _tap(tester, 'account.password.continue');
      expect(find.text('Check Your Messages'), findsOneWidget);
      debugPrint('PHASE05_NATIVE_SMS_READY');
      for (var i = 0; i < 800 && sms.messages == 0 && !sms.unavailable; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final code = tester
          .widget<SettingsPasswordOtp>(find.byType(SettingsPasswordOtp))
          .controller;
      if (const bool.fromEnvironment('NATIVE_SMS_REQUIRED')) {
        expect(
          sms.messages,
          greaterThan(0),
          reason: 'A native SMS and system consent must complete for this run',
        );
      }
      if (sms.messages > 0) {
        expect(code.text, DevAccountPasswordApi.code);
        debugPrint('Native Phone SMS autofill observed');
      } else {
        debugPrint(
          'Native SMS unavailable or no message; verifying manual fallback',
        );
        await tester.enterText(
          find.byKey(const ValueKey('account.password.code.editor')),
          DevAccountPasswordApi.code,
        );
        await tester.pumpAndSettle();
      }
      await _tap(tester, 'account.password.submit');
      await _edit(tester, 'account.password.new', 'NativeRecovered9!');
      await _edit(tester, 'account.password.confirm', 'NativeRecovered9!');
      await _tap(tester, 'account.password.submit');
      expect(find.text('Password changed'), findsOneWidget);
      final check = IoJsonTransport(cookies: MemorySessionCookieStore());
      addTearDown(check.close);
      final signedIn = await check.send(
        uri: base.resolve('auth/phone/password'),
        method: JsonMethod.post,
        body: {'phone': '+989120001111', 'password': 'NativeRecovered9!'},
      );
      expect(signedIn.status, 200);
      expect(jsonDecode(signedIn.body), isA<Map>());
      debugPrint(
        'Native Phone recovery confirmed; new password signs in over HTTP',
      );
    },
  );
}
