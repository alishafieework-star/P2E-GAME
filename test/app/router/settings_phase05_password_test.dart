import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/startup/startup_controller.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/settings_password_field.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/settings_group.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/platform/one_time_code.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/dev_session_http_client.dart';
import '../../support/product_capture.dart';

import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/settings_password_text_link.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/settings_password_otp.dart';

class _Ready extends StartupController {
  @override
  StartupState build() => StartupState.ready;
}

class _Sms implements OneTimeCodePort, OneTimeCodeAccess {
  final events = StreamController<OneTimeCodeEvent>.broadcast();
  int listens = 0, cancelled = 0, requests = 0;
  bool grantedValue = true;
  @override
  Future<bool> granted() async => grantedValue;
  @override
  Future<bool> request() async {
    requests++;
    return grantedValue;
  }

  @override
  Stream<OneTimeCodeEvent> listen({String? sender}) {
    listens++;
    return events.stream
        .transform(
          StreamTransformer<OneTimeCodeEvent, OneTimeCodeEvent>.fromHandlers(),
        )
        .asBroadcastStream(
          onCancel: (subscription) {
            cancelled++;
            subscription.cancel();
          },
        );
  }
}

Future<
  ({
    GoRouter router,
    ProviderContainer container,
    DevSessionHttpBackend backend,
    _Sms sms,
  })
