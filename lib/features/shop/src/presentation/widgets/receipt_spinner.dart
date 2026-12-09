import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// A rigid CSS border-top spinner, not Material's changing sweep animation.
class ReceiptSpinner extends StatefulWidget {
  const ReceiptSpinner({super.key});
  @override
  State<ReceiptSpinner> createState() => _ReceiptSpinnerState();
}

class _ReceiptSpinnerState extends State<ReceiptSpinner>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: ShopMetrics.receiptSpinMs.toInt()),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.stop();
    } else {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _clock,
    child: SizedBox.square(
      dimension: ShopMetrics.notch,
      child: CustomPaint(
        painter: _SpinnerPainter(ShopRoles.emphasis.resolve(context)),
      ),
    ),
  );
}

class _SpinnerPainter extends CustomPainter {
  const _SpinnerPainter(this.ink);
  final Color ink;
  @override
  void paint(Canvas canvas, Size size) {
    final r = (size.width - ShopMetrics.chipBorder) / 2;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: r);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ShopMetrics.chipBorder
      ..color = ink.withValues(alpha: ShopMetrics.receiptSpinnerAlpha);
    canvas.drawOval(rect, paint);
    canvas.drawArc(rect, -math.pi / 2, math.pi / 2, false, paint..color = ink);
  }

  @override
  bool shouldRepaint(_SpinnerPainter oldDelegate) => oldDelegate.ink != ink;
}
