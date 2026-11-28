import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_inventory_tabs.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_owned_code.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  testWidgets(
    'owned tab and copy feedback transition, with immediate reduced motion',
    (tester) async {
      for (final reduced in [false, true]) {
        Widget host(bool changed) => MaterialApp(
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: Material(
              child: Column(
                children: [
                  ShopInventoryItems(
                    used: changed,
                    children: [Text(changed ? 'Used item' : 'Active item')],
                  ),
                  ShopOwnedCode(
                    code: 'PRTN-7K2M-99XA',
                    copyLabel: changed ? 'Copied' : 'Copy',
                    onCopy: () {},
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpWidget(host(false));
        await tester.pumpAndSettle();
        await tester.pumpWidget(host(true));
        await tester.pump(const Duration(milliseconds: 125));
        expect(find.text('Used item'), findsOneWidget);
        expect(find.text('Copied'), findsOneWidget);
        expect(
          find.text('Active item'),
          reduced ? findsNothing : findsOneWidget,
        );
        expect(find.text('Copy'), reduced ? findsNothing : findsOneWidget);
        await tester.pumpAndSettle();
        expect(find.text('Active item'), findsNothing);
        expect(find.text('Copy'), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );
}
