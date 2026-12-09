import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';

/// HTML `.stk-arrow`: a downward triangle, not the diamond artwork.
/// It bobs while motion is allowed.
class HtmlDownArrow extends StatefulWidget {
  const HtmlDownArrow({super.key});

  @override
  State<HtmlDownArrow> createState() => _HtmlDownArrowState();
}

class _HtmlDownArrowState extends State<HtmlDownArrow>
    with SingleTickerProviderStateMixin {
  late final AnimationController clock;

  @override
  void initState() {
    super.initState();
    clock = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: HomeTokens.streakBobMs.round()),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      clock.stop();
      clock.value = 0;
    } else if (!clock.isAnimating) {
      clock.repeat();
    }
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness)
        .color('Action/Accent');
    return AnimatedBuilder(
      animation: clock,
      builder: (context, child) {
        final dip = math.sin(clock.value * math.pi) * HomeTokens.streakBobDip;
        return Transform.translate(offset: Offset(0, dip), child: child);
      },
      child: CustomPaint(
        size: const Size(
          HomeTokens.streakArrowWidth,
          HomeTokens.streakArrowHeight,
        ),
        painter: _DownTriangle(color),
      ),
    );
  }
}

class _DownTriangle extends CustomPainter {
  const _DownTriangle(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_DownTriangle oldDelegate) => oldDelegate.color != color;
}
