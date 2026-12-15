import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/auth/auth.dart';
import 'package:mygame_p2e/shared/platform/one_time_code.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/auth_harness.dart';
import '../../support/persian_auth_home_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';

void main() {
  testWidgets('Persian OTP accepts mixed-script paste and localizes the form', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await _showOtp(
      tester,
      destination: '09123456789',
      locale: 'fa',
      prefix: 'P-',
      codeLength: 5,
    );
    expect(find.text('پیامک‌هایت را ببین'), findsOneWidget);
    expect(find.text('۰۱:۳۴'), findsOneWidget);
    final editor = find.byKey(const ValueKey('auth.otp.code.editor'));
    await tester.enterText(editor, 'p-۵00۶۹');
    await tester.pump();

    expect(tester.widget<TextField>(editor).controller!.text, 'P50069');
    // D-498: the cells show Persian digits; the value stays ASCII.
    final cells = tester
        .widgetList<AppOtpCell>(find.byType(AppOtpCell))
        .map((cell) => cell.value)
        .toList();
    expect(cells, ['P', '۵', '۰', '۰', '۶', '۹']);
    final verify = tester.widget<AppButton>(
      find.byKey(const ValueKey('auth.otp.verify')),
    );
    expect(verify.label, 'تأیید شماره موبایل');
    expect(verify.onPressed, isNotNull);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  for (final locale in ['en', 'fa']) {
    testWidgets('local registration from OTP reaches Home in $locale', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      final strings = lookupAppLocalizations(Locale(locale));
      DevOtpApi.debugReset();
      await _showOtp(
        tester,
        destination: '09123456789',
        locale: locale,
        useLocalSetup: true,
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AuthOtpScreen)),
      );
      final router = container.read(appRouterProvider);
      Future<void> press(String key) async {
        final button = find.byKey(ValueKey(key));
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pump();
      }

      await tester.enterText(
        find.byKey(const ValueKey('auth.otp.code.editor')),
        locale == 'fa' ? 'P۱۲۳۴۵' : 'P12345',
      );
      await tester.pump();
      await press('auth.otp.verify');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 500));
      expect(router.state.uri.path, '/entry/username');
      await tester.enterText(
        find.byKey(
          const ValueKey('auth.username.field.editor'),
          skipOffstage: false,
        ),
        locale == 'fa' ? 'Nova513' : 'Nova512',
      );
      await tester.pump();
      await tester.pump(HtmlJourneyTokens.unCheckMs);
      await tester.pumpAndSettle();
      expect(find.text(strings.authUsernameAvailable), findsOneWidget);
      await press('auth.username.page.next');
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/entry/create-password');
      for (final field in ['password', 'confirm']) {
        await tester.enterText(
          find.byKey(
            ValueKey('auth.create.$field.editor'),
            skipOffstage: false,
          ),
          'NovaPassword12!',
        );
        await tester.pump();
      }
      await press('auth.create.submit');
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/entry/avatar');
      await press('auth.avatar.more');
      await tester.pumpAndSettle();
      expect(find.text(strings.authAvatarAll), findsOneWidget);
      Navigator.of(tester.element(find.byType(AppSheet))).pop();
      await tester.pumpAndSettle();
      await press('auth.avatar.page.next');
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/entry/notifications');
      await tester.tap(find.text(strings.authNotifyLater));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/entry/all-set');
      final play = find.text(strings.authStartPlaying);
      await tester.ensureVisible(play);
      await tester.tap(play);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(router.state.uri.path, '/home');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('six-cell OTP accepts mixed digits in $locale', (tester) async {
      addTearDown(tester.view.reset);
      final repository = _RecordingOtpRepository();
      await _showOtp(
        tester,
        destination: '09123456789',
        locale: locale,
        repository: repository,
      );
      final editor = find.byKey(const ValueKey('auth.otp.code.editor'));
      await tester.enterText(editor, 'p۱2٣۴5');
      await tester.pump();
      expect(tester.widget<TextField>(editor).controller!.text, 'P12345');
      await capturePersianAuthHome(tester, 'otp-$locale-dark-402-1x');
      await tester.tap(find.byKey(const ValueKey('auth.otp.verify')));
      await tester.pump();
      expect(repository.codes, ['P12345']);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });
  }

  testWidgets('empty OTP shows the countdown and a disabled verify button', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await _showOtp(tester, destination: '09123456789');
    expect(find.text('Check Your Messages'), findsOneWidget);
    expect(find.textContaining('09123456789'), findsOneWidget);
    expect(find.text('01:34'), findsOneWidget);
    expect(
      tester
          .widget<AppButton>(find.byKey(const ValueKey('auth.otp.verify')))
          .onPressed,
      isNull,
    );
    expect(find.text('Resend code'), findsNothing);
  });

  testWidgets(
    'six characters enable verify; lowercase continues registration',
    (tester) async {
      addTearDown(tester.view.reset);
      await _showOtp(tester, destination: '09123456789', contract: true);
      await tester.enterText(
        find.byKey(const ValueKey('auth.otp.code.editor')),
        'P00000',
      );
      await tester.pump();
      expect(
        tester
            .widget<AppButton>(find.byKey(const ValueKey('auth.otp.verify')))
            .onPressed,
        isNotNull,
      );
      await tester.tap(find.byKey(const ValueKey('auth.otp.verify')));
      await tester.pump();
      expect(
        find.text('That code is not correct. Please try again.'),
        findsOneWidget,
      );
      expect(find.text('P'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('auth.otp.code.editor')),
        'p12345',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('auth.otp.verify')));
      await tester.pump();
      expect(find.text('Check Your Messages'), findsOneWidget);
      expect(find.byKey(const ValueKey('home.page')), findsNothing);
      expect(find.text('P'), findsNothing);
      await tester.pump(const Duration(milliseconds: 899));
      expect(find.text('Check Your Messages'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Choose a Username'), findsOneWidget);
      expect(find.byKey(const ValueKey('home.page')), findsNothing);
    },
  );

  testWidgets('an SMS code fills the field and continues', (tester) async {
    addTearDown(tester.view.reset);
    final sms = _ScriptedSms();
    await _showOtp(
      tester,
      destination: '09123456789',
      contract: true,
      sms: sms,
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AuthOtpScreen)),
    );
    container.read(otpCodeListenerProvider.notifier).arm();
    sms.add('MyGame code: p12345 sGxh8WblRwI');
    await tester.pump();
    expect(find.text('P'), findsNothing);
    expect(find.byKey(const ValueKey('home.page')), findsNothing);
    await tester.pump(const Duration(milliseconds: 900));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Choose a Username'), findsOneWidget);
    expect(find.byKey(const ValueKey('home.page')), findsNothing);
  });

  testWidgets('Backspace deletes the tapped cell', (tester) async {
    addTearDown(tester.view.reset);
    await _showOtp(
      tester,
      destination: '09123456789',
      prefix: 'P-',
      codeLength: 5,
    );
    final editor = find.byKey(const ValueKey('auth.otp.code.editor'));
    await tester.enterText(editor, 'P6459');
    await tester.pumpAndSettle();
    final controller = tester.widget<TextField>(editor).controller!;
    await tester.tapAt(
      tester.getCenter(find.byKey(const ValueKey('auth.otp.code.cell.4'))),
    );
    await tester.pumpAndSettle();
    expect(
      controller.selection,
      const TextSelection(baseOffset: 4, extentOffset: 5),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pumpAndSettle();
    expect(controller.text, 'P645');
  });

  testWidgets('clearing a player code reopens the text keyboard', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await _showOtp(
      tester,
      destination: '09123456789',
      prefix: 'P-',
      codeLength: 5,
    );
    final editor = find.byKey(const ValueKey('auth.otp.code.editor'));
    // The keyboard type of the connection that is open now: Android reads it
    // only when a client is set.
    String opened() {
      final call = tester.testTextInput.log.lastWhere(
        (call) => call.method == 'TextInput.setClient',
      );
      final config = (call.arguments as List<Object?>)[1]! as Map;
      return (config['inputType']! as Map)['name']! as String;
    }

    await tester.showKeyboard(editor);
    await tester.pump();
    expect(opened(), 'TextInputType.text');
    await tester.enterText(editor, 'P95653');
    await tester.pumpAndSettle();
    expect(opened(), 'TextInputType.number');
    await tester.enterText(editor, '');
    await tester.pumpAndSettle();
    expect(opened(), 'TextInputType.text');
  });

  testWidgets('a player code uses one letter and five digits', (tester) async {
    addTearDown(tester.view.reset);
    await _showOtp(
      tester,
      destination: '09123456789',
      prefix: 'P-',
      codeLength: 5,
    );
    expect(find.text('P-'), findsNothing);
    expect(find.text('P'), findsNothing);
    expect(find.text('p'), findsNothing);
    await tester.enterText(
      find.byKey(const ValueKey('auth.otp.code.editor')),
      'p5006',
    );
    await tester.pump();
    expect(find.text('p'), findsNothing);
    expect(find.text('P'), findsWidgets);
    expect(
      tester
          .widget<AppButton>(find.byKey(const ValueKey('auth.otp.verify')))
          .onPressed,
      isNull,
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth.otp.code.editor')),
      'P-50069',
    );
    await tester.pump();
    expect(find.text('5'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(
      tester
          .widget<AppButton>(find.byKey(const ValueKey('auth.otp.verify')))
          .onPressed,
      isNotNull,
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth.otp.code.editor')),
      '۵۰۰۶۹',
    );
    await tester.pump();
    expect(find.text('۵'), findsNothing);
    expect(find.text('5'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('auth.otp.code.editor')),
      'Q50069',
    );
    await tester.pump();
    expect(find.text('That letter does not match this code.'), findsOneWidget);
    expect(
      tester
          .widget<AppButton>(find.byKey(const ValueKey('auth.otp.verify')))
          .onPressed,
      isNull,
    );
  });

  testWidgets('another message or another letter is skipped, not the last', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    final sms = _ScriptedSms();
    await _showOtp(
      tester,
      destination: '09123456789',
      prefix: 'P-',
      codeLength: 5,
      sms: sms,
      format: const PlayerSmsCodeFormat(),
    );
    ProviderScope.containerOf(tester.element(find.byType(AuthOtpScreen)))
        .read(otpCodeListenerProvider.notifier)
        .arm();
    final editor = find.byKey(const ValueKey('auth.otp.code.editor'));
    String field() => tester.widget<TextField>(editor).controller!.text;
    // D-489: no sender filter.
    expect(sms.sender, isNull);
    for (final other in ['Bank one-time password 987654', 'code X-11111']) {
      final started = sms.controllers.length;
      sms.add(other);
      await tester.pumpAndSettle();
      expect(field(), isEmpty, reason: other);
      expect(sms.controllers.length, started + 1, reason: other);
    }
    sms.add('کد تأیید شما P-54321 است');
    await tester.pumpAndSettle();
    expect(field(), 'P54321');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('a player SMS fills the field and leaves Verify to the player', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    final sms = _ScriptedSms();
    await _showOtp(
      tester,
      destination: '09123456789',
      prefix: 'P-',
      codeLength: 5,
      sms: sms,
      format: const PlayerSmsCodeFormat(),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AuthOtpScreen)),
    );
    container.read(otpCodeListenerProvider.notifier).arm();
    sms.add('کد شما\np-50069\nلغو ۱۱');
    await tester.pump();
    expect(find.text('Check Your Messages'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.byKey(const ValueKey('home.page')), findsNothing);
    expect(
      tester
          .widget<AppButton>(find.byKey(const ValueKey('auth.otp.verify')))
          .onPressed,
      isNotNull,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('the countdown reaches resend and asks for a new code', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await _showOtp(tester, destination: '09123456789', contract: true);
    await tester.pump(const Duration(seconds: 94));
    expect(find.text('Resend code'), findsOneWidget);
    await tester.tap(find.text('Resend code'));
    await tester.pump();
    expect(find.text('01:34'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}

/// Same pure contract the development server executes. Widget tests cannot
/// complete a real socket under the fake-async binding; the loopback server
/// test covers that path.
final class _ContractTransport implements DevOtpTransport {
  @override
  Future<OtpApiResponse> post(
    Uri uri,
    String jsonBody,
    AuthCancellation? cancellation,
  ) async => DevOtpApi.handle(
    OtpApiRequest(method: 'POST', path: uri.path, body: jsonBody),
  );
}

class _OtpRepositories extends ImmediateRepositories {
  @override
  Future<Result<OtpChallenge>> resendOtp(
    Phone phone, {
    required bool rememberDevice,
    AuthCancellation? cancellation,
  }) =>
      PhoneSignInRepositoryImpl(
        HttpPhoneSignInSource(
          transport: _ContractTransport(),
          base: Uri.parse('http://127.0.0.1'),
        ),
      ).resendOtp(
        phone,
        rememberDevice: rememberDevice,
        cancellation: cancellation,
      );

  @override
  Future<Result<void>> verifyOtp(
    OtpChallenge challenge,
    String code, {
    AuthCancellation? cancellation,
  }) => PhoneSignInRepositoryImpl(
    HttpPhoneSignInSource(
      transport: _ContractTransport(),
      base: Uri.parse('http://127.0.0.1'),
    ),
  ).verifyOtp(challenge, code, cancellation: cancellation);
}

final class _ScriptedSms implements OneTimeCodePort {
  final controllers = <StreamController<OneTimeCodeEvent>>[];

  void add(String body) => controllers.last.add(OneTimeCodeMessage(body));

  String? sender;

  @override
  Stream<OneTimeCodeEvent> listen({String? sender}) {
    this.sender = sender;
    final next = StreamController<OneTimeCodeEvent>();
    controllers.add(next);
    return next.stream;
  }
}

Future<void> _showOtp(
  WidgetTester tester, {
  required String destination,
  String locale = 'en',
  bool contract = false,
  _ScriptedSms? sms,
  String prefix = '',
  int codeLength = 6,
  OtpSmsFormat? format,
  ImmediateRepositories? repository,
  bool useLocalSetup = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 874);
  await pumpAuth(
    tester,
    locale: locale,
    repositories:
        repository ?? (contract ? _OtpRepositories() : ImmediateRepositories()),
    smsPort: sms,
    smsFormat: format ?? (sms == null ? null : const DevOtpSmsFormat()),
    extraOverrides: [
      if (useLocalSetup)
        accountSetupRepositoryProvider.overrideWithValue(
          const AccountSetupRepositoryImpl(LocalAccountSetupSource()),
        ),
    ],
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(AuthEntryScreen)),
  );
  container
      .read(authFlowProvider.notifier)
      .accept(
        PhoneFlowResult(
          OtpChallenge(
            challengeId: 'dev-challenge-1',
            codeLength: codeLength,
            codePrefix: prefix,
            resendAfter: const Duration(seconds: 94),
            expiresAt: DateTime.utc(2026, 10, 24),
            maskedDestination: '+98 ••• ••• 6789',
          ),
          destination,
          false,
          registration: true,
        ),
      );
  container.read(appRouterProvider).go('/entry/otp');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

final class _RecordingOtpRepository extends ImmediateRepositories {
  final codes = <String>[];

  @override
  Future<Result<void>> verifyOtp(
    OtpChallenge challenge,
    String code, {
    AuthCancellation? cancellation,
  }) {
    codes.add(code);
    return super.verifyOtp(challenge, code, cancellation: cancellation);
  }
}
