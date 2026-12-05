import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

PlayerHubPage _page(String id) => PlayerHubPage(
  accountId: id,
  username: id,
  memberSince: 'Server date',
  sections: const [],
  levels: const [],
);

final class _Repository implements PlayerHubRepository {
  final reads = <Completer<Result<PlayerHubPage>>>[];
  @override
  Future<Result<PlayerHubPage>> read() {
    final response = Completer<Result<PlayerHubPage>>();
    reads.add(response);
    return response.future;
  }

  @override
  Future<Result<PlayerHubPage>> review({
    required String gameId,
    required String requestId,
    int? stars,
  }) => throw StateError('Unused review');
}

Future<ProviderContainer> _mount(
  WidgetTester tester,
  _Repository repository,
) async {
  final container = ProviderContainer(
    overrides: [playerHubRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);
  container
      .read(sessionControllerProvider.notifier)
      .update(SessionStatus.signedIn);
  container.read(sessionScopeProvider.notifier).advance('first');
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: child!,
        ),
        home: const UiIdentityScope(
          routeName: 'profile.scope.fixture',
          child: PlayerHubScreen(),
        ),
      ),
    ),
  );
  await tester.pump();
  return container;
}

void main() {
  testWidgets('old Profile read cannot overwrite next-account response', (
    tester,
  ) async {
    final repository = _Repository();
    final container = await _mount(tester, repository);
    expect(repository.reads.length, 1);
    container.read(sessionScopeProvider.notifier).advance('second');
    await tester.pump();
    expect(repository.reads.length, 2);
    repository.reads[1].complete(Success(_page('second')));
    await tester.pumpAndSettle();
    expect(find.text('@second'), findsOneWidget);
    repository.reads[0].complete(Success(_page('first')));
    await tester.pumpAndSettle();
    expect(find.text('@second'), findsOneWidget);
    expect(find.text('@first'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'account switch clears already displayed identity before replacement loads',
    (tester) async {
      final repository = _Repository();
      final container = await _mount(tester, repository);
      repository.reads.first.complete(Success(_page('first')));
      await tester.pumpAndSettle();
      expect(find.text('@first'), findsOneWidget);
      container.read(sessionScopeProvider.notifier).advance('second');
      await tester.pump();
      expect(find.text('@first'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      repository.reads[1].complete(Success(_page('second')));
      await tester.pumpAndSettle();
      expect(find.text('@second'), findsOneWidget);
    },
  );

  testWidgets(
    'logout discards an in-flight Profile read without fetching another account',
    (tester) async {
      final repository = _Repository();
      final container = await _mount(tester, repository);
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedOut);
      await tester.pump();
      repository.reads.first.complete(Success(_page('first')));
      await tester.pump();
      expect(find.text('@first'), findsNothing);
      expect(repository.reads.length, 1);
      expect(tester.takeException(), isNull);
    },
  );
}
