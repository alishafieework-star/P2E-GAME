import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

// P4/FAM-14: Master App Bar Container 18422:12447 identity and Persian text.
HomeAppBar _home() => HomeAppBar(
  avatar: const AppBarAvatar(text: 'A'),
  profile: AppBarAction(label: 'Profile', onPressed: () {}),
  help: AppBarAction(label: 'Help', onPressed: () {}),
  addCoins: AppBarAction(label: 'Add coins', onPressed: () {}),
  wallet: const AppBarWallet(
    points: '12,450',
    unit: 'pts',
    coins: '1,450',
    pointsSemanticLabel: '12,450 points',
    coinsSemanticLabel: '1,450 coins',
  ),
);

void main() {
  for (final fa in [false, true]) {
    testWidgets('Home identity and height ${fa ? "FA" : "EN"}', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemeFactory.build(brightness: Brightness.dark),
          home: Localizations(
            locale: Locale(fa ? 'fa' : 'en'),
            delegates: const [DefaultWidgetsLocalizations.delegate],
            child: Directionality(
              textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
              child: Scaffold(
                body: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: SizedBox(
                    width: 402,
                    child: AppBarContent(
                      elementId: 'test.bar',
                      runtimeLocator: const UiRuntimeLocator(
                        routeName: 'test',
                        routeInstanceId: 'app-bar',
                      ),
                      configuration: _home(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(AppBarContent)).height, 64);
      final id = tester.widget<ElementIdentity>(
        find.byType(ElementIdentity).first,
      );
      expect(id.fileKey, DesignSource.masterFileKey);
      expect(id.componentSetId, '18422:12447');
      expect(id.variantId, fa ? '21035:44' : '18422:12446');
      expect(id.rawVariantName, 'Page=Home, Language=${fa ? 'FA' : 'EN'}');
      // Persian wallet amounts are Number-Large 18, no tracking.
      final pts = tester.widget<Text>(find.text('12,450'));
      expect(pts.style!.fontSize, fa ? 18 : 16);
      if (fa) expect(pts.style!.letterSpacing, 0);
    });
  }
}
