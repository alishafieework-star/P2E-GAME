import 'dart:math' as math;

import 'package:flutter/foundation.dart' show Listenable;
import 'package:flutter/rendering.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// One CSS particle from Payment Machine.html. Random draw order is part of
/// the contract: changing it changes every subsequent shape and trajectory.
class ReceiptConfettiParticle {
  ReceiptConfettiParticle._({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.width,
    required this.height,
    required this.rotation,
    required this.rotationVelocity,
    required this.sway,
    required this.round,
    required this.color,
  }) : localRect = Rect.fromCenter(
         center: Offset.zero,
         width: width,
         height: height,
       ),
       localRoundedRect = RRect.fromRectAndRadius(
         Rect.fromCenter(center: Offset.zero, width: width, height: height),
         const Radius.circular(ShopMetrics.receiptBurstShapeRadius),
       );

  factory ReceiptConfettiParticle.spawn(
    int index,
    Size bounds,
    math.Random random,
    Color color,
  ) {
    final width =
        ShopMetrics.receiptBurstWidthMin +
        random.nextDouble() * ShopMetrics.receiptBurstWidthRange;
    final height = random.nextDouble() < ShopMetrics.receiptBurstSquareChance
        ? width
        : width * (ShopMetrics.receiptBurstHeightMin + random.nextDouble());
    final round = random.nextDouble() < ShopMetrics.receiptBurstRoundChance;
    // PHYSICAL: the HTML canvas emits from its physical edges in either locale.
    final left = index.isEven;
    final angle = left
        ? -math.pi / ShopMetrics.receiptBurstAngleDivisor -
              random.nextDouble() * ShopMetrics.receiptBurstAngleRange
        : -math.pi +
              math.pi / ShopMetrics.receiptBurstAngleDivisor +
              random.nextDouble() * ShopMetrics.receiptBurstAngleRange;
    final speed =
        ShopMetrics.receiptBurstSpeedMin +
        random.nextDouble() * ShopMetrics.receiptBurstSpeedRange;
    return ReceiptConfettiParticle._(
      x: left
          ? ShopMetrics.receiptBurstOrigin
          : bounds.width - ShopMetrics.receiptBurstOrigin,
      y:
          bounds.height * ShopMetrics.receiptBurstOriginYRatio +
          random.nextDouble() * ShopMetrics.receiptBurstOriginY,
      vx: math.cos(angle) * speed,
      vy: math.sin(angle) * speed,
      width: width,
      height: height,
      rotation: random.nextDouble() * math.pi * 2,
      rotationVelocity:
          (random.nextDouble() - .5) *
          ShopMetrics.receiptBurstSpinRange *
          math.pi /
          180,
      round: round,
      color: color,
      sway: random.nextDouble() * ShopMetrics.receiptBurstSwayRange,
    );
  }

  double x, y, vx, vy, rotation, sway;
  final double width, height, rotationVelocity;
  final bool round;
  final Color color;
  final Rect localRect;
  final RRect localRoundedRect;
  bool alive = true;

  void advance(double dt, double boundsHeight) {
    if (!alive) return;
    vy += ShopMetrics.receiptBurstGravity * dt;
    vx *= math.pow(ShopMetrics.receiptBurstDragX, dt).toDouble();
    vy *= math.pow(ShopMetrics.receiptBurstDragY, dt).toDouble();
    sway += ShopMetrics.receiptBurstSwayStep * dt;
    x += (vx + math.sin(sway) * ShopMetrics.receiptBurstSway) * dt;
    y += vy * dt;
    rotation += rotationVelocity * dt;
    if (y > boundsHeight + ShopMetrics.receiptBurstDeathInset) alive = false;
  }
}

/// Source CSS uses top-left translation followed by center-origin rotations.
/// Local geometry is cached once per particle; frames only transform and draw.
class ReceiptConfettiPainter extends CustomPainter {
  ReceiptConfettiPainter(this.particles, Listenable clock)
    : super(repaint: clock);
  final List<ReceiptConfettiParticle> particles;
  final _paint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      if (!p.alive) continue;
      _paint.color = p.color;
      canvas
        ..save()
        ..translate(p.x + p.width / 2, p.y + p.height / 2)
        ..rotate(p.rotation)
        ..scale(1, math.cos(p.sway * math.pi / 3));
      if (p.round) {
        canvas.drawOval(p.localRect, _paint);
      } else {
        canvas.drawRRect(p.localRoundedRect, _paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ReceiptConfettiPainter oldDelegate) =>
      oldDelegate.particles != particles;
}
