import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/shop.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  testWidgets('shop widgets build in Light, Dark and RTL', (tester) async {
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(_host(brightness: brightness, child: _gallery()));
      expect(find.bySemanticsLabel('100 Coins'), findsOneWidget);
      expect(find.text('1 GB'), findsOneWidget);
      expect(find.text('Headset'), findsOneWidget);
      expect(find.text('Pay with points or cash'), findsOneWidget);
      expect(find.text('Internet'), findsOneWidget);
      expect(find.text('5,325'), findsOneWidget);
      expect(find.text('Wallet'), findsOneWidget);
      expect(find.text('Coin pack'), findsOneWidget);
      expect(find.text('Apply'), findsOneWidget);
      expect(find.text('Bought coins'), findsOneWidget);
      expect(find.text('All transactions'), findsOneWidget);
      expect(find.text('Season 1'), findsOneWidget);
      expect(find.text('My Game Plus'), findsOneWidget);
      expect(find.text('No ads'), findsOneWidget);
      expect(find.text('Monthly'), findsOneWidget);
    }

    await tester.pumpWidget(_host(rtl: true, child: _rtlGallery()));
    expect(find.bySemanticsLabel('۱۰۰ سکه'), findsOneWidget);
    expect(find.text('یک گیگ'), findsOneWidget);
    expect(find.text('هدست'), findsOneWidget);
    expect(find.text('پرداخت با امتیاز'), findsOneWidget);
    expect(find.text('اینترنت'), findsOneWidget);
    expect(find.text('۵٬۳۲۵'), findsOneWidget);
    expect(find.text('کیف پول'), findsOneWidget);
    expect(find.text('بسته سکه'), findsOneWidget);
    expect(find.text('اعمال'), findsOneWidget);
    expect(find.text('خرید سکه'), findsOneWidget);
    expect(find.text('فصل اول'), findsOneWidget);
    expect(find.text('مای‌گیم پلاس'), findsOneWidget);
    expect(find.text('بدون تبلیغ'), findsOneWidget);
    expect(find.text('ماهانه'), findsOneWidget);
  });

  testWidgets('rewards pass fill starts when the track scrolls into view', (
    tester,
  ) async {
    const card = ShopRewardsPassCard(
      elementId: 'shop.rewards-pass.reveal',
      title: 'Rewards',
      body: 'Points are never spent.',
      seasonLabel: 'Season 1',
      daysLeft: '12 days',
      pointsLabel: '40 pts',
      nextRewardLabel: 'Next',
      nextRewardAmount: '80 pts',
      completedSteps: 4,
      ctaLabel: 'Open pass',
    );
    await tester.pumpWidget(
      _host(
        reduced: false,
        child: const Column(children: [SizedBox(height: 2000), card]),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));
    final hidden = debugShopRewardsTrackFill(
      tester.element(find.byType(ShopRewardsPassCard)),
    );
    expect(hidden, isNotNull);
    expect(hidden!.value, 0);
    expect(hidden.animating, isFalse);

    await tester.scrollUntilVisible(find.byType(ShopRewardsPassCard), 500);
    await tester.pump();
    final revealed = debugShopRewardsTrackFill(
      tester.element(find.byType(ShopRewardsPassCard)),
    );
    expect(revealed, isNotNull);
    expect(revealed!.animating || revealed.value > 0, isTrue);
  });

  testWidgets('inline Pack Value stays on one line at a common card height', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      for (final rtl in [false, true]) {
        for (final scale in [1.0, 2.0]) {
          final unit = rtl ? 'سکه' : 'Coins';
          final bonusUnit = rtl ? 'پاداش' : 'Bonus';
          final amounts = rtl ? ['۶۰۰', '۶٬۰۰۰'] : ['600', '6,000'];
          final bonuses = rtl ? ['۱۰۰', '۲٬۰۰۰'] : ['100', '2,000'];
          await tester.pumpWidget(
            _host(
              brightness: brightness,
              rtl: rtl,
              scale: scale,
              child: Row(
                children: [
                  for (var index = 0; index < amounts.length; index++)
                    SizedBox(
                      width: 160,
                      child: ShopPackCard.coin(
                        elementId: 'shop.coin.pack-$index',
                        presentation: ShopCoinCardPresentation.inline,
                        valueLabel: amounts[index],
                        detailLabel: bonuses[index],
                        coinText: ShopCoinCardText(
                          amount: amounts[index],
                          unit: unit,
                          bonus: bonuses[index],
                          bonusUnit: bonusUnit,
                          plus: '+',
                        ),
                        pointsAmount: index == 0 ? '100' : '5,500',
                        pointsUnit: 'pts',
                        cashAmount: index == 0 ? '10,000' : '500,000',
                        cashUnit: 'IRR',
                      ),
                    ),
                ],
              ),
            ),
          );
          await tester.pumpAndSettle();
          final cards = find.byType(ShopPackCard);
          expect(tester.getSize(cards.first), tester.getSize(cards.last));
          final label = '${amounts.last} $unit + ${bonuses.last} $bonusUnit';
          final line = find.byWidgetPredicate(
            (widget) =>
                widget is RichText && widget.text.toPlainText() == label,
          );
          expect(tester.widget<RichText>(line).maxLines, 1);
          expect(
            tester.getRect(cards.last).contains(tester.getCenter(line)),
            isTrue,
          );
          expect(tester.getRect(line).width, lessThan(160));
          expect(tester.takeException(), isNull);
        }
      }
    }
  });

  testWidgets(
    'coin card grows for 2x numbers and units in both themes and directions',
    (tester) async {
      for (final brightness in Brightness.values) {
        for (final rtl in [false, true]) {
          await tester.pumpWidget(
            _host(
              brightness: brightness,
              rtl: rtl,
              scale: 2,
              child: ShopPackCard.coin(
                elementId: 'shop.coin.scaled',
                valueLabel: rtl ? '۶٬۰۰۰ سکه' : '6,000 Coins',
                detailLabel: rtl ? '۲٬۰۰۰ پاداش' : '2,000 Bonus',
                coinText: ShopCoinCardText(
                  amount: rtl ? '۶٬۰۰۰' : '6,000',
                  unit: rtl ? 'سکه' : 'Coins',
                  bonus: rtl ? '۲٬۰۰۰' : '2,000',
                  bonusUnit: rtl ? 'پاداش' : 'Bonus',
                  plus: '+',
                  tokenAmount: rtl ? '+۷۵۰' : '+750',
                  tokenUnit: 'T',
                ),
                tokenLabel: rtl ? '+۷۵۰ T' : '+750 T',
                valueCaption: rtl ? 'مقدار بسته' : 'Pack Value',
                priceCaption: rtl ? 'قیمت بسته' : 'Pack Price',
                pointsAmount: rtl ? '۵٬۵۰۰' : '5,500',
                pointsUnit: rtl ? 'امتیاز' : 'pts',
                cashAmount: rtl ? '۵۰۰٬۰۰۰' : '500,000',
                cashUnit: rtl ? 'ریال' : 'IRR',
                showCta: true,
                ctaLabel: rtl ? 'خرید بسته' : 'Buy Pack',
                onCta: () {},
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(
            tester.getSize(find.byType(ShopPackCard)).height,
            greaterThan(276),
          );
          await tester.ensureVisible(find.text(rtl ? 'خرید بسته' : 'Buy Pack'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
    },
  );

  testWidgets('pack card calls its action and hides progress by default', (
    tester,
  ) async {
    var bought = 0;
    await tester.pumpWidget(
      _host(
        child: ShopPackCard.data(
          elementId: 'shop.pack-card.data-action',
          icon: const AssetAppIcon(AppIconId.cloudDownload, decorative: true),
          valueLabel: '1 GB',
          detailLabel: '30 days',
          pointsAmount: '2,000',
          pointsUnit: 'pts',
          previousPoints: '6,500',
          showCta: true,
          claimable: true,
          ctaLabel: 'Buy pack',
          onCta: () => bought++,
        ),
      ),
    );
    expect(find.textContaining('6,500', findRichText: true), findsOneWidget);
    await tester.tap(find.text('Buy pack'));
    expect(bought, 1);
    expect(find.byType(AppProgressBar), findsNothing);
  });

  testWidgets('payment selection fades in and out and honors reduced motion', (
    tester,
  ) async {
    for (final reduced in [false, true]) {
      final selected = ValueNotifier(false);
      await tester.pumpWidget(
        _host(
          reduced: reduced,
          child: ValueListenableBuilder<bool>(
            valueListenable: selected,
            builder: (context, value, child) => ShopPaymentMethodRow(
              elementId: 'shop.payment.motion',
              kind: ShopPaymentMethodKind.wallet,
              title: 'Wallet',
              selected: value,
              onSelected: () => selected.value = !value,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      double opacity() => tester
          .widget<FadeTransition>(
            find.descendant(
              of: find.byType(AnimatedOpacity),
              matching: find.byType(FadeTransition),
            ),
          )
          .opacity
          .value;
      expect(opacity(), 0);
      await tester.tap(find.text('Wallet'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(opacity(), reduced ? 1 : allOf(greaterThan(0), lessThan(1)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(opacity(), 1);
      await tester.tap(find.text('Wallet'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(opacity(), reduced ? 0 : allOf(greaterThan(0), lessThan(1)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(opacity(), 0);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      selected.dispose();
    }
  });

  testWidgets('payment row reports selection from the row', (tester) async {
    var selected = false;
    await tester.pumpWidget(
      _host(
        child: ShopPaymentMethodRow(
          elementId: 'shop.payment-method.points',
          kind: ShopPaymentMethodKind.points,
          icon: const AssetAppIcon(AppIconId.crown, decorative: true),
          title: 'My Game Points',
          selected: selected,
          onSelected: () => selected = true,
        ),
      ),
    );
    await tester.tap(find.text('My Game Points'));
    expect(selected, isTrue);
  });
}

Widget _host({
  required Widget child,
  Brightness brightness = Brightness.dark,
  bool rtl = false,
  double scale = 1,
  bool reduced = true,
}) {
  return MaterialApp(
    theme: AppThemeFactory.build(brightness: brightness, skin: productSkin),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations: reduced,
        textScaler: TextScaler.linear(scale),
      ),
      child: child!,
    ),
    home: Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: UiIdentityScope(
        routeName: 'test.shop',
        child: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
}

const _icon = AssetAppIcon(AppIconId.crown, decorative: true);

Widget _gallery() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const ShopPackCard.coin(
        elementId: 'shop.pack-card.coin',
        coinText: ShopCoinCardText(
          amount: '100',
          unit: 'Coins',
          bonus: '0',
          bonusUnit: 'bonus',
          plus: '+',
          tokenAmount: '+10',
          tokenUnit: 'T',
        ),
        valueLabel: '100 Coins',
        detailLabel: '0 bonus',
        pointsAmount: '100',
        pointsUnit: 'pts',
        cashAmount: '10,000',
        cashUnit: 'IRR',
        tokenLabel: '+10 T',
      ),
      ShopPackCard.data(
        elementId: 'shop.pack-card.data',
        icon: const AssetAppIcon(AppIconId.cloudDownload, decorative: true),
        valueLabel: '1 GB',
        detailLabel: '30 days',
        pointsAmount: '2,000',
        pointsUnit: 'pts',
        previousPoints: '6,500',
        inProgress: true,
        progress: 0.4,
      ),
      ShopPhysicalPrizeCard(
        elementId: 'shop.physical-prize.sample',
        image: MemoryImage(_png),
        title: 'Headset',
        details: 'Limited',
        pointsAmount: '8,000',
        pointsUnit: 'pts',
        cashAmount: '800,000',
        cashUnit: 'IRR',
        alternativeLabel: 'or',
        ctaLabel: 'Redeem',
      ),
      const ShopPaymentNote(
        elementId: 'shop.payment-note.sample',
        icon: _icon,
        title: 'Pay with points or cash',
        body: 'Both stay on the pack',
      ),
      const ShopCategoryCard(
        elementId: 'shop.category-card.sample',
        icon: _icon,
        title: 'Internet',
        badgeLabel: '1',
      ),
      const ShopPointsInventory(
        elementId: 'shop.points-inventory.sample',
        icon: _icon,
        label: 'Points',
        amount: '5,325',
        actionLabel: 'Earn more',
      ),
      ShopPaymentMethodRow(
        elementId: 'shop.payment-method.wallet',
        kind: ShopPaymentMethodKind.wallet,
        icon: _icon,
        title: 'Wallet',
        subtitle: '12,000 IRR',
        selected: true,
        onSelected: () {},
      ),
      ShopPaymentMethodRow(
        elementId: 'shop.payment-method.card',
        kind: ShopPaymentMethodKind.bankCard,
        icon: _icon,
        title: 'Bank card',
        badgeLabel: 'Popular',
        badgeTone: ShopMethodBadgeTone.popular,
        selected: false,
        onSelected: () {},
      ),
      ShopPaymentMethodRow(
        elementId: 'shop.payment-method.bill',
        kind: ShopPaymentMethodKind.mobileBill,
        icon: _icon,
        title: 'Mobile bill',
        badgeLabel: 'MCI',
        badgeTone: ShopMethodBadgeTone.mci,
        limitLabel: 'Left this month',
        limitAmount: '550,000 / 1,000,000 IRR',
        limitValue: 0.55,
        selected: false,
        onSelected: () {},
      ),
      const ShopReceipt(
        elementId: 'shop.receipt.sample',
        icon: _icon,
        title: 'Coin pack',
        lines: [ShopReceiptLine(label: 'Bonus', value: '+10')],
        totalLabel: 'Total',
        pointsAmount: '100',
        pointsUnit: 'pts',
        cashAmount: '10,000',
        cashUnit: 'IRR',
        alternativeLabel: 'or',
      ),
      const ShopDiscountField(
        elementId: 'shop.discount-field.sample',
        label: 'Discount',
        applyLabel: 'Apply',
        hint: 'Code',
      ),
      const ShopTransactionCard(
        elementId: 'shop.transaction-card.sample',
        icon: _icon,
        title: 'Bought coins',
        subtitle: 'Today',
        amount: '100 pts',
        status: ShopTransactionStatus.success,
        statusLabel: 'Success',
      ),
      const ShopFilterChip(
        elementId: 'shop.filter-chip.sample',
        label: 'All transactions',
        icon: _icon,
      ),
      const ShopRewardsPassCard(
        elementId: 'shop.rewards-pass.sample',
        title: 'Rewards',
        body: 'Points are never spent.',
        seasonLabel: 'Season 1',
        daysLeft: '12 days',
        pointsLabel: '40 pts',
        nextRewardLabel: 'Next',
        nextRewardAmount: '80 pts',
        completedSteps: 3,
        ctaLabel: 'Open pass',
      ),
      const ShopPlusHero(
        elementId: 'shop.plus-hero.sample',
        kicker: 'Plus',
        title: 'My Game Plus',
        body: 'More rewards',
      ),
      const ShopPlusBenefit(
        elementId: 'shop.plus-benefit.sample',
        icon: _icon,
        title: 'No ads',
        body: 'Play without breaks',
      ),
      const ShopPlusPlan(
        elementId: 'shop.plus-plan.sample',
        title: 'Monthly',
        price: '10,000 IRR',
        selected: true,
      ),
    ],
  );
}

Widget _rtlGallery() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const ShopPackCard.coin(
        elementId: 'shop.pack-card.rtl-coin',
        coinText: ShopCoinCardText(
          amount: '۱۰۰',
          unit: 'سکه',
          bonus: '۰',
          bonusUnit: 'پاداش',
          plus: '+',
        ),
        valueLabel: '۱۰۰ سکه',
        detailLabel: 'بدون پاداش',
        pointsAmount: '۱۰۰',
        pointsUnit: 'امتیاز',
        cashAmount: '۱۰٬۰۰۰',
        cashUnit: 'ریال',
      ),
      const ShopPackCard.data(
        elementId: 'shop.pack-card.rtl-data',
        icon: _icon,
        valueLabel: 'یک گیگ',
        detailLabel: '۳۰ روز',
        pointsAmount: '۲٬۰۰۰',
        pointsUnit: 'امتیاز',
        previousPoints: '۶٬۵۰۰',
      ),
      ShopPhysicalPrizeCard(
        elementId: 'shop.physical-prize.rtl',
        image: MemoryImage(_png),
        title: 'هدست',
        details: 'محدود',
        pointsAmount: '۸٬۰۰۰',
        pointsUnit: 'امتیاز',
        cashAmount: '۸۰۰٬۰۰۰',
        cashUnit: 'ریال',
        alternativeLabel: 'یا',
      ),
      const ShopPaymentNote(
        elementId: 'shop.payment-note.rtl',
        icon: _icon,
        title: 'پرداخت با امتیاز',
        body: 'هر دو روی بسته می‌مانند',
      ),
      const ShopCategoryCard(
        elementId: 'shop.category-card.rtl',
        icon: _icon,
        title: 'اینترنت',
      ),
      const ShopPointsInventory(
        elementId: 'shop.points-inventory.rtl',
        icon: _icon,
        label: 'امتیاز',
        amount: '۵٬۳۲۵',
        actionLabel: 'کسب امتیاز',
      ),
      ShopPaymentMethodRow(
        elementId: 'shop.payment-method.rtl',
        kind: ShopPaymentMethodKind.points,
        icon: _icon,
        title: 'کیف پول',
        selected: false,
        onSelected: () {},
      ),
      const ShopReceipt(
        elementId: 'shop.receipt.rtl',
        icon: _icon,
        title: 'بسته سکه',
        lines: [ShopReceiptLine(label: 'پاداش', value: '+۱۰')],
        totalLabel: 'جمع',
        pointsAmount: '۱۰۰',
        pointsUnit: 'امتیاز',
        cashAmount: '۱۰٬۰۰۰',
        cashUnit: 'ریال',
        alternativeLabel: 'یا',
      ),
      const ShopDiscountField(
        elementId: 'shop.discount-field.rtl',
        label: 'تخفیف',
        applyLabel: 'اعمال',
      ),
      const ShopTransactionCard(
        elementId: 'shop.transaction-card.rtl',
        icon: _icon,
        title: 'خرید سکه',
        subtitle: 'امروز',
        amount: '۱۰۰ امتیاز',
        status: ShopTransactionStatus.failed,
        statusLabel: 'ناموفق',
      ),
      const ShopFilterChip(
        elementId: 'shop.filter-chip.rtl',
        label: 'همه تراکنش‌ها',
        icon: _icon,
      ),
      const ShopRewardsPassCard(
        elementId: 'shop.rewards-pass.rtl',
        title: 'پاداش‌ها',
        body: 'امتیاز خرج نمی‌شود.',
        seasonLabel: 'فصل اول',
        daysLeft: '۱۲ روز',
        pointsLabel: '۴۰ امتیاز',
        nextRewardLabel: 'بعدی',
        nextRewardAmount: '۸۰ امتیاز',
        completedSteps: 2,
        ctaLabel: 'باز کردن',
      ),
      const ShopPlusHero(
        elementId: 'shop.plus-hero.rtl',
        kicker: 'پلاس',
        title: 'مای‌گیم پلاس',
        body: 'پاداش بیشتر',
      ),
      const ShopPlusBenefit(
        elementId: 'shop.plus-benefit.rtl',
        icon: _icon,
        title: 'بدون تبلیغ',
        body: 'بازی بدون وقفه',
      ),
      const ShopPlusPlan(
        elementId: 'shop.plus-plan.rtl',
        title: 'ماهانه',
        price: '۱۰٬۰۰۰ ریال',
        selected: false,
      ),
    ],
  );
}

final Uint8List _png = Uint8List.fromList(const [
  137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 1, //
  0, 0, 0, 1, 8, 6, 0, 0, 0, 31, 21, 196, 137, 0, 0, 0, 13, 73, 68, 65, 84, //
  120, 156, 99, 248, 207, 192, 240, 31, 0, 5, 0, 1, 255, 137, 234, 126, 126, //
  0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130,
]);
