import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_motion.g.dart';
import 'package:mygame_p2e/shared/widgets/mission_confetti.dart';

void main() {
  test('the mission burst is 200 particles from three zones', () {
    final field = MissionConfettiField.spawn(
      width: 402,
      height: 874,
      random: math.Random(7),
    );
    expect(field.particles, hasLength(MissionMotion.confettiParticleCount));
    expect(MissionMotion.confettiParticleCount, 200);
    expect(
      field.particles.where((p) => p.zone == MissionConfettiZone.startSide),
      hasLength(70),
    );
    expect(
      field.particles.where((p) => p.zone == MissionConfettiZone.endSide),
      hasLength(70),
    );
    expect(
      field.particles.where((p) => p.zone == MissionConfettiZone.top),
      hasLength(60),
    );
    expect(field.particles.first.x, 0);
    expect(field.particles[70].x, 402);
    expect(field.particles.last.x, 201);
    expect(field.particles.first.y, 874 * MissionMotion.confettiSideOriginY);
    expect(field.particles.last.y, 874 * MissionMotion.confettiTopOriginY);
    expect(MissionMotion.confettiColors, hasLength(7));
    expect(MissionMotion.confettiDuration, const Duration(milliseconds: 4600));
    expect(MissionMotion.confettiFade, const Duration(milliseconds: 900));
  });

  test('gravity, drag and the final fade follow the HTML step', () {
    final particle = MissionParticle(
      zone: MissionConfettiZone.top,
      x: 10,
      y: 20,
      vx: 10,
      vy: 1,
      width: 8,
      height: 4,
      colorIndex: 0,
      angle: 0,
      spin: 0.1,
      flip: 0,
      flipSpeed: 0.1,
      round: false,
    );
    particle.step();
    expect(particle.vy, closeTo(1.28, 0.0001));
    expect(particle.vx, closeTo(9.65, 0.0001));
    expect(particle.flip, closeTo(0.1, 0.0001));
    expect(particle.y, closeTo(21.28, 0.0001));
    expect(MissionConfettiField.fade(0), 1);
    expect(MissionConfettiField.fade(3700), 1);
    expect(MissionConfettiField.fade(4150), closeTo(0.5, 0.0001));
    expect(MissionConfettiField.fade(4600), 0);
  });

  testWidgets('reduced motion does not start the burst', (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: MissionConfetti(width: 100, height: 100),
        ),
      ),
    );
    expect(find.byType(CustomPaint), findsNothing);
  });

  testWidgets(
    'the rendered field fades before removal and paints in isolation',
    (tester) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: MissionConfetti(width: 402, height: 874),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 3700));
      MissionConfettiField field() =>
          (tester.widget<CustomPaint>(find.byType(CustomPaint)).painter
                      as dynamic)
                  .field
              as MissionConfettiField;
      expect(field().opacity, 1);
      expect(
        find.ancestor(
          of: find.byType(CustomPaint),
          matching: find.byType(RepaintBoundary),
        ),
        findsWidgets,
      );
      await tester.pump(const Duration(milliseconds: 450));
      expect(field().opacity, closeTo(.5, .001));
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.byType(CustomPaint), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
