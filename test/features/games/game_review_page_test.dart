import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/app/platform/dev_game_reviews.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/games/games_data.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

import 'game_details_screen_test.dart' show HostMemoryBookmarks;

void main() {
  testWidgets(
    'Game Details opens Reviews and publishes the first review',
    (tester) => _checkSubmission(
      tester,
      const Locale('en'),
      Brightness.dark,
      1,
      firstReview: true,
    ),
  );
  for (final locale in [const Locale('en'), const Locale('fa')]) {
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'Reviews keeps the draft and retries with keyboard '
          '${locale.languageCode} ${brightness.name} $scale×',
          (tester) => _checkSubmission(tester, locale, brightness, scale),
        );
      }
    }
  }
}

Future<void> _checkSubmission(
  WidgetTester tester,
  Locale locale,
  Brightness brightness,
  double scale, {
  bool firstReview = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 874);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetViewInsets);
  final gameId = firstReview ? 'minimal_sample' : 'clash_of_clans';
  final gamePath = '/games/game/$gameId';
  final reviewsPath = firstReview ? '$gamePath/reviews' : '/';
  final fixture = File('tool/fake_backend/fixtures/games/$gameId.json')
      .readAsStringSync()
      .replaceAll('{{media}}', 'https://assets.example.test');
  final details = _Details(fixture);
  final requests = <(String, int, String)>[];
  var response = Completer<void>();
  final router = GoRouter(
    initialLocation: firstReview ? gamePath : reviewsPath,
    routes: [
      if (firstReview)
        GoRoute(
          path: gamePath,
          builder: (_, _) => UiIdentityScope(
            routeName: 'game.details',
            child: GameDetailsScreen(id: gameId),
          ),
        ),
      GoRoute(
        path: reviewsPath,
        builder: (_, _) => UiIdentityScope(
          routeName: 'game.reviews',
          child: GameFollowUpScreen(id: gameId, page: GameFollowUpPage.reviews),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  final container = ProviderContainer(
    overrides: [
      gameDetailsRepositoryProvider.overrideWithValue(details),
      if (firstReview)
        gameBookmarkStoreProvider.overrideWithValue(HostMemoryBookmarks()),
      gameReviewSubmitProvider.overrideWithValue(({
        required String gameId,
        required int rating,
        required String text,
      }) {
        requests.add((gameId, rating, text));
        return response.future.then((_) {
          final accepted = details.reviews.submit(
            gameId: gameId,
            account: 'account-id',
            username: 'public_reviewer',
            payload: {'rating': rating, 'text': text},
            now: DateTime.utc(2026, 11, 25),
          );
          if (!accepted) throw StateError('Fixture rejected the review');
        });
      }),
    ],
  );
  addTearDown(container.dispose);
  container
      .read(sessionControllerProvider.notifier)
      .update(SessionStatus.signedIn);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        locale: locale,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        theme: AppThemeFactory.build(
          brightness: brightness,
          skin: productSkin,
        ).copyWith(splashFactory: InkRipple.splashFactory),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (firstReview) {
    final strings = AppLocalizations.of(
      tester.element(find.byType(GameDetailsScreen)),
    );
    final seeAll = find.text(strings.gameSeeAll);
    await tester.scrollUntilVisible(
      seeAll,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(seeAll);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, reviewsPath);
    expect(find.text(strings.gameReviewNoMatches), findsOneWidget);
  }
  final strings = AppLocalizations.of(
    tester.element(find.byType(GameFollowUpScreen)),
  );
  final star = find.byKey(const ValueKey('game.reviews.inline.star:4'));
  await tester.ensureVisible(star);
  await tester.tap(star);
  await tester.pumpAndSettle();

  final editor = find.byKey(const ValueKey('game.reviews.composer.editor'));
  final submit = find.byWidgetPredicate(
    (widget) =>
        widget is AppButton &&
        widget.elementId == 'game.reviews.composer.submit',
  );
  if (firstReview) {
    await tester.enterText(editor, 'a' * 501);
    await tester.pumpAndSettle();
    expect(find.text(strings.gameReviewCount('501', '500')), findsOneWidget);
    expect(find.text(strings.gameReviewTooLong('500')), findsOneWidget);
    expect(tester.widget<AppButton>(submit).onPressed, isNull);
    expect(requests, isEmpty);
  }
  await tester.enterText(editor, '  Excellent battles  ');
  tester.view.viewInsets = const FakeViewPadding(bottom: 320);
  await tester.pumpAndSettle();
  await tester.ensureVisible(submit);
  await tester.tap(submit);
  await tester.pump();
  expect(tester.widget<AppButton>(submit).loading, isTrue);
  expect(
    tester.widget<AppButton>(submit).loadingSemanticsLabel,
    strings.gameReviewSubmitting,
  );
  expect(tester.widget<EditableText>(editor).readOnly, isTrue);
  expect(requests, [(gameId, 4, 'Excellent battles')]);

  response.completeError(StateError('Offline'));
  await tester.pumpAndSettle();
  expect(find.text(strings.gameReviewFailure), findsOneWidget);
  expect(
    tester.widget<EditableText>(editor).controller.text,
    '  Excellent battles  ',
  );
  expect(tester.widget<EditableText>(editor).readOnly, isFalse);

  response = Completer<void>();
  await tester.ensureVisible(submit);
  await tester.tap(submit);
  await tester.pump();
  expect(requests, [
    (gameId, 4, 'Excellent battles'),
    (gameId, 4, 'Excellent battles'),
  ]);
  response.complete();
  await tester.pumpAndSettle();
  expect(editor, findsNothing);
  expect(find.byType(GameFollowUpScreen), findsOneWidget);
  expect(find.text('Excellent battles'), findsOneWidget);
  expect(find.text('public_reviewer'), findsOneWidget);
  expect(details.loads, 2);
  expect(tester.takeException(), isNull);
}

final class _Details implements GameDetailsRepository {
  _Details(this.fixture);

  final String fixture;
  final reviews = DevGameReviews();
  var loads = 0;

  @override
  Future<Result<GameDetailsSnapshot>> details(
    String id, {
    required String languageCode,
  }) async {
    loads++;
    final value = parseGameDetails(reviews.mergeDetails(id, fixture));
    return Success(GameDetailsSnapshot(details: value, offline: false));
  }

  @override
  Future<void> clear() async {}
}