>
_open(
  WidgetTester tester, {
  Size size = const Size(402, 874),
  double scale = 1,
  Locale locale = const Locale('en'),
  _Sms? sms,
  Future<bool> Function(BuildContext)? explanation,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 54, bottom: 12);
  tester.view.viewPadding = const FakeViewPadding(top: 54, bottom: 12);
  addTearDown(tester.view.reset);
  DevOtpApi.debugReset();
  DevMissionsApi.debugReset();
  final login = DevOtpApi.handle(
    OtpApiRequest(
      method: 'POST',
      path: '/auth/phone/password',
      body: jsonEncode({
        'phone': '+989120001111',
        'password': DevOtpApi.phonePassword,
      }),
    ),
  );
  expect(login.status, 200);
  final token = Cookie.fromSetCookieValue(login.headers['set-cookie']!).value;
  final base = Uri.parse('https://password.test/');
  final cookies = MemorySessionCookieStore();
  await cookies.writeAll({
    base.host: {'AuthToken': token},
  });
  final backend = DevSessionHttpBackend();
  final transport = IoJsonTransport(
    cookies: cookies,
    clientFactory: () => DevSessionHttpClient(backend),
  );
  addTearDown(transport.close);
  final port = sms ?? _Sms();
  addTearDown(port.events.close);
  final container = ProviderContainer(
    overrides: [
      startupControllerProvider.overrideWith(_Ready.new),
      accountMenuGatewayProvider.overrideWithValue(
        HttpAccountMenuGateway(transport, base),
      ),
      accountPasswordGatewayProvider.overrideWithValue(
        HttpAccountPasswordGateway(transport, base),
      ),
      profileProvider.overrideWith(
        (_) async =>
            const Profile(displayName: 'Player', username: 'test_player'),
      ),
      accountPasswordSmsParserProvider.overrideWithValue(
        const DevOtpSmsFormat().read,
      ),
      accountPasswordSmsSenderProvider.overrideWithValue('+9810000001950'),
      oneTimeCodePortProvider.overrideWithValue(port),
      oneTimeCodeAccessProvider.overrideWithValue(port),
      if (explanation != null)
        accountPasswordSmsExplanationProvider.overrideWithValue(explanation),
    ],
  );
  addTearDown(container.dispose);
  container
      .read(sessionScopeProvider.notifier)
      .advance(DevOtpApi.identityForSession(token)!['id']);
  container
      .read(sessionControllerProvider.notifier)
      .update(SessionStatus.signedIn);
  final subscription = container.listen(appRouterProvider, (_, _) {});
  addTearDown(subscription.close);
  final router = subscription.read();
  router.go(AccountPasswordLocations.security);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => RepaintBoundary(
          key: const ValueKey('password.capture'),
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: true,
              textScaler: TextScaler.linear(scale),
            ),
            child: child!,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final changePasswordRow = find.byWidgetPredicate(
    (widget) =>
        widget is SettingsRow &&
        widget.elementId == 'account.security.change-password',
  );
  await tester.ensureVisible(changePasswordRow);
  await tester.tap(changePasswordRow);
  await tester.pumpAndSettle();
  return (router: router, container: container, backend: backend, sms: port);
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

Future<void> _capture(WidgetTester tester, String name, String source) =>
    captureProductEvidence(
      tester,
      find.byKey(const ValueKey('password.capture')),
      name,
      configuration: {
        'source': source,
        'locale': 'en',
        'brightness': 'dark',
        'textScale': 1,
      },
    );

void main() {
  testWidgets(
    'current password -> new password -> confirmed host toast, with retry after a lost response',
    (tester) async {
      final h = await _open(tester);
      await _capture(tester, 'phase05-password-current', '23168:229543');
      await tester.tap(find.byType(SettingsPasswordField));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 331);
      await tester.pumpAndSettle();
      await _capture(
        tester,
        'phase05-password-current-keyboard',
        '23168:229592',
      );
      await _edit(tester, 'account.password.current', 'wrong');
      await _tap(tester, 'account.password.continue');
      expect(
        find.text('That password is not correct. Try again.'),
        findsOneWidget,
      );
      await _edit(tester, 'account.password.current', DevOtpApi.phonePassword);
      await _tap(tester, 'account.password.continue');
      expect(
        h.router.routerDelegate.currentConfiguration.last.matchedLocation,
        AccountPasswordLocations.newPassword,
      );
      await _edit(tester, 'account.password.new', 'NewPassword9!');
      await _edit(tester, 'account.password.confirm', 'NewPassword9!');
      await _capture(tester, 'phase05-password-new', '23168:229737');
      var lost = false;
      h.backend.afterResponse = (uri, result) async {
        if (uri.path.endsWith('/commit') && !lost && result.status == 200) {
          lost = true;
          throw const SocketException('Controlled lost response');
        }
      };
      await _tap(tester, 'account.password.submit');
      expect(lost, isTrue);
      expect(
        h.router.routerDelegate.currentConfiguration.last.matchedLocation,
        AccountPasswordLocations.newPassword,
      );
      expect(h.container.read(accountPasswordSuccessProvider), 0);
      expect(find.byType(SettingsPasswordField), findsNWidgets(2));
      await _tap(tester, 'account.password.submit');
      tester.view.viewInsets = const FakeViewPadding();
      await tester.pumpAndSettle();
      expect(
        h.router.routerDelegate.currentConfiguration.last.matchedLocation,
        AccountPasswordLocations.security,
      );
      expect(find.text('Password changed'), findsOneWidget);
      expect(h.sms.listens, 0);
      await _capture(tester, 'phase05-password-changed', '23168:229791');
      expect(DevOtpApi.passwords['+989120001111'], 'NewPassword9!');
      expect(
        h.container.read(accountPasswordControllerProvider).ticket,
        isNull,
      );
    },
  );
  testWidgets(
    'Email recovery, wrong code, manual verification and Back discard the flow without SMS',
    (tester) async {
      final h = await _open(tester);
      await _tap(tester, 'account.password.forgot');
      await _capture(tester, 'phase05-password-reset', '23168:229642');
      await _tap(tester, 'account.password.continue');
      expect(find.text('Check Your Inbox'), findsOneWidget);
      expect(h.sms.listens, 0);
      expect(h.sms.requests, 0);
      tester.view.viewInsets = const FakeViewPadding(bottom: 331);
      await tester.pumpAndSettle();
      final otp = tester.widget<SettingsPasswordOtp>(
        find.byType(SettingsPasswordOtp),
      );
      await tester.enterText(find.byType(EditableText), 'P46883');
      await tester.pumpAndSettle();
      await _capture(tester, 'phase05-password-email', '23168:229685');
      await _tap(tester, 'account.password.submit');
      expect(
        find.text('That code is not correct. Please try again.'),
        findsOneWidget,
      );
      await tester.enterText(
        find.byType(EditableText),
        DevAccountPasswordApi.code,
      );
      await tester.pumpAndSettle();
      expect(otp.controller.text, DevAccountPasswordApi.code);
      var lostVerification = false;
      h.backend.afterResponse = (uri, response) async {
        if (uri.path.endsWith('/verify') &&
            response.status == 200 &&
            !lostVerification) {
          lostVerification = true;
          throw const SocketException('Controlled lost verification response');
        }
      };
      await _tap(tester, 'account.password.submit');
      expect(lostVerification, isTrue);
      expect(
        h.router.routerDelegate.currentConfiguration.last.matchedLocation,
        AccountPasswordLocations.verify,
      );
      expect(
        h.container.read(accountPasswordControllerProvider).ticket,
        isNull,
      );
      await _tap(tester, 'account.password.submit');
      expect(
        h.router.routerDelegate.currentConfiguration.last.matchedLocation,
        AccountPasswordLocations.newPassword,
      );
      h.router.pop();
      await tester.pumpAndSettle();
      expect(
        h.container.read(accountPasswordControllerProvider).ticket,
        isNull,
      );
      expect(DevOtpApi.passwords['+989120001111'], isNull);
    },
  );
  testWidgets(
    'Phone consent denial preserves manual entry and switching to Email stops capture',
    (tester) async {
      final sms = _Sms()..grantedValue = false;
      var explanations = 0;
      final h = await _open(
        tester,
        sms: sms,
        explanation: (_) async {
          explanations++;
          return false;
        },
      );
      await _tap(tester, 'account.password.forgot');
      await tester.tap(find.text('Phone (SMS)'));
      await tester.pumpAndSettle();
      await _tap(tester, 'account.password.continue');
      expect(explanations, 1);
      expect(sms.requests, 0);
      expect(sms.listens, 0);
      expect(find.text('Check Your Messages'), findsOneWidget);
      tester.view.viewInsets = const FakeViewPadding(bottom: 331);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'P46883');
      await tester.pumpAndSettle();
      await _capture(tester, 'phase05-password-phone', '23168:229711');
      await _tap(tester, 'account.password.alternate');
      expect(find.text('Check Your Inbox'), findsOneWidget);
      expect(
        h.container
            .read(accountPasswordControllerProvider)
            .challenge!
            .channel
            .name,
        'email',
      );
      expect(sms.listens, 0);
    },
  );
  testWidgets(
    'active Phone receives only extracted SMS code; late Phone events cannot fill Email',
    (tester) async {
      final h = await _open(tester);
      await _tap(tester, 'account.password.forgot');
      await tester.tap(find.text('Phone (SMS)'));
      await tester.pumpAndSettle();
      await _tap(tester, 'account.password.continue');
      expect(h.sms.listens, 1);
      h.sms.events.add(const OneTimeCodeMessage('MyGame code: P12345'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SettingsPasswordOtp>(find.byType(SettingsPasswordOtp))
            .controller
            .text,
        'P12345',
      );
      await _tap(tester, 'account.password.alternate');
      h.sms.events.add(const OneTimeCodeMessage('MyGame code: P99999'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SettingsPasswordOtp>(find.byType(SettingsPasswordOtp))
            .controller
            .text,
        'P',
      );
      expect(h.sms.cancelled, 1);
    },
  );
  testWidgets('an OS SMS stream error keeps manual verification available', (
    tester,
  ) async {
    final h = await _open(tester);
    await _tap(tester, 'account.password.forgot');
    await tester.tap(find.text('Phone (SMS)'));
    await tester.pumpAndSettle();
    await _tap(tester, 'account.password.continue');
    h.sms.events.addError(StateError('Controlled OS stream failure'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final codeController = tester
        .widget<SettingsPasswordOtp>(find.byType(SettingsPasswordOtp))
        .controller;
    await tester.tap(find.byType(AppOtpCell).first);
    await tester.pumpAndSettle();
    expect(codeController.selection.extentOffset, 1);
    tester.testTextInput.updateEditingValue(
      codeController.value.replaced(codeController.selection, '1'),
    );
    await tester.pumpAndSettle();
    expect(codeController.text, 'P1');
    await tester.enterText(find.byType(EditableText), 'P2345');
    await tester.tap(find.byType(AppOtpCell).at(2));
    await tester.pumpAndSettle();
    tester.testTextInput.updateEditingValue(
      codeController.value.replaced(codeController.selection, '1'),
    );
    await tester.pumpAndSettle();
    expect(codeController.text, 'P21345');
    expect(codeController.selection.extentOffset, 3);
    await tester.enterText(
      find.byType(EditableText),
      DevAccountPasswordApi.code,
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'account.password.submit');
    expect(
      h.router.routerDelegate.currentConfiguration.last.matchedLocation,
      AccountPasswordLocations.newPassword,
    );
  });
  testWidgets(
    'returning from a pending SMS explanation after Cancel sends no request',
    (tester) async {
      final decision = Completer<bool>();
      var explanations = 0, requests = 0;
      final h = await _open(
        tester,
        sms: _Sms()..grantedValue = false,
        explanation: (_) {
          explanations++;
          return decision.future;
        },
      );
      h.backend.beforeResponse = (_, uri) async {
        if (uri.path.endsWith('/request')) requests++;
      };
      await _tap(tester, 'account.password.forgot');
      await tester.tap(find.text('Phone (SMS)'));
      await tester.pumpAndSettle();
      await tester.tap(_button('account.password.continue'));
      await tester.pump();
      expect(explanations, 1);
      h.router.pop();
      decision.complete(true);
      await tester.pumpAndSettle();
      expect(requests, 0);
      expect(h.sms.requests, 0);
      expect(h.sms.listens, 0);
    },
  );
  for (final locale in [const Locale('en'), const Locale('fa')]) {
    testWidgets('password sheets and new form fit 320px 2x $locale', (
      tester,
    ) async {
      final h = await _open(
        tester,
        size: const Size(320, 640),
        scale: 2,
        locale: locale,
      );
      await _edit(tester, 'account.password.current', DevOtpApi.phonePassword);
      await _tap(tester, 'account.password.continue');
      await _edit(tester, 'account.password.new', 'NewPassword9!');
      await _edit(tester, 'account.password.confirm', 'NewPassword9!');
      await tester.ensureVisible(_button('account.password.submit'));
      expect(tester.takeException(), isNull);
      h.router.pop();
      await tester.pumpAndSettle();
    });
  }
}
