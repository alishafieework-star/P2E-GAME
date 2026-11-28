import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_redeem_sheet.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  testWidgets(
    'redeem locks duplicate requests and keeps transport failure retryable',
    (tester) async {
      var calls = 0;
      var pending = Completer<bool>();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: UiIdentityScope(
            routeName: 'redeem.test',
            child: Scaffold(
              body: ShopRedeemSheet(
                copy: const ShopRedeemCopy(
                  title: '1 GB Internet',
                  packValueLabel: 'Pack Value',
                  packValue: '1 GB',
                  durationLabel: 'Duration',
                  duration: '7 days',
                  totalLabel: 'Total',
                  total: '2,000 pts',
                  cancel: 'Cancel',
                  redeem: 'Redeem',
                ),
                requestError: 'Request unavailable',
                onRedeem: () {
                  calls++;
                  return pending.future;
                },
              ),
            ),
          ),
        ),
      );
      final confirm = find.byKey(const ValueKey('shop.redeem.confirm'));
      await tester.tap(confirm);
      await tester.pump();
      await tester.tap(confirm);
      expect(calls, 1);
      pending.complete(false);
      await tester.pump();
      expect(find.text('Request unavailable'), findsOneWidget);
      expect(find.text('1 GB Internet'), findsOneWidget);
      pending = Completer<bool>();
      await tester.tap(confirm);
      await tester.pump();
      expect(calls, 2);
      expect(find.text('Request unavailable'), findsNothing);
      pending.complete(false);
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
