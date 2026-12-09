import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/receipt_feed.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

void main() {
  test('retains HTML hold fraction and perspective precision', () {
    expect(ShopMetrics.receiptHoldFraction, .65);
    expect(ShopMetrics.missionPerspective, closeTo(1 / 140, 1e-12));
  });
  test('each of ten feed cycles holds 65 percent then moves linearly', () {
    for (var cycle = 0; cycle < 10; cycle++) {
      final start = cycle / 10;
      expect(ReceiptFeed.progress(start + .064), closeTo(cycle / 10, 1e-10));
      expect(
        ReceiptFeed.progress(start + .0825),
        closeTo((cycle + .5) / 10, 1e-10),
      );
    }
    expect(ReceiptFeed.offset(0, 405), -405);
    expect(ReceiptFeed.offset(.1, 405), -364); // JS Math.round(-364.5).
    expect(ReceiptFeed.offset(1, 405), 0);
    expect(ReceiptFeed.offset(0, 405.5), -406); // DOM offsetHeight rounding.
  });
}
