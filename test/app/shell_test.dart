import 'dart:convert';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/app/bootstrap.dart';
import 'package:mygame_p2e/app/home_bindings.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/router/shop_transition.dart';
import 'package:mygame_p2e/app/platform/session_recovery_store.dart';
import 'package:mygame_p2e/core/storage/memory_json_store.dart';
import 'package:mygame_p2e/core/platform/device_inputs.dart';
import 'package:mygame_p2e/core/time/clock.dart';
import 'package:mygame_p2e/features/auth/auth.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/games/games_data.dart';
import 'package:mygame_p2e/features/games/games_widgets.dart';
import 'package:mygame_p2e/features/shop/shop.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/account_menu_content.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/navigation/push_once.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:mygame_p2e/shared/widgets/reel_card.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../tool/fake_backend/games_page.dart';

final _now = DateTime.utc(2026, 10, 24, 12);

class _FixtureGamesCatalog implements GamesCatalogRepository {
  const _FixtureGamesCatalog(this.catalog);
  final GamesCatalog catalog;

  @override
  Future<GamesCatalog> load(String language) async => catalog;
}

final class _ReelWebViewPlatform extends InAppWebViewPlatform {
  @override
  PlatformInAppWebViewWidget createPlatformInAppWebViewWidget(
    PlatformInAppWebViewWidgetCreationParams params,
  ) => _ReelWebViewWidget(params);
}

final class _ReelWebViewWidget extends PlatformInAppWebViewWidget {
  _ReelWebViewWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox.expand();

  @override
  T controllerFromPlatform<T>(PlatformInAppWebViewController controller) =>
      params.controllerFromPlatform!(controller) as T;

  @override
  void dispose() {}
}

final class _FixedClock implements Clock {
  const _FixedClock(this.value);
  final DateTime value;
  @override
  DateTime now() => value;
}

/// Development composition with in-process fakes, signed in at 402×1809.
Future<ProviderContainer> _signIn(
  WidgetTester tester, {
  String locale = 'en',
  AppEnvironment environment = AppEnvironment.dev,
  GamesCatalogRepository? games,
}) async {
  // Shell assertions exercise navigation/state; source motion has dedicated
  // bounded-time tests and includes an intentionally endless Mission stripe.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 1809);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    composeApp(
      config: AppConfig(environment: environment),
      includeHomeBindings: false,
      providerOverrides: [
        sessionRecoveryStoreProvider.overrideWithValue(MemoryJsonStore()),
        if (games == null)
          ...homeBindings(AppConfig(environment: environment))
              .where((override) => override.origin != questsRepositoryProvider),
        appLocaleProvider.overrideWithValue(Locale(locale)),
        clockProvider.overrideWithValue(_FixedClock(_now)),
        secondTickerProvider.overrideWith((_) => Stream.value(_now)),
        shopCatalogProvider.overrideWithValue(ShopCatalog.sample),
        questsRepositoryProvider.overrideWith(
          (_) => FakeQuestsRepository(
            Uri.parse('http://127.0.0.1:8788'),
            now: () => _now,
          ),
        ),
        // Navigation harness: explicit loaded data; HTTP errors/isolation have
        // their own integration coverage. This is never a product fallback.
        accountMenuContentProvider.overrideWith(
          (_) => const AsyncData(
            AccountMenuContent(username: 'navigation_fixture'),
          ),
        ),
        if (games != null)
          gamesCatalogRepositoryProvider.overrideWithValue(games),
      ],
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
  final container = ProviderScope.containerOf(
    tester.element(find.byType(AuthEntryScreen)),
  );
  container
      .read(sessionControllerProvider.notifier)
      .update(SessionStatus.signedIn);
  await container.read(questBoardProvider.future);
  await tester.pumpAndSettle();
  return container;
}

String _path(ProviderContainer container) =>
    container.read(appRouterProvider).routeInformationProvider.value.uri.path;

