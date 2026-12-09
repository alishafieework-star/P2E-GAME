import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_physical_prize_card.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W2 row 15: Shop Card Physical Prize (Master 20122:87). Prize with
// balance and View Pack, Prize in progress (36 %), and points-only. After
// (D-420): Prize label, header gaps, no "or" row, cash row without icon.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 760);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      String n(String en, String persian) => fa ? persian : en;
      Widget prize(
        String id, {
        bool progress = false,
        bool pointsOnly = false,
      }) => ShopPhysicalPrizeCard(
        elementId: 'capture.prize.$id',
        image: const AssetImage('assets/images/shop/figma/prize_iphone.png'),
        title: 'iPhone 18 Pro',
        details: n('256 GB', '۲۵۶ گیگابایت'),
        balanceAmount: pointsOnly ? null : n('5,325', '۵٬۳۲۵'),
        pointsAmount: n('40,500', '۴۰٬۵۰۰'),
        pointsUnit: n('pts', 'امتیاز'),
        cashAmount: n('230,000,000', '۲۳۰٬۰۰۰٬۰۰۰'),
        cashUnit: n('IRR', 'ریال'),
        kindLabel: n('Prize', 'جایزه'),
        priceCaption: n('Pack Price', 'قیمت بسته'),
        ctaLabel: progress ? null : n('View Pack', 'مشاهده بسته'),
        onCta: progress ? null : () {},
        pointsOnly: pointsOnly,
        showProgress: progress,
        progress: progress ? 0.36 : null,
        progressLabel: progress ? n('36 %', '٪۳۶') : null,
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          supportedLocales: const [Locale('en'), Locale('fa')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: Scaffold(
            body: UiIdentityScope(
              routeName: 'capture',
              child: RepaintBoundary(
                key: const ValueKey('capture'),
                child: ColoredBox(
                  color: productSkin
                      .valuesFor(Brightness.dark)
                      .color('Surface/Base'),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(16),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 16,
                      children: [
                        prize('cta'),
                        prize('progress', progress: true),
                        prize('points', pointsOnly: true),
                      ],
                    ),
                  ),
                ),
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
        'p6-shop-prize-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
