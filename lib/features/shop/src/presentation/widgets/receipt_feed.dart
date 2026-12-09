import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/animation.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// HTML WAAPI keyframes: hold 65% of each cycle, feed over the remaining 35%.
/// Geometry is based on the measured, laid-out paper, including its cut edge.
abstract final class ReceiptFeed {
  static double progress(double t) {
    if (t <= 0) return 0;
    if (t >= 1) return 1;
    final cycles = ShopMetrics.receiptSteps;
    final cycle = t * cycles;
    final index = cycle.floor();
    final moving =
        ((cycle - index - ShopMetrics.receiptHoldFraction) /
                (1 - ShopMetrics.receiptHoldFraction))
            .clamp(0.0, 1.0);
    return (index + moving) / cycles;
  }

  static double offset(double t, double height) {
    if (t >= 1) return 0;
    // The HTML reads integer offsetHeight before constructing its keyframes.
    final sourceHeight = (height + .5).floorToDouble();
    final cycle = (t.clamp(0.0, 1.0) * ShopMetrics.receiptSteps);
    final index = cycle.floor();
    // JavaScript Math.round resolves negative .5 toward +infinity; Dart's
    // round resolves it away from zero. Keep the HTML paper positions exactly.
    final a =
        (-sourceHeight + sourceHeight * index / ShopMetrics.receiptSteps + .5)
            .floor();
    final b =
        (-sourceHeight +
                sourceHeight * (index + 1) / ShopMetrics.receiptSteps +
                .5)
            .floor();
    final f =
        ((cycle - index - ShopMetrics.receiptHoldFraction) /
                (1 - ShopMetrics.receiptHoldFraction))
            .clamp(0.0, 1.0);
    return a + (b - a) * f;
  }
}

/// Paint-time translation. Paper layout/recording is retained across feed ticks.
class ReceiptFeedDelegate extends FlowDelegate {
  ReceiptFeedDelegate(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      BoxConstraints.tightFor(
        width: math.min(ShopMetrics.receiptPaper, constraints.maxWidth),
      );

  @override
  void paintChildren(FlowPaintingContext context) {
    final paper = context.getChildSize(0)!;
    context.paintChild(
      0,
      transform: Matrix4.translationValues(
        (context.size.width - paper.width) / 2,
        ReceiptFeed.offset(animation.value, paper.height),
        0,
      ),
    );
  }

  @override
  bool shouldRepaint(ReceiptFeedDelegate oldDelegate) =>
      oldDelegate.animation != animation;
}
