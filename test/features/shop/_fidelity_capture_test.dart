import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/features/shop/shop.dart';
import 'package:mygame_p2e/features/shop/shop_data.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/receipt_confetti.dart';
import 'package:mygame_p2e/features/shop/src/data/shop_repository_client.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/balance/fake_balance.dart';
import 'package:mygame_p2e/shared/profile/fake_profile.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';
import 'package:mygame_p2e/shared/widgets/quest_progress.dart'
    show QuestStepReward;
import 'package:mygame_p2e/shared/widgets/countdown.dart' show CountdownUnit;

const output = 'build/shop-fidelity-capture';
void main() {
  setUpAll(() => Directory(output).create(recursive: true));
  testWidgets('temporary Mission audit capture with Figma content', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(370, 315);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: UiIdentityScope(
            routeName: 'audit.mission',
            child: Scaffold(
              body: QuestCard(
                elementId: 'audit.mission',
                icon: const AssetImage(
                  'docs/snapshots/2026-10-24_home/assets/quest_icon_1.png',
                ),
                gameName: 'Clash Royal',
                creator: 'Supercell',
                actionLabel: 'Continue',
                caption: 'Free to Play',
                rewards: const [
                  QuestStepReward(amount: '+250', unit: 'pts'),
                  QuestStepReward(amount: '+500', unit: 'pts'),
                  QuestStepReward(amount: '1,000', unit: 'pts'),
                ],
                completed: 2,
                started: true,
                progressLabel: 'Completed 2 of 3',
                status: const [
                  QuestStatusPart('Completed'),
                  QuestStatusPart('2', numeric: true),
                  QuestStatusPart('of'),
                  QuestStatusPart('3', numeric: true),
                ],
                total: const QuestTotal(
                  earned: '750',
                  possible: '1,750',
                  unit: 'pts',
                ),
                countdown: const [
                  CountdownUnit(digits: '00', label: 'Day'),
                  CountdownUnit(digits: '06', label: 'Hour'),
                  CountdownUnit(digits: '47', label: 'Minute'),
                  CountdownUnit(digits: '49', label: 'Second'),
                ],
                countdownLabel: 'Time left',
                onAction: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump(const Duration(milliseconds: 2600));
    final imageElement = find.byType(Image).evaluate().first;
    await tester.runAsync(
      () => precacheImage((imageElement.widget as Image).image, imageElement),
    );
    await tester.pump();
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$output/dart-mission.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
    });
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('temporary audit captures actual Shop UI without baselines', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final captureKey = GlobalKey();
    final repository = _CaptureShopRepository();
    final transactionWidgets = <String, ShopTransactionCard>{};
    final router = GoRouter(
      initialLocation: '/history',
      routes: [
        GoRoute(
          path: '/history',
          builder: (_, _) => const UiIdentityScope(
            routeName: 'shop.history',
            child: ShopHistoryScreen(),
          ),
        ),
        GoRoute(
          path: '/buy',
          builder: (_, _) => const UiIdentityScope(
            routeName: 'shop.buy',
            child: ShopBuyCoinsScreen(packIndex: 1),
          ),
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
          shopRepositoryProvider.overrideWithValue(repository),
        ],
        child: RepaintBoundary(
          key: captureKey,
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            routerConfig: router,
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                padding: const EdgeInsets.only(top: 54, bottom: 12),
                viewPadding: const EdgeInsets.only(top: 54, bottom: 12),
              ),
              child: child!,
            ),
          ),
        ),
      ),
    );
    Future<void> advance(int ms) async {
      for (var t = 0; t < ms; t += 50) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> capture(String name, {bool finalReceipt = false}) async {
      if (finalReceipt) {
        final particles = find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint && widget.painter is ReceiptConfettiPainter,
        );
        for (
          var frame = 0;
          frame < 600 && particles.evaluate().isNotEmpty;
          frame++
        ) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(
          particles,
          findsNothing,
          reason:
              'Figma final-state captures exclude the completed celebration.',
        );
      }
      for (final e in find.byType(Image).evaluate().toList()) {
        await tester.runAsync(
          () => precacheImage((e.widget as Image).image, e),
        );
      }
      await tester.pump();
      final boundary =
          captureKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      final texts = <Map<String, Object?>>[];
      for (final e in find.byType(Text).evaluate()) {
        final w = e.widget as Text;
        final box = e.renderObject;
        if (box is RenderBox && box.hasSize) {
          final p = box.localToGlobal(Offset.zero);
          texts.add({
            'text': w.data ?? w.textSpan?.toPlainText(),
            'x': p.dx,
            'y': p.dy,
            'w': box.size.width,
            'h': box.size.height,
          });
        }
      }
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('$output/dart-$name.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        await File('$output/dart-$name.json').writeAsString(jsonEncode(texts));
        image.dispose();
      });
    }

    Future<void> press(String key) async {
      final f = find.byKey(ValueKey(key));
      await tester.ensureVisible(f);
      await tester.tap(f);
      await advance(500);
    }

    await advance(600);
    await capture('history');
    final filterVisual = find.descendant(
      of: find.byKey(const ValueKey('shop.history.filter')),
      matching: find.byType(Material),
    );
    expect(tester.getSize(filterVisual), const Size(76, 34));
    expect(tester.getRect(filterVisual).top, 126);
    final firstOlderRow = find.byWidgetPredicate(
      (widget) =>
          widget is ShopTransactionCard &&
          widget.elementId == 'shop.history.row-3',
    );
    expect(tester.getRect(firstOlderRow).top, 532);
    for (final row in tester.widgetList<ShopTransactionCard>(
      find.byType(ShopTransactionCard),
    )) {
      transactionWidgets[row.elementId] = row;
    }
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await advance(400);
    for (final row in tester.widgetList<ShopTransactionCard>(
      find.byType(ShopTransactionCard),
    )) {
      transactionWidgets[row.elementId] = row;
    }
    await tester.drag(find.byType(ListView), const Offset(0, 1500));
    await advance(400);
    await press('shop.history.filter');
    await capture('filter-all');
    await tester.tap(find.text('Coin Packs'));
    await advance(100);
    await capture('filter-coins');
    await tester.tap(find.text('MCI Packages'));
    await advance(100);
    await capture('filter-mci');
    await press('shop.history.filter.clear');
    await press('shop.history.filter.apply');
    await tester.tap(find.text('Buy 5 GB Internet'));
    await advance(400);
    await capture('history-receipt-processing');
    await advance(1000);
    await capture('history-receipt-printing');
    await advance(3000);
    await capture('history-receipt-success', finalReceipt: true);
    await press('shop.receipt.close');
    await tester.ensureVisible(find.text('Buy 2,800 Coins').first);
    await tester.tap(find.text('Buy 2,800 Coins').first);
    await advance(400);
    await capture('history-coins-processing');
    await advance(1000);
    await capture('history-coins-printing');
    await advance(3000);
    await capture('history-coins-success', finalReceipt: true);
    await press('shop.receipt.close');
    await tester.ensureVisible(find.text('Buy 1,300 Coins').first);
    await tester.tap(find.text('Buy 1,300 Coins').first);
    await advance(4500);
    await capture('history-coins-failed', finalReceipt: true);
    await press('shop.receipt.close');
    repository.failGoods = true;
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ShopHistoryScreen)),
    );
    container.invalidate(shopHistoryProvider);
    await advance(500);
    await tester.ensureVisible(find.text('Buy 5 GB Internet'));
    await tester.tap(find.text('Buy 5 GB Internet'));
    await advance(4500);
    await capture('history-goods-failed', finalReceipt: true);
    await press('shop.receipt.close');
    tester.view.physicalSize = const Size(402, 946);
    router.go('/buy');
    await advance(600);
    await capture('buy-points');
    for (final method in ['wallet', 'bank', 'bill']) {
      final label = {
        'wallet': 'My Game Wallet',
        'bank': 'Bank Card (IPG)',
        'bill': 'Mobile Bill (DCB)',
      }[method]!;
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await advance(500);
      await tester.drag(find.byType(ListView), const Offset(0, 1200));
      await advance(300);
      await capture('buy-$method');
    }
    await tester.ensureVisible(find.text('Continue with Game Wallet'));
    await tester.tap(find.text('Continue with Game Wallet'));
    await advance(500);
    await capture('otp-empty');
    await tester.enterText(
      find.byKey(const ValueKey('shop.bill.code.editor')),
      'A00000',
    );
    await advance(100);
    await capture('otp-full');
    await press('shop.bill.continue');
    await capture('otp-error');
    await tester.enterText(
      find.byKey(const ValueKey('shop.bill.code.editor')),
      'P46883',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('shop.bill.continue')));
    await tester.pump();
    await advance(200);
    await capture('otp-success');
    await advance(600);
    tester.view.physicalSize = const Size(402, 874);
    await capture('checkout-receipt-processing');
    await advance(1100);
    await capture('checkout-receipt-printing');
    await advance(3000);
    await capture('checkout-receipt-success', finalReceipt: true);
    await press('shop.receipt.close');
    repository.failCheckout = true;
    await tester.ensureVisible(find.text('Bank Card (IPG)'));
    await tester.tap(find.text('Bank Card (IPG)'));
    await advance(300);
    await tester.ensureVisible(find.text('Continue with Game Wallet'));
    await tester.tap(find.text('Continue with Game Wallet'));
    await advance(4500);
    await capture('checkout-receipt-failed', finalReceipt: true);
    const rowNodes = {
      0: '25374',
      1: '25375',
      2: '25376',
      3: '25387',
      4: '25388',
      5: '25389',
      7: '25390',
    };
    tester.view.physicalSize = const Size(370, 82);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    for (final entry in rowNodes.entries) {
      final row = transactionWidgets['shop.history.row-${entry.key}'];
      expect(
        row,
        isNotNull,
        reason: 'Source transaction ${entry.value} was built',
      );
      await tester.pumpWidget(
        RepaintBoundary(
          key: captureKey,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            home: UiIdentityScope(
              routeName: 'audit.transaction',
              child: Builder(
                builder: (context) => Material(
                  color: ShopRoles.canvas.resolve(context),
                  child: Center(child: row),
                ),
              ),
            ),
          ),
        ),
      );
      await advance(300);
      await capture('transaction-${entry.value}');
    }
    await tester.pumpWidget(const SizedBox.shrink());
    tester.view.physicalSize = const Size(402, 874);
    final theme = AppThemeFactory.build(
      brightness: Brightness.dark,
      skin: productSkin,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          shopRepositoryProvider.overrideWithValue(repository),
          balanceRepositoryProvider.overrideWithValue(
            const FakeBalanceRepository(),
          ),
          profileRepositoryProvider.overrideWithValue(
            const FakeProfileRepository(),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const UiIdentityScope(
            routeName: 'audit.shop',
            child: ShopScreen(),
          ),
        ),
      ),
    );
    await advance(600);
    final card = tester
        .widgetList<ShopPackCard>(find.byType(ShopPackCard))
        .firstWhere((card) => card.kind == ShopPackKind.coin);
    await tester.pumpWidget(const SizedBox.shrink());
    tester.view.physicalSize = const Size(180, 274);
    await tester.pumpWidget(
      RepaintBoundary(
        key: captureKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: UiIdentityScope(
            routeName: 'audit.pack',
            child: Builder(
              builder: (context) => Material(
                color: ShopRoles.canvas.resolve(context),
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: card,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await advance(300);
    await capture('coin-card');
    // Master Shop Card 20122:322 (D-419) is 180x274 including its CTA.
    expect(tester.getSize(find.byType(ShopPackCard)), const Size(180, 274));
    expect(tester.getRect(find.text('Pack Value')).top, 101);
    expect(tester.getRect(find.text('Pack Price')).top, 157);
    await tester.pumpWidget(const SizedBox.shrink());
    await advance(100);
  });
}

class _CaptureShopRepository extends ShopRepositoryClient {
  bool failGoods = false;
  bool failCheckout = false;
  @override
  Future<ShopApiResponse> send(
    String path, {
    Map<String, Object?>? body,
  }) async {
    final result = await const FakeShopRepository().send(path, body: body);
    if (path == 'history' && failGoods) {
      final payload = jsonDecode(result.body) as Map<String, dynamic>;
      (payload['rows'] as List).first['succeeded'] = false;
      return ShopApiResponse(result.status, jsonEncode(payload));
    }
    if (path == 'checkout' && failCheckout) {
      final payload = jsonDecode(result.body) as Map<String, dynamic>;
      payload['succeeded'] = false;
      return ShopApiResponse(result.status, jsonEncode(payload));
    }
    return result;
  }
}
