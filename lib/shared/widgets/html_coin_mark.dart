import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

/// HTML `.ci.emerald` coin: mint plate, dark emerald strokes.
class HtmlCoinMark extends StatelessWidget {
  const HtmlCoinMark({super.key});

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: roles.color('Countainer/Emerald'),
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: HomeTokens.v2StreakCoin,
        child: Center(
          child: CustomPaint(
            size: const Size.square(HomeTokens.streakCoinGlyph),
            painter: _HtmlCoinPainter(roles.color('Primary/Emerald')),
          ),
        ),
      ),
    );
  }
}

/// The HTML coin drawing, scaled from its 24px view box.
class _HtmlCoinPainter extends CustomPainter {
  const _HtmlCoinPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    canvas.drawCircle(const Offset(12, 12), 9, ring);
    final inner = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(const Offset(12, 12), 4.2, inner);
    const rays = <(Offset, Offset)>[
      (Offset(12, 3), Offset(12, 6.2)),
      (Offset(12, 17.8), Offset(12, 21)),
      (Offset(3, 12), Offset(6.2, 12)),
      (Offset(17.8, 12), Offset(21, 12)),
      (Offset(5.6, 5.6), Offset(7.9, 7.9)),
      (Offset(16.1, 16.1), Offset(18.4, 18.4)),
      (Offset(18.4, 5.6), Offset(16.1, 7.9)),
      (Offset(7.9, 16.1), Offset(5.6, 18.4)),
    ];
    for (final ray in rays) {
      canvas.drawLine(ray.$1, ray.$2, inner);
    }
  }

  @override
  bool shouldRepaint(_HtmlCoinPainter oldDelegate) =>
      oldDelegate.color != color;
}
