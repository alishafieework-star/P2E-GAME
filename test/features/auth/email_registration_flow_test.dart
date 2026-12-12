import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/auth/auth.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';

import '../../support/auth_defaults.dart';
import '../../support/auth_harness.dart';

/// D-463, Figma `20433:179385`: email registration is Username, Password,
/// Avatar, then Verify Email, Notifications and All Set.
final class _RecordingSetup
    with AccountSetupDefaults
    implements AccountSetupRepository {
  final calls = <String>[];
  String? draftPassword;
  String? finishedFor;

  @override
  Future<Result<UsernameCheck>> checkUsername(
    String username, {
    AuthCancellation? cancellation,
  }) async => const Success(UsernameCheck(available: true));

  @override
  Future<Result<List<String>>> usernameIdeas(
    String base, {
    AuthCancellation? cancellation,
  }) async => const Success([]);

  @override
  Future<Result<void>> saveEmailDraft({
    required String username,
    required String password,
    AuthCancellation? cancellation,
  }) async {
    calls.add('saveEmailDraft:$username');
    draftPassword = password;
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> finishEmailRegistration({
    required String username,
    required String email,
    bool remember = false,
    int avatarCharacter = 0,
    int avatarTheme = 0,
    AuthCancellation? cancellation,
  }) async {
    calls.add('finishEmailRegistration:$username');
    finishedFor = email;
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> complete({
    required String username,
    required String password,
    String? email,
    String? phone,
    bool remember = false,
    int avatarCharacter = 0,
    int avatarTheme = 0,
    AuthCancellation? cancellation,
  }) async {
    calls.add('complete:$username');
    return const Success<void>(null);
  }
}

OtpChallenge _challenge() => OtpChallenge(
  challengeId: 'email-challenge',
  codeLength: 6,
  resendAfter: const Duration(seconds: 60),
  expiresAt: DateTime.utc(2030),
  maskedDestination: 'n•••@example.com',
);

Future<ProviderContainer> _start(
  WidgetTester tester,
  _RecordingSetup setup, {
  String locale = 'en',
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 874);
  await pumpAuth(
    tester,
    locale: locale,
    extraOverrides: [accountSetupRepositoryProvider.overrideWithValue(setup)],
  );
  return ProviderScope.containerOf(
    tester.element(find.byType(AuthEntryScreen)),
  );
}

Future<void> _press(WidgetTester tester, String key) async {
  final button = find.byKey(ValueKey(key));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pump();
}

Future<void> _fillPasswords(WidgetTester tester, String value) async {
  for (final field in ['password', 'confirm']) {
    await tester.enterText(
      find.byKey(ValueKey('auth.create.$field.editor'), skipOffstage: false),
      value,
    );
    await tester.pump();
  }
}

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets(
      'create password saves the draft and never completes ($locale)',
      (tester) async {
        addTearDown(tester.view.reset);
        final setup = _RecordingSetup();
        final container = await _start(tester, setup, locale: locale);
        container
            .read(authFlowProvider.notifier)
            .accept(
              AccountJourney(
                AuthStep.createPassword,
                email: IdentifierClassifier.classify(
                  'new.person@example.com',
                ) as Email,
                challenge: _challenge(),
                username: 'emailer',
              ),
            );
        final router = container.read(appRouterProvider);
        router.go('/entry/create-password');
        await tester.pumpAndSettle();
        await _fillPasswords(tester, 'NovaPassword12!');
        await _press(tester, 'auth.create.submit');
        await tester.pumpAndSettle();
        expect(setup.calls, ['saveEmailDraft:emailer']);
        expect(setup.draftPassword, 'NovaPassword12!');
        expect(router.state.uri.path, '/entry/avatar');
        // The journey keeps the challenge and carries no password.
        final journey = container.read(authFlowProvider) as AccountJourney;
        expect(journey.challenge!.challengeId, 'email-challenge');
        expect(journey.email!.normalized, 'new.person@example.com');
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('the avatar step of an email journey goes to Verify Email', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    final strings = lookupAppLocalizations(const Locale('en'));
    final setup = _RecordingSetup();
    final container = await _start(tester, setup);
    container
        .read(authFlowProvider.notifier)
        .accept(
          AccountJourney(
            AuthStep.avatar,
            email: IdentifierClassifier.classify(
              'new.person@example.com',
            ) as Email,
            challenge: _challenge(),
            username: 'emailer',
          ),
        );
    final router = container.read(appRouterProvider);
    router.go('/entry/avatar');
    await tester.pumpAndSettle();
    await _press(tester, 'auth.avatar.page.next');
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/entry/verify');
    expect(find.text(strings.authOtpTitle), findsOneWidget);
    // The address being verified is shown, not a phone number.
    expect(find.textContaining('new.person@example.com'), findsWidgets);
    final journey = container.read(authFlowProvider) as AccountJourney;
    expect(journey.challenge!.challengeId, 'email-challenge');
  });

  testWidgets('a phone journey still skips Verify at the avatar step', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    final setup = _RecordingSetup();
    final container = await _start(tester, setup);
    container
        .read(authFlowProvider.notifier)
        .accept(const AccountJourney(AuthStep.avatar, username: 'nova'));
    final router = container.read(appRouterProvider);
    router.go('/entry/avatar');
    await tester.pumpAndSettle();
    await _press(tester, 'auth.avatar.page.next');
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/entry/notifications');
  });

  testWidgets(
    'the verified code finishes the registration, then Notifications',
    (tester) async {
      addTearDown(tester.view.reset);
      final setup = _RecordingSetup();
      final container = await _start(tester, setup);
      container
          .read(authFlowProvider.notifier)
          .accept(
            AccountJourney(
              AuthStep.verify,
              email: IdentifierClassifier.classify(
                'new.person@example.com',
              ) as Email,
              challenge: _challenge(),
              username: 'emailer',
              rememberDevice: true,
            ),
          );
      final router = container.read(appRouterProvider);
      router.go('/entry/verify');
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('auth.otp.code.editor')),
        'P12345',
      );
      await tester.pump();
      await _press(tester, 'auth.otp.verify');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(setup.calls, ['finishEmailRegistration:emailer']);
      expect(setup.finishedFor, 'new.person@example.com');
      expect(router.state.uri.path, '/entry/notifications');
      final journey = container.read(authFlowProvider) as AccountJourney;
      expect(journey.step, AuthStep.notifications);
      expect(journey.username, 'emailer');
      expect(journey.challenge, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a wrong code stays on Verify and finishes nothing', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    final setup = _RecordingSetup();
    final container = await _start(tester, setup);
    container
        .read(authFlowProvider.notifier)
        .accept(
          AccountJourney(
            AuthStep.verify,
            email: IdentifierClassifier.classify(
              'new.person@example.com',
            ) as Email,
            challenge: _challenge(),
            username: 'emailer',
          ),
        );
    final router = container.read(appRouterProvider);
    router.go('/entry/verify');
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('auth.otp.code.editor')),
      'P00000',
    );
    await tester.pump();
    await _press(tester, 'auth.otp.verify');
    await tester.pumpAndSettle();
    expect(setup.calls, isEmpty);
    expect(router.state.uri.path, '/entry/verify');
    final strings = lookupAppLocalizations(const Locale('en'));
    expect(find.text(strings.authOtpInvalid), findsWidgets);
  });

  testWidgets(
    'the whole email journey runs in the Figma order with the local setup',
    (tester) async {
      addTearDown(tester.view.reset);
      final strings = lookupAppLocalizations(const Locale('en'));
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      await pumpAuth(
        tester,
        raw: 'new.person@example.com',
        focused: true,
        keyboard: true,
        extraOverrides: [
          accountSetupRepositoryProvider.overrideWithValue(
            const AccountSetupRepositoryImpl(LocalAccountSetupSource()),
          ),
        ],
      );
      await tester.testTextInput.receiveAction(TextInputAction.go);
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AuthEntryScreen, skipOffstage: false)),
      );
      final router = container.read(appRouterProvider);
      // 1. Username first.
      expect(router.state.uri.path, '/entry/username');
      await tester.enterText(
        find.byKey(
          const ValueKey('auth.username.field.editor'),
          skipOffstage: false,
        ),
        'Nova512',
      );
      await tester.pump();
      await tester.pump(HtmlJourneyTokens.unCheckMs);
      await tester.pumpAndSettle();
      await _press(tester, 'auth.username.page.next');
      await tester.pumpAndSettle();
      // 2. Password.
      expect(router.state.uri.path, '/entry/create-password');
      await _fillPasswords(tester, 'NovaPassword12!');
      await _press(tester, 'auth.create.submit');
      await tester.pumpAndSettle();
      // 3. Avatar.
      expect(router.state.uri.path, '/entry/avatar');
      await _press(tester, 'auth.avatar.page.next');
      await tester.pumpAndSettle();
      // 4. Verify Email, after the avatar.
      expect(router.state.uri.path, '/entry/verify');
      await tester.enterText(
        find.byKey(const ValueKey('auth.otp.code.editor')),
        'P12345',
      );
      await tester.pump();
      await _press(tester, 'auth.otp.verify');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 500));
      // 5. Notifications, then All Set, then Home.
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
    },
  );
}
