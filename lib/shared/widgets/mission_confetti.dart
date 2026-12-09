import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_motion.g.dart';

/// Where one particle of the line-7029 burst is launched.
enum MissionConfettiZone { startSide, endSide, top }

/// One particle. [step] follows the HTML update order.
final class MissionParticle {
  MissionParticle({
    required this.zone,
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.width,
    required this.height,
    required this.colorIndex,
    required this.angle,
    required this.spin,
    required this.flip,
    required this.flipSpeed,
    required this.round,
  });

  final MissionConfettiZone zone;
  double x;
  double y;
  double vx;
  double vy;
  final double width;
  final double height;
  final int colorIndex;
  double angle;
  final double spin;
  double flip;
  final double flipSpeed;
  final bool round;

  void step() {
    vy = math.min(
      vy + MissionMotion.confettiGravity,
      MissionMotion.confettiMaxFallBase +
          height * MissionMotion.confettiMaxFallHeightScale,
    );
    vx *= MissionMotion.confettiDrag;
    flip += flipSpeed;
    x += vx + math.sin(flip) * MissionMotion.confettiSway;
    y += vy;
    angle += spin;
  }
}

/// The 200-particle field. Auth and receipt bursts are separate widgets.
final class MissionConfettiField {
  MissionConfettiField.spawn({
    required double width,
    required double height,
    math.Random? random,
  }) : particles = _spawn(width, height, random ?? math.Random());

  final List<MissionParticle> particles;
  double opacity = 1;

  static double fade(double elapsedMilliseconds) {
    final duration = MissionMotion.confettiDuration.inMilliseconds.toDouble();
    final fade = MissionMotion.confettiFade.inMilliseconds.toDouble();
    if (elapsedMilliseconds <= duration - fade) return 1;
    return math.max(0, (duration - elapsedMilliseconds) / fade);
  }

  static List<MissionParticle> _spawn(
    double width,
    double height,
    math.Random random,
  ) {
    MissionParticle make(
      double originX,
      double originY,
      int direction,
      MissionConfettiZone zone,
    ) {
      final angle =
          (MissionMotion.confettiAngleBase +
              direction *
                  (MissionMotion.confettiAngleSpreadMin +
                      random.nextDouble() *
                          MissionMotion.confettiAngleSpreadRandom)) *
          math.pi /
          180;
      final speed =
          MissionMotion.confettiSpeedMin +
          random.nextDouble() * MissionMotion.confettiSpeedRandom;
      return MissionParticle(
        zone: zone,
        x: originX,
        y: originY,
        vx: math.cos(angle) * speed,
        vy: math.sin(angle) * speed,
        width:
            MissionMotion.confettiWidthMin +
            random.nextDouble() * MissionMotion.confettiWidthRandom,
        height:
            MissionMotion.confettiHeightMin +
            random.nextDouble() * MissionMotion.confettiHeightRandom,
        colorIndex: (random.nextDouble() * MissionMotion.confettiColors.length)
            .floor(),
        angle: random.nextDouble() * 6,
        spin: (random.nextDouble() - 0.5) * MissionMotion.confettiSpinRandom,
        flip: random.nextDouble() * 6,
        flipSpeed:
            MissionMotion.confettiFlipSpeedMin +
            random.nextDouble() * MissionMotion.confettiFlipSpeedRandom,
        round: random.nextDouble() < MissionMotion.confettiRoundChance,
      );
    }

    final particles = <MissionParticle>[];
    for (var i = 0; i < MissionMotion.confettiSideCount; i++) {
      particles.add(
        make(
          0,
          height * MissionMotion.confettiSideOriginY,
          1,
          MissionConfettiZone.startSide,
        ),
      );
    }
    for (var i = 0; i < MissionMotion.confettiSideCount; i++) {
      particles.add(
        make(
          width,
          height * MissionMotion.confettiSideOriginY,
          -1,
          MissionConfettiZone.endSide,
        ),
      );
    }
    for (var i = 0; i < MissionMotion.confettiTopCount; i++) {
      final particle = make(
        width / 2,
        height * MissionMotion.confettiTopOriginY,
        random.nextDouble() < 0.5 ? -1 : 1,
        MissionConfettiZone.top,
      );
      particle.vx *= MissionMotion.confettiTopScaleX;
      particle.vy *= MissionMotion.confettiTopScaleY;
      particles.add(particle);
    }
    return particles;
  }
}

/// Paints the Mission burst. It does not know why a reward succeeded.
class MissionConfetti extends StatefulWidget {
  const MissionConfetti({
    super.key,
    required this.width,
    required this.height,
    this.onDone,
  });

  final double width;
  final double height;
  final VoidCallback? onDone;

  @override
  State<MissionConfetti> createState() => _MissionConfettiState();
}

class _MissionConfettiState extends State<MissionConfetti>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late final MissionConfettiField _field;
  final _repaint = ValueNotifier<int>(0);
  var _done = false;

  @override
  void initState() {
    super.initState();
    _field = MissionConfettiField.spawn(
      width: widget.width,
      height: widget.height,
    );
    _ticker = createTicker(_tick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _done = true;
      _ticker.stop();
    } else if (!_ticker.isActive && !_done) {
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    if (elapsed >= MissionMotion.confettiDuration) {
      _ticker.stop();
      if (mounted) setState(() => _done = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onDone?.call();
      });
      return;
    }
    for (final particle in _field.particles) {
      particle.step();
    }
    _field.opacity = MissionConfettiField.fade(elapsed.inMicroseconds / 1000);
    _repaint.value++;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _repaint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _MissionConfettiPainter(field: _field, repaint: _repaint),
          child: SizedBox(width: widget.width, height: widget.height),
        ),
      ),
    );
  }
}

class _MissionConfettiPainter extends CustomPainter {
  _MissionConfettiPainter({required this.field, required this.repaint})
    : super(repaint: repaint);

  final MissionConfettiField field;
  final Listenable repaint;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final colors = [
      for (final color in MissionMotion.confettiColors)
        color.withValues(alpha: field.opacity),
    ];
    for (final particle in field.particles) {
      if (particle.y > size.height + MissionMotion.confettiCullMargin) continue;
      canvas.save();
      canvas.translate(particle.x, particle.y);
      canvas.rotate(particle.angle);
      final flip =
          math.cos(particle.flip).abs() * MissionMotion.confettiFlipScale +
          MissionMotion.confettiFlipScaleFloor;
      canvas.scale(1, flip);
      paint.color = colors[particle.colorIndex];
      if (particle.round) {
        canvas.drawCircle(
          Offset.zero,
          particle.height * MissionMotion.confettiRoundRadiusScale,
          paint,
        );
      } else {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: particle.width,
            height: particle.height,
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _MissionConfettiPainter oldDelegate) => false;
}
