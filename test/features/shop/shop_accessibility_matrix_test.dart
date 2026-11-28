import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/shop.dart';
import 'package:mygame_p2e/features/shop/shop_data.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/balance/fake_balance.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  for (final language in ['en', 'fa']) {
    for (final scale in [1.0, 2.0]) {
      for (final brightness in Brightness.values) {
        for (final buy in [true, false]) {
          testWidgets(
            '${buy ? 'checkout' : 'history'} $language $scale $brightness scrolls without clipping',
            (tester) async {
              tester.view.physicalSize = const Size(402, 946);
              tester.view.devicePixelRatio = 1;
              addTearDown(tester.view.reset);
              await tester.pumpWidget(
                ProviderScope(
                  overrides: [
                    shopCatalogProvider.overrideWithValue(ShopCatalog.sample),
                    shopRepositoryProvider.overrideWithValue(
                      const FakeShopRepository(),
                    ),
                    balanceRepositoryProvider.overrideWithValue(
                      const FakeBalanceRepository(),
                    ),
                  ],
                  child: MaterialApp(
                    theme: AppThemeFactory.build(
                      brightness: brightness,
                      skin: productSkin,
                    ),
                    locale: Locale(language),
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    supportedLocales: AppLocalizations.supportedLocales,
                    builder: (context, child) => MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        textScaler: TextScaler.linear(scale),
                        disableAnimations: true,
                      ),
                      child: child!,
                    ),
                    home: UiIdentityScope(
                      routeName: 'shop.matrix',
                      child: buy
                          ? const ShopBuyCoinsScreen(packIndex: 1)
                          : const ShopHistoryScreen(),
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
              if (buy && language == 'en' && scale == 1.0) {
                // Source 106:27642: Summary footer uses the full card width.
                // A shrink-wrapped parent can pass overflow checks but pull
                // both totals next to the label instead of the trailing edge.
                final cash = find.text('20,000 IRR', findRichText: true);
                expect(tester.getRect(cash).right, closeTo(366, 1));
                expect(tester.getRect(find.text('Total Price')).left, 36);
              }
              for (var step = 0; step < 7; step++) {
                await tester.drag(find.byType(ListView), const Offset(0, -300));
                await tester.pumpAndSettle();
                expect(tester.takeException(), isNull);
              }
              await tester.pumpWidget(const SizedBox.shrink());
            },
            // D-175: owner deferred Checkout Light until its Back App Bar design.
            skip: buy && brightness == Brightness.light,
          );
        }
      }
    }
  }
}
