import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/app.dart' show appLocaleProvider;
import 'package:mygame_p2e/app/bootstrap.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/router/shop_transition.dart';
import 'package:mygame_p2e/app/platform/session_recovery_store.dart';
import 'package:mygame_p2e/core/storage/memory_json_store.dart';
import 'package:mygame_p2e/features/auth/auth.dart';
import 'package:mygame_p2e/features/shop/shop.dart';
import 'package:mygame_p2e/features/shop/src/data/shop_codec.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_physical_content.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  test(
    'catalog round trip retains module order, variants, products and media',
    () {
      final raw = ShopCodec.catalog(
        ShopCatalog.sample,
        mediaBase: 'http://127.0.0.1:8788',
      );
      final c = ShopCodec.readCatalog(Map<String, dynamic>.from(raw));
      expect(c.modules, ShopCatalog.sample.modules);
      expect(c.coinPresentation, ShopCoinPresentation.inline);
      expect(c.prizes.map((p) => p.key).toSet().length, 4);
      expect(c.prizes.first.title, 'iPhone 18 Pro');
      expect(
        c.prizes.first.detailImageUrl,
        'http://127.0.0.1:8788/shop/prize_iphone_detail.png',
      );
      expect(c.prizes.first.media.length, 2);
      expect(c.prizes.first.media.first.kind, ShopPrizeMediaKind.image);
      expect(
        c.prizes.first.media.first.url,
        startsWith('http://127.0.0.1:8788/'),
      );
      expect(c.vouchers.length, 2);
      expect(c.data.first.cash, 10000);
      raw['modules'] = ['prizes', 'coins'];
      expect(ShopCodec.readCatalog(Map<String, dynamic>.from(raw)).modules, [
        ShopModule.prizes,
        ShopModule.coins,
      ]);
    },
  );

  testWidgets(
    'revised Shop routes, two-column cards, body hit areas and media',
    (tester) async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const cache = MethodChannel('plugins.flutter.io/path_provider');
      const sensor = MethodChannel(
        'dev.fluttercommunity.plus/sensors/accelerometer',
      );
      messenger.setMockMethodCallHandler(
        cache,
        (_) async => Directory.systemTemp.path,
      );
      messenger.setMockMethodCallHandler(sensor, (_) async => null);
      addTearDown(() {
        messenger.setMockMethodCallHandler(cache, null);
        messenger.setMockMethodCallHandler(sensor, null);
      });
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      tester.view.padding = const FakeViewPadding(top: 54, bottom: 12);
      tester.view.viewPadding = const FakeViewPadding(top: 54, bottom: 12);
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        composeApp(
          config: const AppConfig(environment: AppEnvironment.dev),
          rootWrapper: (root) => RepaintBoundary(key: key, child: root),
          providerOverrides: [
            sessionRecoveryStoreProvider.overrideWithValue(MemoryJsonStore()),
            shopCatalogProvider.overrideWithValue(ShopCatalog.sample),
            // D-497 made fa the default; this English geometry check pins en.
            appLocaleProvider.overrideWithValue(const Locale('en')),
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
      final router = container.read(appRouterProvider);
      router.go(AppLocations.shop);
      await tester.pumpAndSettle();
      Future<void> capture(String name) async {
        for (final e in find.byType(Image).evaluate().toList()) {
          await tester.runAsync(
            () => precacheImage((e.widget as Image).image, e),
          );
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('build/shop-revision-$name.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }

      await capture('home');
      router.push(AppLocations.shopCoins);
      await tester.pumpAndSettle();
      final cards = find.byWidgetPredicate(
        (w) => w is ShopPackCard && w.kind == ShopPackKind.coin,
      );
      final a = tester.getRect(cards.at(0)), b = tester.getRect(cards.at(1));
      expect(a.size, const Size(180, 274));
      expect(a.top, b.top);
      expect(b.left - a.right, 10);
      // D-217: long values fit while all six cards share a height.
      final longCard = tester.getRect(cards.at(5));
      for (var index = 0; index < 6; index++) {
        expect(tester.getSize(cards.at(index)).height, a.height);
      }
      expect(
        tester
            .widgetList<Semantics>(
              find.descendant(
                of: cards.at(5),
                matching: find.byType(Semantics),
              ),
            )
            .any(
              (widget) =>
                  widget.properties.label == '6,000 Coins + 2,000 Bonus',
            ),
        isTrue,
      );
      final longCopy = find.descendant(
        of: cards.at(5),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is RichText &&
              widget.text.toPlainText().contains('2,000 Bonus'),
        ),
      );
      expect(longCopy, findsOneWidget);
      expect(tester.widget<RichText>(longCopy).maxLines, 1);
      expect(tester.getRect(longCopy).right, lessThanOrEqualTo(longCard.right));
      await tester.tapAt(a.topCenter + const Offset(0, 40));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppLocations.shopCoins);
      await capture('coins');
      tester.view.physicalSize = const Size(360, 874);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(cards.at(0)).dy,
        tester.getTopLeft(cards.at(1)).dy,
      );
      expect(tester.takeException(), isNull);
      tester.view.physicalSize = const Size(402, 874);
      router.pop();
      await tester.pumpAndSettle();
      final header = find.byWidgetPredicate(
        (w) => w is AppSectionHeader && w.elementId == 'shop.prizes.header',
      );
      await tester.dragUntilVisible(
        header,
        find.byKey(const ValueKey('shop.page')),
        const Offset(0, -300),
      );
      await tester.ensureVisible(header);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: header, matching: find.text('View All')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ShopPrizesScreen), findsOneWidget);
      expect(
        ModalRoute.of(tester.element(find.byType(ShopPrizesScreen)))!.settings,
        isA<ShopTransitionPage>(),
      );
      await capture('prizes');
      final first = find.byKey(const ValueKey('shop.prize.iphone-18-pro'));
      await tester.tapAt(tester.getRect(first).topCenter + const Offset(0, 40));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppLocations.shopPrize('iphone-18-pro'));
      expect(find.byType(ShopPrizeDetailsScreen), findsOneWidget);
      await capture('detail');
      await tester.drag(
        find.byKey(const ValueKey('shop.prize.details.scroll')),
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();
      final media = find.byWidgetPredicate(
        (w) => w is AppShelf && w.elementId == 'shop.prize.media',
      );
      await tester.ensureVisible(media);
      await tester.pumpAndSettle();
      await tester.drag(media, const Offset(-320, 0));
      await tester.pumpAndSettle();
      final dots = find.byWidgetPredicate(
        (w) => w is AppPageIndicator && w.elementId == 'shop.prize.media.pages',
      );
      expect(tester.widget<AppPageIndicator>(dots).index, 1);
      expect(tester.takeException(), isNull);
      final buyPoints = find.byWidgetPredicate(
        (w) => w is AppButton && w.elementId == 'shop.prize.buy-points',
      );
      await tester.ensureVisible(buyPoints);
      await tester.tap(buyPoints);
      await tester.pumpAndSettle();
      expect(find.text('Not enough points'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Not enough points')),
        const Offset(24, 612),
      );
      expect(tester.getRect(find.byType(ShopPhysicalReceipt)).top, 654);
      expect(
        tester.getSize(find.byType(ShopPhysicalReceipt)),
        const Size(370, 134),
      );
      await capture('insufficient');
      Navigator.of(
        tester.element(find.text('Not enough points')),
        rootNavigator: true,
      ).pop();
      await tester.pumpAndSettle();
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        buyPoints,
        find.byKey(const ValueKey('shop.prize.details.scroll')),
        const Offset(0, -400),
        maxIteration: 50,
      );
      await tester.tap(buyPoints);
      await tester.pumpAndSettle();
      expect(find.text('Not enough points'), findsOneWidget);
      expect(tester.takeException(), isNull);
      Navigator.of(
        tester.element(find.text('Not enough points')),
        rootNavigator: true,
      ).pop();
      await tester.pumpAndSettle();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      await tester.pumpAndSettle();
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(ShopPrizesScreen), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(ShopScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
}
