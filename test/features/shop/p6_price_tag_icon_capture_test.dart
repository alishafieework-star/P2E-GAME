import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/price_tag.dart';
import 'package:mygame_p2e/shared/widgets/price_tag_icon.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

// P6 W2 row 19 capture (D-407): Shop currency icons and Price Tag icons,
// at 1× and magnified 4× (vector repaint, DPR 1).
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state-$locale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 520);
      addTearDown(tester.view.reset);
      final fa = locale == 'fa';
      // The Shop call sites, in the Before order: points, cash (Rial),
      // coins, token, and the token reward (also Small).
      final icons = <Widget>[
        for (final t in [
          PriceTagIconType.points,
          PriceTagIconType.rial,
          PriceTagIconType.coins,
          PriceTagIconType.token,
          PriceTagIconType.token,
        ])
          PriceTagIcon(t),
      ];
      Widget strip(double scale) => Padding(
        padding: const EdgeInsetsDirectional.only(bottom: 16),
        child: Wrap(
          spacing: 8 * scale,
          children: [
            for (final icon in icons)
              SizedBox.square(
                dimension: 16 * scale,
                child: FittedBox(
                  child: SizedBox.square(dimension: 16, child: icon),
                ),
              ),
          ],
        ),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        strip(1),
                        strip(4),
                        for (final size in PriceTagSize.values)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              bottom: 12,
                            ),
                            child: Wrap(
                              spacing: 8,
                              children: [
                                for (final type in PriceTagType.values)
                                  PriceTag(
                                    elementId:
                                        'capture.${type.name}.${size.name}',
                                    amount: fa ? '۱٬۲۵۰' : '1,250',
                                    unit: switch (type) {
                                      PriceTagType.rial => fa ? 'ریال' : 'Rial',
                                      PriceTagType.token =>
                                        fa ? 'توکن' : 'Token',
                                      PriceTagType.coins =>
                                        fa ? 'سکه' : 'Coins',
                                      PriceTagType.points =>
                                        fa ? 'امتیاز' : 'Pts',
                                    },
                                    type: type,
                                    size: size,
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await captureProductEvidence(
        tester,
        find.byKey(const ValueKey('capture')),
        'p6-price-tag-icon-$_state-$locale',
        configuration: {'locale': locale, 'theme': 'dark', 'state': _state},
      );
    });
  }
}
