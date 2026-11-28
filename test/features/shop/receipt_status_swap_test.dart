import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/receipt_status_swap.dart';

void main() {
  testWidgets(
    'changes phase copy after 120ms and preserves updates within a phase',
    (tester) async {
      Widget host(int phase, String text) => Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: ReceiptStatusSwap(stateKey: phase, child: Text(text)),
        ),
      );
      await tester.pumpWidget(host(0, 'Processing'));
      await tester.pumpWidget(host(1, 'Printing'));
      await tester.pump(const Duration(milliseconds: 119));
      expect(find.text('Processing'), findsOneWidget);
      expect(find.text('Printing'), findsNothing);
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.text('Printing'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 180));
      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1);
      await tester.pumpWidget(host(1, 'Localized printing'));
      expect(find.text('Localized printing'), findsOneWidget);
      await tester.pumpWidget(host(2, 'Complete'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    },
  );
}
