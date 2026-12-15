import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/auth/auth.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/auth_harness.dart';

/// D-464: "Sign in with a code instead" on the Password screen.
void main() {
  emailCodeSignInTests();
  for (final locale in ['en', 'fa']) {
    testWidgets('the action shows only for an account that takes a code '
        '($locale)', (tester) async {
      addTearDown(tester.view.reset);
      final strings = lookupAppLocalizations(Locale(locale));
      await _showPassword(tester, locale: locale, codeSignIn: true);
      expect(find.text(strings.authPasswordUseCode), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('no action for a password-only account ($locale)', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      final strings = lookupAppLocalizations(Locale(locale));
      await _showPassword(tester, locale: locale, codeSignIn: false);
      expect(find.text(strings.authPasswordUseCode), findsNothing);
      expect(find.text(strings.authPasswordForgot), findsOneWidget);
    });
  }

  testWidgets('the action lays out at text scale 2 in Persian', (tester) async {
    addTearDown(tester.view.reset);
    await _showPassword(tester, locale: 'fa', scale: 2, codeSignIn: true);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('auth.password.code-sign-in')), findsOne);
  });

  testWidgets('tapping it sends a code and opens the code screen', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    final strings = lookupAppLocalizations(const Locale('en'));
    await _showPassword(tester, codeSignIn: true);
    await tester.tap(find.text(strings.authPasswordUseCode));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text(strings.authOtpTitleEmail), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AuthOtpScreen)),
    );
    final flow = container.read(authFlowProvider);
    expect(flow, isA<PhoneFlowResult>());
    expect((flow as PhoneFlowResult).registration, isFalse);
    expect(flow.displayDestination, '09123456789');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the password field and Login stay available beside it', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await _showPassword(tester, codeSignIn: true);
    expect(find.byKey(const ValueKey('auth.password.login')), findsOneWidget);
    expect(find.byType(AppPasswordField), findsOneWidget);
  });
}

Future<void> _showPassword(
  WidgetTester tester, {
  double scale = 1,
  String locale = 'en',
  required bool codeSignIn,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 874);
  await pumpAuth(tester, scale: scale, locale: locale);
  final container = ProviderScope.containerOf(
    tester.element(find.byType(AuthEntryScreen)),
  );
  final phone = IdentifierClassifier.classify('09123456789') as Phone;
  container
      .read(authFlowProvider.notifier)
      .accept(
        PhonePasswordFlowResult(
          phone,
          '09123456789',
          false,
          codeSignIn: codeSignIn,
        ),
      );
  container.read(appRouterProvider).go('/entry/password');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

/// D-464 for an email account: the same action, a login code by email.
final class _EmailCodeRepositories extends ImmediateRepositories {
  int requests = 0;

  @override
  Future<Result<OtpChallenge>> requestLoginCode(
    Email email, {
    required bool rememberDevice,
    AuthCancellation? cancellation,
  }) async {
    requests++;
    return Success(
      OtpChallenge(
        challengeId: 'email-login',
        codeLength: 6,
        resendAfter: const Duration(seconds: 60),
        expiresAt: DateTime.utc(2030),
        maskedDestination: 'm•••@example.com',
      ),
    );
  }
}

Future<ProviderContainer> _showEmailPassword(
  WidgetTester tester,
  ImmediateRepositories repositories, {
  required EmailAccountStatus status,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 874);
  await pumpAuth(tester, repositories: repositories);
  final container = ProviderScope.containerOf(
    tester.element(find.byType(AuthEntryScreen)),
  );
  final email = IdentifierClassifier.classify('me@example.com') as Email;
  container
      .read(authFlowProvider.notifier)
      .accept(EmailFlowResult(email, status, false));
  container.read(appRouterProvider).go('/entry/password');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  return container;
}

void emailCodeSignInTests() {
  testWidgets('an email account that takes a code offers the action', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    final strings = lookupAppLocalizations(const Locale('en'));
    await _showEmailPassword(
      tester,
      ImmediateRepositories(),
      status: EmailAccountStatus.registeredWithCode,
    );
    expect(find.text(strings.authPasswordUseCode), findsOneWidget);
  });

  testWidgets('a password-only email account does not', (tester) async {
    addTearDown(tester.view.reset);
    final strings = lookupAppLocalizations(const Locale('en'));
    await _showEmailPassword(
      tester,
      ImmediateRepositories(),
      status: EmailAccountStatus.registered,
    );
    expect(find.text(strings.authPasswordUseCode), findsNothing);
  });

  testWidgets('tapping it emails a code and opens the code screen', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    final strings = lookupAppLocalizations(const Locale('en'));
    final repositories = _EmailCodeRepositories();
    final container = await _showEmailPassword(
      tester,
      repositories,
      status: EmailAccountStatus.registeredWithCode,
    );
    await tester.tap(find.text(strings.authPasswordUseCode));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(repositories.requests, 1);
    expect(find.text(strings.authOtpTitle), findsOneWidget);
    final flow = container.read(authFlowProvider);
    expect(flow, isA<EmailCodeFlowResult>());
    expect((flow as EmailCodeFlowResult).email.normalized, 'me@example.com');
    expect(flow.challenge.challengeId, 'email-login');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed send shows the error and stays on Password', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    final strings = lookupAppLocalizations(const Locale('en'));
    // The default double answers with a failure.
    await _showEmailPassword(
      tester,
      ImmediateRepositories(),
      status: EmailAccountStatus.registeredWithCode,
    );
    await tester.tap(find.text(strings.authPasswordUseCode));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text(strings.authPasswordTitle), findsOneWidget);
  });
}
