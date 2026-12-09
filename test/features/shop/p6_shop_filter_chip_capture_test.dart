import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_history_filter.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_history_filters.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W2 row 20: Shop filter chip against Master Chip 19862:42707. The History
// applied-filter row (dismissible) and the filter sheet with Coin Packs and
// Cash selected.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 900);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: Scaffold(
            body: UiIdentityScope(
              routeName: 'capture',
              child: Builder(
                builder: (context) {
                  final s = AppLocalizations.of(context);
                  final labels = ShopFilterLabels(
                    title: s.shopFilterTitle,
                    categories: s.shopFilterCategories,
                    categoryLabels: [
                      s.shopAllTransactions,
                      s.shopCoinPacks,
                      s.shopMciPackages,
                      s.shopFilterPrizes,
                    ],
                    packages: s.shopMciPackages,
                    packageLabels: [
                      s.shopFilterAllPackages,
                      s.shopFilterInternet,
                      s.shopFilterMessages,
                      s.shopFilterCalls,
                      s.shopFilterCombo,
                    ],
                    paymentWith: s.shopFilterPaymentWith,
                    tenderLabels: [
                      s.shopFilterAll,
                      s.shopFilterCash,
                      s.shopFilterCoins,
                      s.shopFilterPoints,
                    ],
                    cashDetail: s.shopFilterIrr,
                    paymentMethod: s.shopPaymentMethod,
                    methodLabels: [
                      s.shopFilterAllMethods,
                      s.shopPayWallet,
                      s.shopPayBank,
                      s.shopPayBill,
                    ],
                    dateTitle: s.shopFilterDate,
                    dateLabels: [
                      s.shopAllTime,
                      s.shopFilterToday,
                      s.shopFilterYesterday,
                      s.shopFilterLastWeek,
                      s.shopFilterLastMonth,
                      s.shopFilterLastYear,
                    ],
                    clear: s.shopFilterClear,
                    apply: s.shopFilter,
                  );
                  return RepaintBoundary(
                    key: const ValueKey('capture'),
                    child: ColoredBox(
                      color: productSkin
                          .valuesFor(Brightness.dark)
                          .color('Surface/Base'),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 16,
                          children: [
                            ShopHistoryFilters(
                              title: s.shopHistory,
                              filterLabel: s.shopFilter,
                              kindLabel: s.shopCoinPacks,
                              timeLabel: s.shopFilterLastWeek,
                              showKind: true,
                              showTime: true,
                              dismissLabel: s.shopDismiss,
                              onDismissKind: () {},
                              onDismissTime: () {},
                              onFilter: () {},
                            ),
                            ShopHistoryFilterSheet(
                              initial: const ShopHistoryQuery(
                                category: ShopFilterCategory.coins,
                                tender: ShopFilterTender.cash,
                              ),
                              labels: labels,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      for (final e in find.byType(Image).evaluate().toList()) {
        await tester.runAsync(
          () => precacheImage((e.widget as Image).image, e),
        );
      }
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-shop-filter-chip-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