void main() {
  setUp(() => WidgetController.hitTestWarningShouldBeFatal = true);
  tearDown(() => WidgetController.hitTestWarningShouldBeFatal = false);

  for (final language in ['en', 'fa']) {
    testWidgets(
      'Home and Missions secondary game pages localize in $language',
      (tester) async {
        final container = await _signIn(
          tester,
          locale: language,
          environment: AppEnvironment.stage,
        );
        final router = container.read(appRouterProvider);
        Future<void> renderRoute() async {
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 600));
        }

        for (final base in [AppLocations.home, AppLocations.missionGames]) {
          final game = AppLocations.gameOn(base, 'sifu');
          router.go(game);
          await renderRoute();
          expect(find.byType(GameDetailsScreen), findsOneWidget);

          final reviews = AppLocations.reviewsOn(base, 'sifu');
          router.go(reviews);
          await renderRoute();
          expect(_path(container), reviews);
          expect(find.byType(GameFollowUpScreen), findsOneWidget);
          router.pop();
          await renderRoute();
          expect(_path(container), game);

          router.go('$game/about');
          await renderRoute();
          expect(find.byType(GameFollowUpScreen), findsOneWidget);
          router.pop();
          await renderRoute();
          expect(_path(container), game);

          final studio = AppLocations.studioOn(base, 'sloclap');
          router.push<void>(studio);
          await renderRoute();
          expect(find.byType(GamesStudioScreen), findsOneWidget);
          router.pop();
          await renderRoute();
          expect(find.byType(GameDetailsScreen), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );
  }

  testWidgets('Home Account menu opens Settings and returns to Home', (
    tester,
  ) async {
    final container = await _signIn(tester);
    tester.view.physicalSize = const Size(402, 850);
    await tester.pumpAndSettle();
    final avatar = find.byKey(const ValueKey('home.app-bar.profile.hit'));
    final close = find.byKey(const ValueKey('account.menu.close'));
    final scroll = find.byKey(const ValueKey('account.menu.scroll'));
    final homeScroll = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byKey(const ValueKey('home.page')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    homeScroll.position.jumpTo(6);
    await tester.pump();
    final offset = homeScroll.position.pixels;
    await tester.tap(avatar);
    await tester.tap(avatar, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(
      container.read(appRouterProvider).state.uri.path,
      AppLocations.accountMenu,
    );
    expect(scroll, findsOneWidget);
    expect(find.byType(AppNavigationBar).hitTestable(), findsNothing);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(
      container.read(appRouterProvider).state.uri.path,
      AppLocations.accountDestination('settings'),
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      container.read(appRouterProvider).state.uri.path,
      AppLocations.accountMenu,
    );
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(scroll, findsNothing);
    expect(homeScroll.position.pixels, offset);

    await tester.tap(avatar);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(scroll, findsNothing);
    expect(container.read(appRouterProvider).state.uri.path, AppLocations.home);
    expect(tester.takeException(), isNull);
  });

  testWidgets('game details open over the Mission games list and return', (
    tester,
  ) async {
    final container = await _signIn(tester);
    final router = container.read(appRouterProvider);
    await tester.tap(find.byKey(const ValueKey('mission')));
    await tester.pumpAndSettle();
    router.push<void>(AppLocations.missionGames);
    await tester.pumpAndSettle();
    expect(find.byType(GamesScreen), findsOneWidget);

    final context = tester.element(find.byType(GamesScreen));
    final location = AppLocations.gameOn(AppLocations.missionGames, 'sifu');
    Future<void> renderRoute() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    final first = pushOnce<void>(context, location);
    await pushOnce<void>(context, location);
    await renderRoute();
    expect(tester.takeException(), isNull);
    expect(
      tester.widget<GameDetailsScreen>(find.byType(GameDetailsScreen)).id,
      'sifu',
    );

    router.push<void>(
      AppLocations.reviewsOn(AppLocations.gameBaseOf(location), 'sifu'),
    );
    await renderRoute();
    expect(tester.takeException(), isNull);
    final reviews = tester.widget<GameFollowUpScreen>(
      find.byType(GameFollowUpScreen),
    );
    expect(reviews.id, 'sifu');
    expect(reviews.page, GameFollowUpPage.reviews);
    router.pop();
    await renderRoute();
    expect(find.byType(GameDetailsScreen), findsOneWidget);

    router.push<void>(AppLocations.gameFrom(location, 'clash_royal'));
    await renderRoute();
    expect(
      tester.widget<GameDetailsScreen>(find.byType(GameDetailsScreen)).id,
      'clash_royal',
    );
    router.pop();
    await renderRoute();
    expect(
      tester.widget<GameDetailsScreen>(find.byType(GameDetailsScreen)).id,
      'sifu',
    );

    router.pop();
    await renderRoute();
    await first;
    expect(find.byType(GamesScreen), findsOneWidget);

    pushOnce<void>(context, location);
    await renderRoute();
    expect(find.byType(GameDetailsScreen), findsOneWidget);
    router.pop();
    await renderRoute();
    expect(find.byType(GamesScreen), findsOneWidget);
  });

  testWidgets(
    'real Shop branch opens View All destinations above the shell and returns',
    (tester) async {
      final container = await _signIn(tester);
      await tester.tap(find.byKey(const ValueKey('shop')));
      await tester.pumpAndSettle();
      Finder action(String title) => find.descendant(
        of: find.ancestor(
          of: find.text(title),
          matching: find.byType(AppSectionHeader),
        ),
        matching: find.text('View All'),
      );
      await tester.ensureVisible(action('Coin Packs'));
      await tester.tap(action('Coin Packs'));
      await tester.pumpAndSettle();
      expect(container.read(appRouterProvider).state.uri.path, '/shop/coins');
      expect(find.byType(ShopCoinPacksScreen), findsOneWidget);
      expect(
        ModalRoute.of(tester.element(find.byType(ShopCoinPacksScreen)))!
            .settings,
        isA<ShopTransitionPage>(),
      );
      expect(find.byType(AppNavigationBar), findsNothing);
      await tester.tap(
        find.byKey(const ValueKey('shop.coins.page.app-bar.profile.hit')),
      );
      await tester.pumpAndSettle();
      expect(container.read(appRouterProvider).state.uri.path, '/shop');
      await tester.ensureVisible(action('MCI Packages'));
      final offset = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byKey(const ValueKey('shop.page')),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position
          .pixels;
      await tester.tap(action('MCI Packages'));
      await tester.pumpAndSettle();
      expect(
        container.read(appRouterProvider).state.uri.path,
        '/shop/packages',
      );
      expect(find.byType(ShopMciPackagesScreen), findsOneWidget);
      expect(
        ModalRoute.of(tester.element(find.byType(ShopMciPackagesScreen)))!
            .settings,
        isA<ShopTransitionPage>(),
      );
      await tester.tap(find.text('View All'));
      await tester.pumpAndSettle();
      expect(
        container.read(appRouterProvider).state.uri.path,
        '/shop/packages/internet',
      );
      expect(find.byType(ShopInternetPackagesScreen), findsOneWidget);
      expect(
        ModalRoute.of(tester.element(find.byType(ShopInternetPackagesScreen)))!
            .settings,
        isA<ShopTransitionPage>(),
      );
      container.read(appRouterProvider).pop();
      await tester.pumpAndSettle();
      container.read(appRouterProvider).pop();
      await tester.pumpAndSettle();
      expect(container.read(appRouterProvider).state.uri.path, '/shop');
      final restored = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byKey(const ValueKey('shop.page')),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position
          .pixels;
      expect(restored, offset);
      expect(tester.takeException(), isNull);
    },
  );

  for (final locale in ['en', 'fa']) {
    testWidgets('sign-in opens Home inside the five-tab shell in $locale', (
      tester,
    ) async {
      final container = await _signIn(tester, locale: locale);
      final strings = lookupAppLocalizations(Locale(locale));
      expect(_path(container), '/home');
      expect(find.byKey(const ValueKey('home.page')), findsOneWidget);
      final bar = tester.widget<AppNavigationBar>(
        find.byType(AppNavigationBar),
      );
      expect(bar.selectedDestinationId, 'home');
      expect(bar.destinations.map((d) => d.id), [
        'home',
        'mission',
        'games',
        'leaderboard',
        'shop',
      ]);
      expect(bar.destinations[1].badge?.label, locale == 'fa' ? '۱' : '1');
      expect(bar.destinations[3].label, strings.navLeaderboard);
      expect(bar.destinations[4].label, strings.navShop);
      expect(bar.destinations[4].badge?.label, locale == 'fa' ? '۲' : '2');
      final home = tester.getCenter(find.byKey(const ValueKey('home'))).dx;
      final shop = tester.getCenter(find.byKey(const ValueKey('shop'))).dx;
      expect(home, locale == 'fa' ? greaterThan(shop) : lessThan(shop));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a mouse drag pages the Home quest shelf', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 1809);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      composeApp(
        config: const AppConfig(environment: AppEnvironment.dev),
        includeHomeBindings: false,
        providerOverrides: [
          ...homeBindings(const AppConfig(environment: AppEnvironment.dev))
              .where((override) => override.origin != questsRepositoryProvider),
          sessionRecoveryStoreProvider.overrideWithValue(MemoryJsonStore()),
          clockProvider.overrideWithValue(_FixedClock(_now)),
          secondTickerProvider.overrideWith((_) => Stream.value(_now)),
          deviceMouseDragProvider.overrideWithValue(true),
          // D-497 made fa the default; this English geometry check pins en.
          appLocaleProvider.overrideWithValue(const Locale('en')),
          questsRepositoryProvider.overrideWith(
            (_) => FakeQuestsRepository(
              Uri.parse('http://127.0.0.1:8788'),
              now: () => _now,
            ),
          ),
        ],
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AuthEntryScreen)),
    );
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
    await tester.pumpAndSettle();
    final card = find.text('Clash Royal');
    await tester.scrollUntilVisible(
      card,
      500,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('home.page')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(card);
    final before = tester.getTopLeft(card).dx;
    await tester.drag(
      card,
      const Offset(-280, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(card).dx, lessThan(before - 200));
    expect(find.text('8 Ball Pool'), findsOneWidget);
  });

  testWidgets(
    'D-240 Home View More stays unmapped; explicit tab navigation returns',
    (tester) async {
      final container = await _signIn(tester);
      await tester.tap(find.text('View More').first);
      await tester.pumpAndSettle();
      expect(_path(container), '/home');
      await tester.tap(find.byKey(const ValueKey('games')));
      await tester.pumpAndSettle();
      expect(_path(container), '/games');
      expect(find.byType(GamesTabScreen), findsOneWidget);

      final router = container.read(appRouterProvider);
      router.push<void>(AppLocations.gamesSearch);
      await tester.pumpAndSettle();
      expect(find.byType(GamesSearchScreen), findsOneWidget);
      router.push<void>(AppLocations.studioOn(AppLocations.games, 'supercell'));
      await tester.pumpAndSettle();
      expect(find.byType(GamesStudioScreen), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(GamesSearchScreen), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(_path(container), AppLocations.games);

      await tester.tap(find.byKey(const ValueKey('home')));
      await tester.pumpAndSettle();
      expect(_path(container), '/home');

      final viewMissions = find.text('View All Missions');
      await tester.scrollUntilVisible(
        viewMissions,
        500,
        scrollable: find
            .descendant(
              of: find.byKey(const ValueKey('home.page')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(viewMissions);
      await tester.tap(viewMissions);
      await tester.pumpAndSettle();
      expect(_path(container), '/home');
      await tester.tap(find.byKey(const ValueKey('mission')));
      await tester.pumpAndSettle();
      expect(_path(container), '/missions');
      expect(find.byType(MissionScreen), findsOneWidget);
    },
  );

  testWidgets('Games header and search results open registered screens', (
    tester,
  ) async {
    final raw = await tester.runAsync(
      () => buildGamesCatalog(
        Directory('tool/fake_backend/fixtures/games'),
        'http://127.0.0.1:8788',
        'en',
      ),
    );
    final payload = jsonDecode(raw!) as Map<String, dynamic>;
    payload['modules'] = [];
    await _signIn(
      tester,
      games: _FixtureGamesCatalog(decodeGamesCatalog(payload)),
    );
    await tester.tap(find.byKey(const ValueKey('games')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('games.app-bar.search.hit')));
    await tester.pumpAndSettle();
    final searchField = tester.getRect(find.byType(AppSearchField));
    final searchBack = tester.getRect(
      find.byKey(const ValueKey('games.search.back.hit')),
    );
    expect(searchField.left, 72);
    expect(searchField.right, 386);
    expect(searchField.height, 48);
    expect(find.text('Search games or studios'), findsOneWidget);
    expect(searchBack.size, const Size.square(48));
    final discoverHeader = tester.widget<AppSectionHeader>(
      find.widgetWithText(AppSectionHeader, 'Discover games'),
    );
    expect(discoverHeader.badge, isNotNull);
    expect(discoverHeader.actionChevron, isFalse);
    expect(discoverHeader.onAction, isNotNull);
    expect(find.text('AD'), findsWidgets);
    final sponsoredShelf = find.byWidgetPredicate(
      (widget) =>
          widget is AppShelf &&
          widget.elementId == 'games.search.sponsored.shelf',
    );
    final topHeader = find.widgetWithText(AppSectionHeader, 'Top searches');
    // Saved 402 px Figma Search: shelf ends at 386, header starts at 418.
    expect(
      tester.getRect(topHeader).top - tester.getRect(sponsoredShelf).bottom,
      32,
    );
    final firstSuggestion = find.byType(SearchSuggestionRow).first;
    expect(
      tester
          .getRect(
            find.descendant(of: firstSuggestion, matching: find.byType(Image)),
          )
          .left,
      52,
    );
    final categories = find.byType(SearchCategoryTile);
    final firstCategory = tester.getRect(categories.at(0));
    final secondCategory = tester.getRect(categories.at(1));
    expect(firstCategory.width, 179);
    expect(secondCategory.left - firstCategory.right, 12);
    expect(secondCategory.top, firstCategory.top);
    await tester.enterText(find.byType(TextField), 'Chess');
    await tester.pumpAndSettle();
    expect(find.text('Studios'), findsOneWidget);
    expect(find.text('1 result'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Supercell');
    await tester.pumpAndSettle();
    final studioResult = find.descendant(
      of: find.byType(StudioSearchResultRow),
      matching: find.text('Supercell'),
    );
    await tester.tap(studioResult);
    await tester.pumpAndSettle();
    expect(find.byType(GamesStudioScreen), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('games.back-bar.back.hit')));
    await tester.pumpAndSettle();
    expect(studioResult, findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('games.search.back.hit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('games.app-bar.bookmark.hit')));
    await tester.pumpAndSettle();
    expect(find.byType(GamesBookmarksScreen), findsOneWidget);
    Navigator.of(tester.element(find.byType(GamesBookmarksScreen))).pop();
    await tester.pumpAndSettle();
    final preview = find.text('Bookmarked games');
    await tester.ensureVisible(preview);
    await tester.tap(preview);
    await tester.pumpAndSettle();
    expect(find.byType(AppSheet), findsOneWidget);
    expect(find.byType(GamesBookmarksScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Games opens the ad sheet and preserves the chart filter on Back',
    (tester) async {
      final raw = await tester.runAsync(
        () => buildGamesCatalog(
          Directory('tool/fake_backend/fixtures/games'),
          'http://127.0.0.1:8788',
          'en',
        ),
      );
      final payload = jsonDecode(raw!) as Map<String, dynamic>;
      final modules = (payload['modules'] as List).cast<Map<String, dynamic>>();
      payload['modules'] = [
        for (final module in modules)
          if (module['id'] == 'discover' || module['id'] == 'top') module,
      ];
      final container = await _signIn(
        tester,
        games: _FixtureGamesCatalog(decodeGamesCatalog(payload)),
      );
      await tester.tap(find.byKey(const ValueKey('games')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Why this ad?'));
      await tester.pumpAndSettle();
      expect(find.byType(AdExplanationContent), findsOneWidget);
      expect(find.text('This placement is sponsored.'), findsOneWidget);
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Trending'));
      await tester.pumpAndSettle();
      expect(find.byType(GameActionRow), findsNWidgets(3));
      await tester.tap(find.text('View All'));
      await tester.pumpAndSettle();
      final charts = find.byType(GamesChartsScreen);
      expect(charts, findsOneWidget);
      expect(
        tester.widget<GamesChartsScreen>(charts).initialFilter,
        'trending',
      );
      final router = container.read(appRouterProvider);
      expect(find.byType(GameActionRow), findsNWidgets(7));
      expect(tester.getRect(find.byType(GameActionRow).first).left, 28);
      expect(
        tester
            .widget<AppFilterChip>(
              find.widgetWithText(AppFilterChip, 'Trending'),
            )
            .presentation,
        AppFilterChipPresentation.gamesChart,
      );
      expect(
        tester.getSize(find.widgetWithText(AppButton, 'Play')).height,
        GamesComponentMetrics.chartActionHeight,
      );
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();
      final details = find.byType(GameDetailsScreen);
      expect(details, findsOneWidget);
      expect(tester.widget<GameDetailsScreen>(details).id, 'eight_ball_pool');
      router.pop();
      await tester.pumpAndSettle();
      expect(
        tester.widget<GamesChartsScreen>(charts).initialFilter,
        'trending',
      );

      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(GameActionRow), findsNWidgets(3));
      expect(
        tester
            .widget<AppFilterChip>(
              find.widgetWithText(AppFilterChip, 'Trending'),
            )
            .selected,
        isTrue,
      );
    },
  );

  testWidgets('Games opens a Reel with the rail above the full-width overlay', (
    tester,
  ) async {
    final previousPlatform = InAppWebViewPlatform.instance;
    InAppWebViewPlatform.instance = _ReelWebViewPlatform();
    if (previousPlatform != null) {
      addTearDown(() => InAppWebViewPlatform.instance = previousPlatform);
    }
    final raw = await tester.runAsync(
      () => buildGamesCatalog(
        Directory('tool/fake_backend/fixtures/games'),
        'http://127.0.0.1:8788',
        'en',
      ),
    );
    final payload = jsonDecode(raw!) as Map<String, dynamic>;
    final modules = (payload['modules'] as List).cast<Map<String, dynamic>>();
    final mainReels = modules.singleWhere((module) => module['id'] == 'reels');
    payload['modules'] = [
      mainReels,
      {
        ...mainReels,
        'id': 'alternate',
        'title': 'Selected highlights',
        'items': ['clash_showcase', 'sifu_combo', 'dome_preview'],
      },
    ];
    for (final reel
        in (payload['reels'] as List).cast<Map<String, dynamic>>()) {
      reel['media'] = 'https://example.test/${reel['id']}.mp4';
    }
    final container = await _signIn(
      tester,
      games: _FixtureGamesCatalog(decodeGamesCatalog(payload)),
    );
    tester.view.physicalSize = const Size(402, 874);
    tester.view.padding = const FakeViewPadding(top: 54);
    await tester.tap(find.byKey(const ValueKey('games')));
    await tester.pumpAndSettle();
    final header = find.widgetWithText(AppSectionHeader, 'Game reels');
    expect(tester.widget<AppSectionHeader>(header).onAction, isNull);
    await tester.tap(find.byType(ReelCard).hitTestable().first);
    await tester.pumpAndSettle();

    expect(find.byType(GamesReelScreen), findsOneWidget);
    final poster = find.byKey(const ValueKey('games.reel.poster'));
    expect(tester.getRect(poster), const Rect.fromLTWH(0, 0, 402, 874));
    final headerRect = tester.getRect(find.byType(ReelHeader));
    expect(headerRect, const Rect.fromLTWH(0, 58, 402, 56));
    final rail = tester.getRect(find.byType(ReelActionRail));
    final overlay = tester.getRect(find.byType(ReelGameOverlay));
    final progress = find.byType(AppProgressBar);
    expect(rail.bottom, lessThanOrEqualTo(overlay.top));
    expect(tester.getSize(progress), const Size(370, 3));
    expect(tester.getRect(progress).top, 850);
    expect(find.text('2.4K'), findsOneWidget);
    expect(find.text('186'), findsOneWidget);
    final cta = find.widgetWithText(AppButton, 'Install · +520 pts');
    expect(tester.getSize(cta), const Size(370, 52));
    expect(overlay.width, 402);
    final reelScreen = find.byType(GamesReelScreen);
    PlatformInAppWebViewWidgetCreationParams playback() =>
        tester.widget<InAppWebView>(find.byType(InAppWebView)).platform.params;
    expect(playback().initialSettings?.verticalScrollBarEnabled, isFalse);
    expect(playback().initialSettings?.horizontalScrollBarEnabled, isFalse);
    expect(playback().initialData?.data, contains('sifu_combo.mp4'));
    expect(
      find.descendant(of: reelScreen, matching: find.byType(Scrollbar)),
      findsNothing,
    );
    expect(
      find.descendant(
        of: reelScreen,
        matching: find.byType(SingleChildScrollView),
      ),
      findsNothing,
    );
    await tester.dragFrom(const Offset(160, 650), const Offset(0, -650));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('clash_showcase')), findsOneWidget);
    expect(playback().initialData?.data, contains('clash_showcase.mp4'));
    await tester.dragFrom(const Offset(160, 240), const Offset(0, 640));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sifu_combo')), findsOneWidget);
    expect(playback().initialData?.data, contains('sifu_combo.mp4'));
    container.read(appRouterProvider).pop();
    await tester.pumpAndSettle();
    expect(find.byType(ReelCard), findsWidgets);
    expect(find.byType(InAppWebView), findsNothing);

    final alternate = find.byKey(const ValueKey('sifu_combo')).last;
    await tester.ensureVisible(alternate);
    await tester.tap(alternate);
    await tester.pumpAndSettle();
    final selected = tester.widget<GamesReelScreen>(
      find.byType(GamesReelScreen),
    );
    expect(selected.moduleId, 'alternate');
    expect(selected.id, 'sifu_combo');
    expect(
      find.widgetWithText(ReelHeader, 'Selected highlights'),
      findsOneWidget,
    );
    await tester.dragFrom(const Offset(160, 650), const Offset(0, -650));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('dome_preview')), findsOneWidget);
    expect(
      find.widgetWithText(ReelHeader, 'Selected highlights'),
      findsOneWidget,
    );
    final router = container.read(appRouterProvider);
    router.push<void>(AppLocations.gamesSearch);
    await tester.pumpAndSettle();
    expect(find.byType(InAppWebView, skipOffstage: false), findsNothing);
    router.pop();
    await tester.pumpAndSettle();
    expect(playback().initialData?.data, contains('dome_preview.mp4'));
  });

  testWidgets('a game card opens details inside the same tab', (tester) async {
    final container = await _signIn(tester);
    final game = find.descendant(
      of: find.byType(GameCompactCard),
      matching: find.text('Sifu'),
    );
    await tester.tap(game);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('game.details.page')), findsOneWidget);
    expect(find.byType(AppNavigationBar), findsOneWidget);
    final bar = tester.widget<AppNavigationBar>(find.byType(AppNavigationBar));
    expect(bar.selectedDestinationId, 'home');
    await tester.tap(
      find.byKey(const ValueKey('game.details.app-bar.back.hit')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home.page')), findsOneWidget);
    expect(_path(container), '/home');

    await tester.scrollUntilVisible(
      find.text('Continue'),
      500,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('home.page')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('Continue'));
    // ensureVisible can leave the button under the fixed Navigator; lift it.
    await tester.drag(
      find.byKey(const ValueKey('home.page')),
      const Offset(0, -240),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.byType(QuestScreen), findsOneWidget);
  });

  testWidgets('signing out from a tab returns to Entry', (tester) async {
    final container = await _signIn(tester);
    await tester.tap(find.byKey(const ValueKey('leaderboard')));
    await tester.pumpAndSettle();
    expect(_path(container), '/leaderboard');
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedOut);
    await tester.pumpAndSettle();
    expect(_path(container), '/entry');
    expect(find.byType(AuthEntryScreen), findsOneWidget);
  });
}
