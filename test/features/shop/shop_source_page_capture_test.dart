import 'dart:io';
import 'dart:convert';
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
import 'package:mygame_p2e/app/platform/session_recovery_store.dart';
import 'package:mygame_p2e/core/storage/memory_json_store.dart';
import 'package:mygame_p2e/features/auth/auth.dart';
import 'package:mygame_p2e/features/shop/shop.dart';
import 'package:mygame_p2e/shared/session/session.dart';

void main() {
  testWidgets('actual Shop shell source viewport capture', (tester) async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const cacheChannel = MethodChannel('plugins.flutter.io/path_provider');
    const sensorChannel = MethodChannel(
      'dev.fluttercommunity.plus/sensors/accelerometer',
    );
    messenger.setMockMethodCallHandler(
      cacheChannel,
      (_) async => Directory.systemTemp.path,
    );
    messenger.setMockMethodCallHandler(sensorChannel, (_) async => null);
    addTearDown(() {
      messenger.setMockMethodCallHandler(cacheChannel, null);
      messenger.setMockMethodCallHandler(sensorChannel, null);
    });
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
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
    container.read(appRouterProvider).go('/shop');
    await tester.pumpAndSettle();
    for (final e in find.byType(Image).evaluate().toList()) {
      await tester.runAsync(() => precacheImage((e.widget as Image).image, e));
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    Future<void> capture(String name) => tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final picture = await boundary.toImage();
      final bytes = await picture.toByteData(format: ui.ImageByteFormat.png);
      final output = Directory('build/shop-source-page-capture')
        ..createSync(recursive: true);
      File('${output.path}/$name.png')
          .writeAsBytesSync(bytes!.buffer.asUint8List());
      picture.dispose();
      final boxes = [
        for (final e in find.byType(Text).evaluate())
          if (e.renderObject is RenderBox &&
              (e.renderObject! as RenderBox).hasSize)
            {
              'text':
                  (e.widget as Text).data ??
                  (e.widget as Text).textSpan?.toPlainText(),
              'x': (e.renderObject! as RenderBox).localToGlobal(Offset.zero).dx,
              'y': (e.renderObject! as RenderBox).localToGlobal(Offset.zero).dy,
              'height': (e.renderObject! as RenderBox).size.height,
            },
      ];
      File('${output.path}/$name.json').writeAsStringSync(jsonEncode(boxes));
    });
    await capture('shop-source-viewport-current');
    await tester.drag(
      find.byKey(const ValueKey('shop.page')),
      const Offset(0, -1200),
    );
    await tester.pumpAndSettle();
    for (final e in find.byType(Image).evaluate().toList()) {
      await tester.runAsync(() => precacheImage((e.widget as Image).image, e));
    }
    await tester.pumpAndSettle();
    await capture('shop-source-lower-current');
    tester.view.physicalSize = const Size(402, 2082);
    await tester.pumpAndSettle();
    for (final state in tester.stateList<ScrollableState>(
      find.byType(Scrollable),
    )) {
      if (state.position.axis == Axis.vertical) state.position.jumpTo(0);
    }
    await tester.pumpAndSettle();
    for (final e in find.byType(Image).evaluate().toList()) {
      await tester.runAsync(() => precacheImage((e.widget as Image).image, e));
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final e in find.byType(ShopPackCard).evaluate()) {
      final card = e.widget as ShopPackCard;
      expect(
        tester.getSize(find.byWidget(card)),
        card.kind == ShopPackKind.coin
            ? const Size(180, 274)
            : (card.progress != null
                  ? const Size(180, 274)
                  : const Size(180, 278)),
      );
    }
    final console = find.byWidgetPredicate(
      (w) =>
          w is ShopPhysicalPrizeCard &&
          w.imageFormat == ShopPrizeImageFormat.portrait,
    );
    expect(
      tester.getSize(
        find.descendant(of: console.first, matching: find.byType(Image)),
      ),
      const Size(48, 80),
    );
    await capture('shop-source-expand-current');
    tester.view.physicalSize = const Size(402, 874);
    container.read(appRouterProvider).push('/shop/coins');
    await tester.pumpAndSettle();
    for (final e in find.byType(Image).evaluate().toList()) {
      await tester.runAsync(() => precacheImage((e.widget as Image).image, e));
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final e in find.byType(ShopPackCard).evaluate()) {
      expect(tester.getSize(find.byWidget(e.widget)), const Size(180, 274));
    }
    expect(tester.getTopLeft(find.text('Coin Packs')).dy, 126);
    expect(
      tester.getTopLeft(find.byType(ShopPackCard).first),
      const Offset(16, 232),
    );
    await capture('coin-packs-source-viewport-current');
    tester.view.physicalSize = const Size(402, 1204);
    await tester.pumpAndSettle();
    // D-217 fits the long coin amount into one source-height line, removing
    // the old18px accidental wrap from the preceding card row.
    expect(tester.getTopLeft(find.byType(ShopPaymentNote)).dy, 1090);
    expect(tester.getSize(find.byType(ShopPaymentNote)), const Size(370, 56));
    await capture('coin-packs-source-expand-current');
    container.read(appRouterProvider).pop();
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(402, 874);
    container.read(appRouterProvider).push('/shop/packages');
    await tester.pumpAndSettle();
    for (final e in find.byType(Image).evaluate().toList()) {
      await tester.runAsync(() => precacheImage((e.widget as Image).image, e));
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.byType(ShopPointsInventory)),
      const Rect.fromLTWH(16, 212, 370, 68),
    );
    final calls = find.byWidgetPredicate(
      (w) => w is ShopCategoryCard && w.elementId == 'shop.packages.calls',
    );
    expect(tester.getRect(calls), const Rect.fromLTWH(16, 290, 180, 60));
    expect(
      tester.getRect(find.byType(ShopPackCard).first),
      const Rect.fromLTWH(16, 500, 180, 254),
    );
    await capture('mci-packs-source-viewport-current');
    tester.view.physicalSize = const Size(402, 1084);
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byType(ShopRewardsPassCard)),
      const Rect.fromLTWH(16, 786, 370, 288),
    );
    await capture('mci-packs-source-expand-current');
    container.read(appRouterProvider).push('/shop/packages/internet');
    tester.view.physicalSize = const Size(402, 930);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final internetCards = find.byType(ShopPackCard);
    expect(internetCards, findsNWidgets(6));
    expect(
      tester.getRect(internetCards.at(0)),
      const Rect.fromLTWH(16, 178, 180, 254),
    );
    expect(
      tester.getRect(internetCards.at(1)),
      const Rect.fromLTWH(206, 178, 180, 254),
    );
    expect(
      tester.getRect(internetCards.at(2)),
      const Rect.fromLTWH(16, 442, 180, 250),
    );
    expect(
      tester.getRect(internetCards.at(4)),
      const Rect.fromLTWH(16, 702, 180, 250),
    );
    await capture('internet-packs-source-current');
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
