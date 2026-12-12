import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/auth_defaults.dart';

import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/auth/auth.dart';

import '../../support/auth_harness.dart';

// P6 W1 Auth Before/After (D-406): full screens at 402×874, Dark, DPR 1.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state username $locale', (tester) async {
      addTearDown(tester.view.reset);
      await _open(tester, locale, AuthStep.username, setup: _TakenSetup());
      await tester.enterText(
        find.byKey(
          const ValueKey('auth.username.field.editor'),
          skipOffstage: false,
        ),
        'ardeshir',
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 2));
      await _capture(tester, 'username', locale);
    });

    testWidgets('$_state password $locale', (tester) async {
      addTearDown(tester.view.reset);
      await pumpAuth(tester, locale: locale);
      final container = _container(tester);
      final email = IdentifierClassifier.classify(
        'me.ardeshir.rashidi@gmail.com',
      ) as Email;
      container
          .read(authFlowProvider.notifier)
          .accept(EmailFlowResult(email, EmailAccountStatus.registered, false));
      container.read(appRouterProvider).go('/entry/password');
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await _capture(tester, 'password', locale);
    });

    testWidgets('$_state otp $locale', (tester) async {
      addTearDown(tester.view.reset);
      await pumpAuth(tester, locale: locale);
      _container(tester)
          .read(authFlowProvider.notifier)
          .accept(
            PhoneFlowResult(
              OtpChallenge(
                challengeId: 'dev-challenge-1',
                codeLength: 6,
                codePrefix: '',
                resendAfter: const Duration(seconds: 94),
                expiresAt: DateTime.utc(2026, 10, 24),
                maskedDestination: '+98 ••• ••• 6789',
              ),
              '09123456789',
              false,
              registration: true,
            ),
          );
      _container(tester).read(appRouterProvider).go('/entry/otp');
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await _capture(tester, 'otp', locale);
    });

    testWidgets('$_state create $locale', (tester) async {
      addTearDown(tester.view.reset);
      await _open(tester, locale, AuthStep.createPassword);
      await tester.pump(const Duration(seconds: 2));
      await _capture(tester, 'create', locale);
    });

    testWidgets('$_state welcome $locale', (tester) async {
      addTearDown(tester.view.reset);
      await _open(tester, locale, AuthStep.welcomeBack);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      await _capture(tester, 'welcome', locale);
    });
  }
}

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(AuthEntryScreen)));

Future<void> _open(
  WidgetTester tester,
  String locale,
  AuthStep step, {
  AccountSetupRepository? setup,
}) async {
  await pumpAuth(
    tester,
    locale: locale,
    extraOverrides: [
      if (setup != null)
        accountSetupRepositoryProvider.overrideWithValue(setup),
    ],
  );
  final container = _container(tester);
  container
      .read(authFlowProvider.notifier)
      .accept(AccountJourney(step, username: 'Nova512'));
  container.read(appRouterProvider).go(authStepPath(step));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> _capture(WidgetTester tester, String scene, String locale) async {
  expect(tester.takeException(), isNull);
  await tester.runAsync(() async {
    final view = tester.binding.renderViews.single;
    final layer = view.debugLayer! as OffsetLayer;
    final image = await layer.toImage(Offset.zero & view.size);
    try {
      final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      final directory = Directory('build/product-verification')
        ..createSync(recursive: true);
      await File('${directory.path}/p6-auth-$scene-$_state-$locale.png')
          .writeAsBytes(
            bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
          );
    } finally {
      image.dispose();
    }
  });
}

final class _TakenSetup
    with AccountSetupDefaults
    implements AccountSetupRepository {
  @override
  Future<Result<UsernameCheck>> checkUsername(
    String username, {
    AuthCancellation? cancellation,
  }) async => const Success(
    UsernameCheck(
      available: false,
      suggestions: ['ardeshir_r', 'ardeshir_1080', 'ardeshir_rash'],
    ),
  );

  @override
  Future<Result<List<String>>> usernameIdeas(
    String base, {
    AuthCancellation? cancellation,
  }) async => const Success([]);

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
  }) async => const Success(null);
}
