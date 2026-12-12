import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/auth_defaults.dart';

import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/auth/auth.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/auth_harness.dart';

import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';

void main() {
  testWidgets(
    'Persian username explains the Latin rule and shows suggestions at 2x',
    (tester) async {
      addTearDown(tester.view.reset);
      final setup = _ScriptedSetup(
        (_) => const Success(
          UsernameCheck(available: false, suggestions: ['Nova512']),
        ),
      );
      final strings = lookupAppLocalizations(const Locale('fa'));
      await _showUsername(
        tester,
        setup: setup,
        locale: 'fa',
        width: 320,
        scale: 2,
      );
      final field = tester.widget<AppTextField>(find.byType(AppTextField));
      expect(field.options.textDirection, TextDirection.ltr);
      expect(find.textContaining('حرف یا رقم لاتین'), findsWidgets);
      await _typeUsername(tester, 'نووا۱۲');
      expect(find.text(strings.authUsernameInvalid), findsOneWidget);
      expect(setup.calls, isEmpty);
      await _typeUsername(tester, 'Nova511');
      await tester.pump(HtmlJourneyTokens.unCheckMs);
      await tester.pumpAndSettle();
      expect(find.text(strings.authUsernameTaken), findsOneWidget);
      expect(find.text('Nova512'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Continue stays off without CheckUserName Success', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await _showUsername(tester);
    await _typeUsername(tester, 'cyberx');
    await tester.pump(HtmlJourneyTokens.unCheckMs);
    await tester.pump();
    expect(find.text('Available'), findsNothing);
    expect(find.text('Need ideas?'), findsNothing);
    expect(_continue(tester).onPressed, isNull);
  });

  testWidgets('Failure never marks the name available or taken', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    final setup = _ScriptedSetup((_) => const Failure(ServerFailure()));
    await _showUsername(tester, setup: setup);
    await _typeUsername(tester, 'cyberx');
    await tester.pump(HtmlJourneyTokens.unCheckMs);
    await tester.pump();
    expect(setup.calls, ['cyberx']);
    expect(find.text('Available'), findsNothing);
    expect(find.text('Not Available'), findsNothing);
    expect(_continue(tester).onPressed, isNull);
  });

  testWidgets('available Success enables Continue and hides ideas', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    final setup = _ScriptedSetup(
      (_) => const Success(UsernameCheck(available: true)),
    );
    await _showUsername(tester, setup: setup);
    await _typeUsername(tester, 'novax');
    await tester.pump(HtmlJourneyTokens.unCheckMs);
    await tester.pump();
    expect(setup.calls, ['novax']);
    expect(find.text('Available'), findsOneWidget);
    expect(find.text('Need ideas?'), findsNothing);
    expect(_continue(tester).onPressed, isNotNull);
  });

  testWidgets('taken Success shows backend suggestions only', (tester) async {
    addTearDown(tester.view.reset);
    final setup = _ScriptedSetup(
      (name) => name == 'player'
          ? const Success(
              UsernameCheck(
                available: false,
                suggestions: ['player1', 'playergg', 'playerr'],
              ),
            )
          : const Success(UsernameCheck(available: true)),
    );
    await _showUsername(tester, setup: setup);
    await _typeUsername(tester, 'player');
    await tester.pump(HtmlJourneyTokens.unCheckMs);
    await tester.pump();
    expect(find.text('Not Available'), findsOneWidget);
    expect(find.text('Need ideas?'), findsOneWidget);
    expect(find.text('player1'), findsOneWidget);
    expect(find.text('player_r'), findsNothing);
    expect(_continue(tester).onPressed, isNull);

    tester.widget<UsernameIdeas>(find.byType(UsernameIdeas)).onPick('player1');
    await tester.pump();
    await tester.pump(HtmlJourneyTokens.unCheckMs);
    await tester.pump();
    expect(setup.calls, ['player', 'player1']);
    expect(find.text('Available'), findsOneWidget);
    expect(_continue(tester).onPressed, isNotNull);
  });

  testWidgets('invalid and short names never call CheckUserName', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    final setup = _ScriptedSetup(
      (_) => const Success(UsernameCheck(available: true)),
    );
    await _showUsername(tester, setup: setup);
    await _typeUsername(tester, 'ab');
    await tester.pump();
    expect(find.text('Too short. Use 3–16 characters.'), findsOneWidget);
    expect(_continue(tester).onPressed, isNull);

    await _typeUsername(tester, 'nova_1');
    await tester.pump();
    expect(
      find.text(
        'Start with a letter. Use only letters and numbers (no spaces).',
      ),
      findsOneWidget,
    );
    expect(setup.calls, isEmpty);
    expect(_continue(tester).onPressed, isNull);
  });

  testWidgets('field accepts 16 characters and editing invalidates Continue', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    final setup = _ScriptedSetup(
      (_) => const Success(UsernameCheck(available: true)),
    );
    await _showUsername(tester, setup: setup);
    await _typeUsername(tester, 'abcdefghijklmnop');
    expect(_fieldText(tester).length, 16);
    await _typeUsername(tester, 'abcdefghijklmnopq');
    expect(_fieldText(tester), 'abcdefghijklmnop');
    await tester.pump(HtmlJourneyTokens.unCheckMs);
    await tester.pump();
    expect(_continue(tester).onPressed, isNotNull);

    await _typeUsername(tester, 'abcdefghijklmno');
    await tester.pump();
    expect(_continue(tester).onPressed, isNull);
  });
}

AppButton _continue(WidgetTester tester) => tester.widget<AppButton>(
  find.byKey(const ValueKey('auth.username.page.next')),
);

String _fieldText(WidgetTester tester) => tester
    .widget<TextField>(
      find.byKey(
        const ValueKey('auth.username.field.editor'),
        skipOffstage: false,
      ),
    )
    .controller!
    .text;

Future<void> _typeUsername(WidgetTester tester, String value) async {
  await tester.enterText(
    find.byKey(
      const ValueKey('auth.username.field.editor'),
      skipOffstage: false,
    ),
    value,
  );
  await tester.pump();
}

Future<void> _showUsername(
  WidgetTester tester, {
  _ScriptedSetup? setup,
  String locale = 'en',
  double width = 402,
  double scale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 874);
  await pumpAuth(
    tester,
    locale: locale,
    width: width,
    scale: scale,
    extraOverrides: [
      if (setup != null)
        accountSetupRepositoryProvider.overrideWithValue(setup),
    ],
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(AuthEntryScreen)),
  );
  container
      .read(authFlowProvider.notifier)
      .accept(const AccountJourney(AuthStep.username));
  container.read(appRouterProvider).go('/entry/username');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  expect(
    find.text(lookupAppLocalizations(Locale(locale)).authUsernameTitle),
    findsOneWidget,
  );
}

final class _ScriptedSetup
    with AccountSetupDefaults
    implements AccountSetupRepository {
  _ScriptedSetup(this._check);
  final Result<UsernameCheck> Function(String username) _check;
  final calls = <String>[];

  @override
  Future<Result<UsernameCheck>> checkUsername(
    String username, {
    AuthCancellation? cancellation,
  }) async {
    calls.add(username);
    return _check(username);
  }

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
