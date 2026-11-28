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
  final screens = <String, Widget>{
    'shop': const ShopScreen(),
    'coins': const ShopCoinPacksScreen(),
    'mci': const ShopMciPackagesScreen(),
    'internet': const ShopInternetPackagesScreen(),
    'prizes': const ShopPrizesScreen(),
    'prize-detail': const ShopPrizeDetailsScreen(id: 'iphone-18-pro'),
  };
  for (final language in ['en', 'fa']) {
    for (final scale in [1.0, 2.0]) {
      for (final entry in screens.entries) {
        for (final brightness
            in entry.key.startsWith('prize')
                ? Brightness.values
                : [Brightness.dark]) {
          testWidgets(
            '${entry.key} $language $scale ${brightness.name} catalog remains scrollable',
            (tester) async {
              tester.view.physicalSize = Size(scale == 2 ? 320 : 402, 874);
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
                      routeName: 'shop.catalog.matrix',
                      child: entry.value,
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
              for (var step = 0; step < 9; step++) {
                final scroll = find.byType(ListView).first;
                await tester.drag(scroll, const Offset(0, -300));
                await tester.pumpAndSettle();
                expect(tester.takeException(), isNull);
              }
              await tester.pumpWidget(const SizedBox.shrink());
            },
          );
        }
      }
    }
  }
}
