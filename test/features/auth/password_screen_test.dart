import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/auth/auth.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/auth_harness.dart';
import '../../support/persian_auth_home_capture.dart';

void main() {
  testWidgets(
    'Persian password editor keeps the exact LTR value and selection',
    (tester) async {
      addTearDown(tester.view.reset);
      await _showPassword(tester, locale: 'fa', scale: 2);
      final field = tester.widget<AppPasswordField>(
        find.byType(AppPasswordField),
      );
      expect(field.options.textDirection, TextDirection.ltr);
      await _typePassword(tester, 'Ab12!');
      final editor = tester.widget<EditableText>(
        find.byType(EditableText).last,
      );
      editor.controller.selection = const TextSelection(
        baseOffset: 1,
        extentOffset: 4,
      );
      await tester.tap(find.bySemanticsLabel('نمایش رمز عبور').first);
      await tester.pump();
      final visible = tester.widget<EditableText>(
        find.byType(EditableText).last,
      );
      expect(visible.obscureText, isFalse);
      expect(visible.controller.text, 'Ab12!');
      expect(
        visible.controller.selection,
        const TextSelection(baseOffset: 1, extentOffset: 4),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('password screen lays out at text scale 2', (tester) async {
    addTearDown(tester.view.reset);
    await _showPassword(tester, scale: 2);
    expect(tester.takeException(), isNull);
    expect(find.text('Enter Your Password'), findsOneWidget);
  });
  for (final locale in ['en', 'fa']) {
    testWidgets('password screenshot reference $locale', (tester) async {
      addTearDown(tester.view.reset);
      await _showPassword(tester, locale: locale);
      expect(tester.takeException(), isNull);
      await capturePersianAuthHome(tester, 'password-$locale-dark-402-1x');
    }, skip: !const bool.fromEnvironment('CAPTURE_PERSIAN_AUTH_HOME'));
  }

  testWidgets('a rate limit says why and counts down', (tester) async {
    addTearDown(tester.view.reset);
    await _showPassword(tester, repositories: _RateLimited());
    await _typePassword(tester, 'P12345');
    await tester.tap(find.byKey(const ValueKey('auth.password.login')));
    await tester.pump();
    final strings = lookupAppLocalizations(const Locale('en'));
    String message(String time) =>
        strings.authRateLimitedCountdown('\u2066$time\u2069');
    expect(find.text(message('01:05')), findsOneWidget);
    expect(find.text(strings.authRateLimited), findsNothing);
    // Typing again keeps the reason on screen and Login stays disabled.
    await _typePassword(tester, 'P123456');
    await tester.pump(const Duration(seconds: 6));
    expect(find.text(message('00:59')), findsOneWidget);
    expect(
      tester
          .widget<AppButton>(find.byKey(const ValueKey('auth.password.login')))
          .onPressed,
      isNull,
    );
    await tester.pump(const Duration(seconds: 59));
    expect(find.textContaining('Too many attempts'), findsNothing);
  });

  testWidgets('empty password keeps Login disabled', (tester) async {
    addTearDown(tester.view.reset);
    await _showPassword(tester);
    expect(find.text('Enter Your Password'), findsOneWidget);
    expect(find.text('Logging in as'), findsOneWidget);
    expect(find.textContaining('me.ardeshir.rashidi@gma'), findsWidgets);
    expect(
      tester
          .widget<AppButton>(find.byKey(const ValueKey('auth.password.login')))
          .onPressed,
      isNull,
    );
  });

  for (final locale in ['en', 'fa']) {
    testWidgets('password error and Welcome Back to Home in $locale', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      final strings = lookupAppLocalizations(Locale(locale));
      await _showPassword(tester, locale: locale);
      await _typePassword(tester, 'nope');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('auth.password.login')));
      await tester.pump();
      expect(find.text(strings.authPasswordInvalid), findsOneWidget);
      expect(find.byKey(const ValueKey('home.page')), findsNothing);
      await _typePassword(tester, 'P12345');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('auth.password.login')));
      await tester.pump();
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text(strings.authWelcomeTitle), findsOneWidget);
      expect(find.byKey(const ValueKey('home.page')), findsNothing);
      final cta = find.text(strings.authLetsPlay);
      await tester.ensureVisible(cta);
      await tester.tap(cta);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byKey(const ValueKey('home.page')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
    testWidgets(
      'forgot password verifies the code and opens reset in $locale',
      (tester) async {
        addTearDown(tester.view.reset);
        final strings = lookupAppLocalizations(Locale(locale));
        await _showPassword(tester, locale: locale);
        await tester.tap(find.text(strings.authPasswordForgot));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        // The email reset code went to an inbox (Figma FA 21061:4297).
        expect(find.text(strings.authOtpTitleEmail), findsOneWidget);
        expect(find.text(strings.authResetWrongEmail), findsOneWidget);
        expect(find.text(locale == 'fa' ? '۰۱:۳۴' : '01:34'), findsOneWidget);
        expect(
          tester
              .widget<AppButton>(find.byKey(const ValueKey('auth.otp.verify')))
              .onPressed,
          isNull,
        );
        await tester.enterText(
          find.byKey(const ValueKey('auth.otp.code.editor')),
          locale == 'fa' ? 'P۱۲۳۴۵' : 'P12345',
        );
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('auth.otp.verify')));
        await tester.pump();
        expect(find.text(strings.authPasswordTitle), findsNothing);
        await tester.pump(const Duration(milliseconds: 899));
        expect(find.text(strings.authOtpTitleEmail), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 1));
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(find.text(strings.authCreateTitle), findsOneWidget);
        expect(find.byKey(const ValueKey('home.page')), findsNothing);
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
        final submit = find.byKey(const ValueKey('auth.create.submit'));
        await tester.ensureVisible(submit);
        await tester.tap(submit);
        await tester.pumpAndSettle();
        expect(find.text(strings.authWelcomeTitle), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

Future<void> _typePassword(WidgetTester tester, String value) async {
  tester
      .widget<AppPasswordField>(find.byType(AppPasswordField))
      .options
      .focusNode!
      .requestFocus();
  await tester.pump();
  await tester.enterText(
    find.byKey(
      const ValueKey('auth.password.field.editor'),
      skipOffstage: false,
    ),
    value,
  );
  await tester.pump();
}

Future<void> _showPassword(
  WidgetTester tester, {
  double scale = 1,
  String locale = 'en',
  ImmediateRepositories? repositories,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 874);
  await pumpAuth(
    tester,
    scale: scale,
    locale: locale,
    repositories: repositories ?? ImmediateRepositories(),
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(AuthEntryScreen)),
  );
  final email =
      IdentifierClassifier.classify('me.ardeshir.rashidi@gmail.com') as Email;
  container
      .read(authFlowProvider.notifier)
      .accept(EmailFlowResult(email, EmailAccountStatus.registered, false));
  container.read(appRouterProvider).go('/entry/password');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

class _RateLimited extends ImmediateRepositories {
  @override
  Future<Result<void>> signIn(
    Email email,
    String password, {
    required bool rememberDevice,
    AuthCancellation? cancellation,
  }) async => Failure(
    ValidationFailure({'identifier': 'rate_limited', 'retry_after': '65'}),
  );
}
