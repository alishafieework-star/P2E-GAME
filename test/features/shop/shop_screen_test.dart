import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/features/shop/shop.dart';
import 'package:mygame_p2e/features/shop/shop_data.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/balance/fake_balance.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/profile/fake_profile.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  testWidgets('every Shop shelf reaches its final catalog card', (
    tester,
  ) async {
    await _pump(tester, const Locale('en'), catalog: ShopCatalog.sample);
    Finder shelf(String id) =>
        find.byWidgetPredicate((w) => w is AppShelf && w.elementId == id);
    void visible(Finder card) {
      final rect = tester.getRect(card);
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(402));
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(rect.bottom, lessThanOrEqualTo(874));
    }

    await tester.drag(shelf('shop.coins.shelf'), const Offset(-1000, 0));
    await tester.pumpAndSettle();
    visible(
      find.byWidgetPredicate(
        (w) => w is ShopPackCard && w.elementId == 'shop.coins.pack-5',
      ),
    );
    await tester.drag(
      find.byKey(const ValueKey('shop.page')),
      const Offset(0, -550),
    );
    await tester.pumpAndSettle();
    await tester.drag(shelf('shop.data.shelf'), const Offset(-1500, 0));
    await tester.pumpAndSettle();
    visible(
      find.byWidgetPredicate(
        (w) => w is ShopPackCard && w.elementId == 'shop.data.pack-4',
      ),
    );
    await tester.drag(
      find.byKey(const ValueKey('shop.page')),
      const Offset(0, -1000),
    );
    await tester.pumpAndSettle();
    visible(
      find.byWidgetPredicate(
        (w) =>
            w is ShopPhysicalPrizeCard && w.elementId == 'shop.prizes.card-1',
      ),
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'catalog banner shelf swipes manually and clamps when data shrinks',
    (tester) async {
      ShopCatalog fixture(int count) => ShopCatalog(
        status: ShopPageStatus.ready,
        modules: const [ShopModule.discount, ShopModule.coins],
        coins: ShopCatalog.sample.coins,
        banners: [
          for (var i = 0; i < count; i++)
            ShopBanner(
              id: 'test-$i',
              imageUrl: 'http://127.0.0.1:8788/shop/test_$i.png',
              placement: ShopBannerPlacement.discount,
            ),
        ],
      );
      // Network failures are deliberate: paging remains usable while artwork retries.
      await _pump(tester, const Locale('en'), catalog: fixture(2));
      final indicator = find.byWidgetPredicate(
        (w) =>
            w is AppPageIndicator && w.elementId == 'shop.promo.discount.pages',
      );
      final shelf = find.byWidgetPredicate(
        (w) => w is AppShelf && w.elementId == 'shop.promo.discount.shelf',
      );
      expect(tester.widget<AppPageIndicator>(indicator).index, 0);
      await tester.drag(shelf, const Offset(-370, 0));
      await tester.pumpAndSettle();
      expect(tester.widget<AppPageIndicator>(indicator).index, 1);
      await tester.pump(const Duration(seconds: 10));
      expect(tester.widget<AppPageIndicator>(indicator).index, 1);
      await _pump(tester, const Locale('en'), catalog: fixture(5));
      expect(tester.widget<AppPageIndicator>(indicator).count, 5);
      for (var i = 0; i < 5; i++) {
        await tester.drag(shelf, const Offset(-370, 0));
        await tester.pumpAndSettle();
      }
      expect(tester.widget<AppPageIndicator>(indicator).index, 4);
      await _pump(tester, const Locale('en'), catalog: fixture(1));
      expect(indicator, findsNothing);
      expect(tester.takeException(), isNull);
      await _pump(tester, const Locale('en'), catalog: fixture(0));
      expect(indicator, findsNothing);
      expect(shelf, findsNothing);
      await _pump(tester, const Locale('en'), catalog: fixture(5));
      expect(tester.widget<AppPageIndicator>(indicator).count, 5);
      expect(tester.widget<AppPageIndicator>(indicator).index, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('shop page lists the wireframe cast in both locales', (
    tester,
  ) async {
    await _pump(tester, const Locale('en'));
    expect(find.text('Store'), findsOneWidget);
    expect(find.text('Coin Packs'), findsOneWidget);
    expect(_coinNumber('100 Coins', '100'), findsWidgets);
    expect(_coinNumber('6,000 Coins', '6,000'), findsWidgets);
    expect(find.text('MCI Packages'), findsOneWidget);
    expect(find.text('1 GB Internet'), findsOneWidget);
    expect(find.text('Buy Pack'), findsWidgets);
    await _scrollTo('Physical prizes', tester);
    expect(find.text('Physical prizes'), findsOneWidget);
    expect(find.text('iPhone 18 Pro'), findsWidgets);
    expect(find.text('View Pack'), findsWidgets);
    expect(find.text('View All'), findsWidgets);

    await _pump(tester, const Locale('fa'));
    expect(find.text('فروشگاه'), findsWidgets);
    expect(_coinNumber('۱۰۰ سکه', '۱۰۰'), findsWidgets);
    expect(find.text('۱ گیگابایت اینترنت'), findsOneWidget);
    await _scrollTo('iPhone 18 Pro', tester);
    expect(find.text('iPhone 18 Pro'), findsWidgets);
  });

  testWidgets('shop opens coin packs, history, packages and payment', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      initialLocation: AppLocations.shop,
      routes: [
        GoRoute(
          path: AppLocations.accountMenu,
          builder: (_, _) => const Text('Account'),
        ),
        GoRoute(
          path: AppLocations.shop,
          builder: (_, _) =>
              const UiIdentityScope(routeName: 'shop', child: ShopScreen()),
          routes: [
            GoRoute(
              path: 'coins',
              builder: (_, _) => const UiIdentityScope(
                routeName: 'shop.coins',
                child: ShopCoinPacksScreen(),
              ),
            ),
            GoRoute(
              path: 'packages',
              builder: (_, _) => const UiIdentityScope(
                routeName: 'shop.packages',
                child: ShopMciPackagesScreen(),
              ),
              routes: [
                GoRoute(
                  path: 'internet',
                  builder: (_, _) => const UiIdentityScope(
                    routeName: 'shop.internet',
                    child: ShopInternetPackagesScreen(),
                  ),
                ),
              ],
            ),
            GoRoute(
              path: 'history',
              builder: (_, _) => const UiIdentityScope(
                routeName: 'shop.history',
                child: ShopHistoryScreen(),
              ),
            ),
            GoRoute(
              path: 'buy/:pack',
              builder: (_, state) => UiIdentityScope(
                routeName: 'shop.buy',
                child: ShopBuyCoinsScreen(
                  packIndex: int.parse(state.pathParameters['pack']!),
                ),
              ),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          balanceRepositoryProvider.overrideWithValue(
            const FakeBalanceRepository(),
          ),
          profileRepositoryProvider.overrideWithValue(
            const FakeProfileRepository(),
          ),
          shopRepositoryProvider.overrideWithValue(const FakeShopRepository()),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('shop.app-bar.profile.hit')));
    await tester.pumpAndSettle();
    expect(find.text('Account'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.descendant(
        of: find.byWidgetPredicate(
          (w) => w is ShopPackCard && w.elementId == 'shop.data.pack-0',
        ),
        matching: find.text('Buy Pack'),
      ),
      find.byKey(const ValueKey('shop.page')),
      const Offset(0, -240),
    );
    final dataBuy = find.descendant(
      of: find.byWidgetPredicate(
        (w) => w is ShopPackCard && w.elementId == 'shop.data.pack-0',
      ),
      matching: find.text('Buy Pack'),
    );
    await tester.ensureVisible(dataBuy);
    await tester.pumpAndSettle();
    await tester.tap(dataBuy);
    await tester.pumpAndSettle();
    expect(find.text('Redeem Pack'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('shop.redeem.cancel')));
    await tester.pumpAndSettle();
    expect(find.text('Payment confirmed'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('shop.app-bar.help.hit')));
    await tester.pumpAndSettle();
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Buy 5 GB Internet'), findsOneWidget);
    expect(find.text('Failed'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('shop.history.filter')));
    await tester.pumpAndSettle();
    expect(find.text('Transaction History Filter'), findsOneWidget);
    await tester.tap(find.text('Coin Packs'));
    await tester.pump();
    expect(find.text('All Methods'), findsOneWidget);
    await tester.tap(find.text('MCI Packages'));
    await tester.pump();
    expect(find.text('All Packages'), findsOneWidget);
    expect(find.text('Internet Packages'), findsOneWidget);
    expect(find.text('All Methods'), findsNothing);
    await tester.ensureVisible(
      find.byKey(const ValueKey('shop.history.filter.apply')),
    );
    await tester.tap(find.byKey(const ValueKey('shop.history.filter.apply')));
    await tester.pumpAndSettle();
    expect(find.text('Transaction History Filter'), findsNothing);
    expect(find.text('MCI Packages'), findsOneWidget);
    expect(find.text('Buy 5 GB Internet'), findsOneWidget);
    expect(find.text('Buy 1,300 Coins'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('shop.history.filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('shop.history.filter.clear')));
    await tester.pump();
    expect(find.text('All Methods'), findsOneWidget);
    expect(find.text('All Packages'), findsNothing);
    await tester.ensureVisible(
      find.byKey(const ValueKey('shop.history.filter.apply')),
    );
    await tester.tap(find.byKey(const ValueKey('shop.history.filter.apply')));
    await tester.pumpAndSettle();
    expect(find.text('All Transactions'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('shop.history.filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Coin Packs'));
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(const ValueKey('shop.history.filter.apply')),
    );
    await tester.tap(find.byKey(const ValueKey('shop.history.filter.apply')));
    await tester.pumpAndSettle();
    expect(find.text('Buy 1,300 Coins'), findsWidgets);
    expect(find.text('Buy 5 GB Internet'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('shop.history.filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('shop.history.filter.clear')));
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(const ValueKey('shop.history.filter.apply')),
    );
    await tester.tap(find.byKey(const ValueKey('shop.history.filter.apply')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Buy 5 GB Internet'));
    await tester.tap(find.text('Buy 5 GB Internet'));
    await tester.pumpAndSettle();
    expect(find.text('Payment confirmed'), findsNothing);
    expect(find.text('Order complete'), findsOneWidget);
    expect(find.text('Pack Price'), findsOneWidget);
    expect(find.text('My Game Points'), findsNothing);
    expect(find.text('5 GB Internet'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('shop.receipt.close')),
    );
    await tester.tap(find.byKey(const ValueKey('shop.receipt.close')));
    await tester.pumpAndSettle();
    expect(find.text('Payment confirmed'), findsNothing);
    await tester.ensureVisible(find.text('Buy 1,300 Coins').first);
    await tester.tap(find.text('Buy 1,300 Coins').first);
    await tester.pumpAndSettle();
    expect(find.text('Payment failed'), findsNothing);
    expect(
      tester
          .widgetList<ElementIdentity>(find.byType(ElementIdentity))
          .any((identity) => identity.variantId == '106:27389'),
      isTrue,
    );
    expect(find.text('Order failed'), findsOneWidget);
    expect(find.text('Payment confirmed'), findsNothing);
    expect(find.text('Total Price'), findsOneWidget);
    expect(find.text('Bank Card 6037 •••• 5046'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('shop.receipt.close')),
    );
    await tester.tap(find.byKey(const ValueKey('shop.receipt.close')));
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();
    for (final state in tester.stateList<ScrollableState>(
      find.byType(Scrollable),
    )) {
      if (state.position.axis == Axis.vertical && state.position.pixels != 0) {
        state.position.jumpTo(0);
      }
    }
    await tester.pump();

    await tester.tap(find.text('View All').first);
    await tester.pumpAndSettle();
    expect(
      find.text('Every pack in one place. Each one comes with bonus points.'),
      findsOneWidget,
    );
    expect(find.text('Buy Pack'), findsWidgets);
    await tester.tap(find.text('Buy Pack').first);
    await tester.pumpAndSettle();
    expect(find.text('Buy 100 Coin'), findsOneWidget);
    expect(find.text('Continue with Game Wallet'), findsOneWidget);
    await tester.tap(find.text('Continue with Game Wallet'));
    await tester.pumpAndSettle();
    expect(find.text('Payment confirmed'), findsOneWidget);
    expect(find.text('My Game Points'), findsWidgets);
    await tester.ensureVisible(
      find.byKey(const ValueKey('shop.receipt.close')),
    );
    await tester.tap(find.byKey(const ValueKey('shop.receipt.close')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Game Wallet'));
    await tester.pump();
    await tester.tap(find.text('Bank Card (IPG)'));
    await tester.pump();
    await tester.ensureVisible(find.text('Mobile Bill (DCB)'));
    await tester.tap(find.text('Mobile Bill (DCB)'));
    await tester.pump();
    expect(find.text('Left this month'), findsOneWidget);
    expect(find.text('550,000 / 1,000,000 IRR'), findsOneWidget);
    await tester.ensureVisible(find.text('Continue with Game Wallet'));
    await tester.tap(find.text('Continue with Game Wallet'));
    await tester.pumpAndSettle();
    expect(find.text('Check Your Messages'), findsOneWidget);
    expect(find.text('01:34'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('shop.bill.code.editor')),
      'A00000',
    );
    await tester.pumpAndSettle();
    expect(
      find.text('That code is not correct. Please try again.'),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('shop.bill.continue')));
    await tester.pumpAndSettle();
    expect(
      find.text('That code is not correct. Please try again.'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('shop.bill.code.editor')),
      'P46883',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('shop.bill.continue')));
    await tester.pumpAndSettle();
    expect(find.text('Payment confirmed'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('shop.receipt.close')),
    );
    await tester.tap(find.byKey(const ValueKey('shop.receipt.close')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();

    final packages = find.text('MCI Packages');
    await tester.dragUntilVisible(
      packages,
      find.byKey(const ValueKey('shop.page')),
      const Offset(0, -200),
    );
    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: packages,
          matching: find.byType(AppSectionHeader),
        ),
        matching: find.text('View All'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ready To Buy Packages'), findsOneWidget);
    expect(find.text('1 GB Internet'), findsOneWidget);
    expect(find.text('3 GB Internet'), findsOneWidget);
    expect(find.text('1,500 SMS'), findsOneWidget);
    expect(find.text('5 GB Internet'), findsNothing);
    expect(find.text('2,500 SMS'), findsNothing);
    expect(find.text('5,325'), findsWidgets);
    expect(find.text('Calls'), findsOneWidget);
    await tester.dragUntilVisible(
      find.text('Rewards Pass'),
      find.byKey(const ValueKey('shop.packages.page')),
      const Offset(0, -240),
    );
    expect(find.text('Rewards Pass'), findsOneWidget);
    await tester.dragUntilVisible(
      find.text('Buy Pack').first,
      find.byKey(const ValueKey('shop.packages.page')),
      const Offset(0, 240),
    );
    await tester.ensureVisible(find.text('Buy Pack').first);

    await tester.tap(find.text('Buy Pack').first);
    await tester.pumpAndSettle();
    expect(find.text('Redeem Pack'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('shop.redeem.confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Payment confirmed'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('shop.receipt.close')),
    );
    await tester.tap(find.byKey(const ValueKey('shop.receipt.close')));
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.text('Calls'),
      find.byKey(const ValueKey('shop.packages.page')),
      const Offset(0, 240),
    );
    await tester.ensureVisible(find.text('Calls'));
    await tester.tap(find.text('Calls'));
    await tester.pumpAndSettle();
    expect(find.text('Internet Packages'), findsNothing);
    expect(find.text('Ready To Buy Packages'), findsOneWidget);
    await tester.tap(find.text('View All'));
    await tester.pumpAndSettle();
    expect(find.text('Internet Packages'), findsOneWidget);
    await tester.dragUntilVisible(
      find.text('Unlimited Internet'),
      find.byKey(const ValueKey('shop.internet.page')),
      const Offset(0, -240),
    );
    expect(find.text('84 %'), findsOneWidget);
    await tester.dragUntilVisible(
      find.text('5 GB Internet'),
      find.byKey(const ValueKey('shop.internet.page')),
      const Offset(0, 240),
    );
    await tester.tap(find.text('5 GB Internet'));
    await tester.pumpAndSettle();
    expect(find.text('Redeem Pack'), findsOneWidget);
    expect(find.text('30 Days'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('shop.redeem.cancel')));
    await tester.pumpAndSettle();
    expect(find.text('Payment confirmed'), findsNothing);
    await tester.dragUntilVisible(
      find.text('1 GB Internet'),
      find.byKey(const ValueKey('shop.internet.page')),
      const Offset(0, 240),
    );
    await tester.tap(find.text('1 GB Internet'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('shop.redeem.confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Payment confirmed'), findsOneWidget);
    expect(find.text('7 Days'), findsOneWidget);
    expect(find.text('30 Days'), findsNothing);
  });

  testWidgets('shop page keeps loading, empty, error and offline', (
    tester,
  ) async {
    await _pump(tester, const Locale('en'), catalog: ShopCatalog.loading);
    expect(find.text('Loading the shop'), findsOneWidget);

    await _pump(tester, const Locale('en'), catalog: ShopCatalog.empty);
    expect(find.text('The shop is empty'), findsOneWidget);

    await _pump(tester, const Locale('en'), catalog: ShopCatalog.failed);
    expect(find.text("The shop couldn't load."), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    await _pump(tester, const Locale('en'), catalog: ShopCatalog.offline);
    expect(find.text('You are offline. Please try again.'), findsOneWidget);
  });

  testWidgets('shop page lays out at text scale 2', (tester) async {
    await _pump(tester, const Locale('en'), textScale: 2);
    expect(tester.takeException(), isNull);
    expect(find.text('Store'), findsOneWidget);
  });
}

Future<void> _scrollTo(String text, WidgetTester tester) async {
  await tester.drag(
    find.byKey(const ValueKey('shop.page')),
    const Offset(0, -1600),
  );
  await tester.pump();
  expect(find.text(text), findsWidgets);
}

Future<void> _pump(
  WidgetTester tester,
  Locale locale, {
  ShopCatalog? catalog,
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 874);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        balanceRepositoryProvider.overrideWithValue(
          const FakeBalanceRepository(),
        ),
        profileRepositoryProvider.overrideWithValue(
          const FakeProfileRepository(),
        ),
        shopRepositoryProvider.overrideWithValue(const FakeShopRepository()),
        if (catalog != null) shopCatalogProvider.overrideWithValue(catalog),
      ],
      child: MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: true,
          ),
          child: child!,
        ),
        home: const UiIdentityScope(routeName: 'shop', child: ShopScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  for (final state in tester.stateList<ScrollableState>(
    find.byType(Scrollable),
  )) {
    if (state.position.axis == Axis.vertical && state.position.pixels != 0) {
      state.position.jumpTo(0);
    }
  }
  await tester.pump();
}

Finder _coinNumber(String label, String amount) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is ShopPackCard && widget.valueLabel == label,
  ),
  matching: find.byWidgetPredicate(
    (w) =>
        (w is Text &&
            (w.data == amount ||
                (w.textSpan?.toPlainText().startsWith('$amount ') ?? false))) ||
        (w is RichText && w.text.toPlainText().startsWith('$amount ')),
  ),
);
