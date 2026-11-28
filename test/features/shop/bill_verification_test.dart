import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_bill_verification.dart';
import 'package:p2e_design_system/design_system.dart';

const _copy = ShopBillVerifyCopy(
  title: 'Check Your Messages',
  lead: 'Sent to ',
  phone: '0912 827 9503',
  stop: '.',
  prompt: 'No message?',
  resend: 'Resend',
  cancel: 'Cancel',
  continueLabel: 'Continue',
  invalid: 'Incorrect code',
  codeLabel: 'Code',
  requestError: 'Request unavailable',
);

void main() {
  testWidgets('closing during verification ignores a late success response', (
    tester,
  ) async {
    final pending = Completer<bool>();
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        builder: (context, child) =>
            UiIdentityScope(routeName: 'bill.test.route', child: child!),
        home: Builder(
          builder: (context) => Scaffold(
            body: GestureDetector(
              onTap: () => ShopBillVerification.show(
                context,
                copy: _copy,
                clock: (n) => '$n',
                accept: (_) => pending.future,
              ),
              child: const Text('Open verification'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open verification'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('shop.bill.code.editor')),
      'P46883',
    );
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(const ValueKey('shop.bill.continue')),
    );
    await tester.tap(find.byKey(const ValueKey('shop.bill.continue')));
    await tester.pump();
    navigator.currentState!.pop();
    // Deliver the response while the sheet is still mounted during its exit.
    pending.complete(true);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Open verification'), findsOneWidget);
    expect(navigator.currentState!.canPop(), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'manual submit locks duplicates and each rejection is a new epoch',
    (tester) async {
      var calls = 0;
      var pending = Completer<bool>();
      await tester.pumpWidget(
        _host(
          ShopBillVerification(
            copy: _copy,
            clock: (n) => '$n',
            accept: (_) {
              calls++;
              return pending.future;
            },
          ),
        ),
      );
      final editor = find.byKey(const ValueKey('shop.bill.code.editor'));
      final submit = find.byKey(const ValueKey('shop.bill.continue'));
      await tester.enterText(editor, 'P00000');
      await tester.pump();
      expect(calls, 0);
      await tester.tap(submit);
      await tester.pump();
      await tester.tap(submit);
      expect(calls, 1);
      expect(
        tester.widget<AppOtpField>(find.byType(AppOtpField)).enabled,
        isFalse,
      );
      pending.complete(false);
      await tester.pump();
      expect(
        tester.widget<AppOtpField>(find.byType(AppOtpField)).rejectionEpoch,
        1,
      );
      expect(find.text('Incorrect code'), findsOneWidget);
      pending = Completer<bool>();
      await tester.tap(submit);
      await tester.pump();
      pending.complete(false);
      await tester.pump();
      expect(calls, 2);
      expect(
        tester.widget<AppOtpField>(find.byType(AppOtpField)).rejectionEpoch,
        2,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('transport failure does not shake or report invalid code', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        ShopBillVerification(
          copy: _copy,
          clock: (n) => '$n',
          accept: (_) => Future<bool>.error(StateError('offline')),
        ),
      ),
    );
    await tester.enterText(
      find.byKey(const ValueKey('shop.bill.code.editor')),
      'P46883',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('shop.bill.continue')));
    await tester.pump();
    expect(find.text('Request unavailable'), findsOneWidget);
    expect(find.text('Incorrect code'), findsNothing);
    expect(
      tester.widget<AppOtpField>(find.byType(AppOtpField)).rejectionEpoch,
      0,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

Widget _host(Widget child) => MaterialApp(
  theme: AppThemeFactory.build(brightness: Brightness.dark, skin: productSkin),
  home: UiIdentityScope(
    routeName: 'shop.bill.test',
    child: Scaffold(body: child),
  ),
);
