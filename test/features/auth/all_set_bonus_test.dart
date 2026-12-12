import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/auth/auth.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';

import '../../support/auth_harness.dart';

/// D-184, D-AUTH-08: All Set shows the server's welcome offer, never a
/// made-up amount.
final class _NoOffer extends ImmediateRepositories {
  @override
  Future<Result<WelcomeOffer>> load({AuthCancellation? cancellation}) async =>
      const Failure(BusinessFailure('backend_not_configured'));
}

final class _Offer extends ImmediateRepositories {
  _Offer(this.points);
  final int points;
  @override
  Future<Result<WelcomeOffer>> load({AuthCancellation? cancellation}) async =>
      Success(WelcomeOffer(points));
}

Future<void> _showAllSet(
  WidgetTester tester,
  ImmediateRepositories repositories, {
  String locale = 'en',
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 874);
  await pumpAuth(tester, locale: locale, repositories: repositories);
  final container = ProviderScope.containerOf(
    tester.element(find.byType(AuthEntryScreen)),
  );
  container
      .read(authFlowProvider.notifier)
      .accept(const AccountJourney(AuthStep.allSet, username: 'Nova512'));
  container.read(appRouterProvider).go(authStepPath(AuthStep.allSet));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('no offer hides the bonus row and invents nothing ($locale)', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      final strings = lookupAppLocalizations(Locale(locale));
      await _showAllSet(tester, _NoOffer(), locale: locale);
      expect(find.text(strings.authAllSetTitle), findsOneWidget);
      expect(find.text(strings.authAllSetBonus), findsNothing);
      expect(find.textContaining('3,500'), findsNothing);
      expect(find.textContaining('۳٬۵۰۰'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a server offer shows its own amount ($locale)', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      final strings = lookupAppLocalizations(Locale(locale));
      await _showAllSet(tester, _Offer(1200), locale: locale);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text(strings.authAllSetBonus), findsOneWidget);
      expect(find.textContaining('3,500'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('All Set still lays out and reaches Home without an offer', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    final strings = lookupAppLocalizations(const Locale('en'));
    await _showAllSet(tester, _NoOffer());
    final action = find.text(strings.authStartPlaying);
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    expect(container.read(appRouterProvider).state.uri.path, '/home');
  });
}
