import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/receipt_confetti.dart';

void main() {
  test(
    'matches original HTML particles with the same random input and RAF times',
    () {
      final oracle = jsonDecode(
        File('test/features/shop/fixtures/confetti_html_oracle.json')
            .readAsStringSync(),
      ) as Map<String, dynamic>;
      expect(
        sha256
            .convert(File(oracle['source'] as String).readAsBytesSync())
            .toString(),
        oracle['sourceSha256'],
        reason: 'Regenerate the oracle when the owner HTML changes.',
      );
      final size = Size(
        (oracle['bounds']['width'] as num).toDouble(),
        (oracle['bounds']['height'] as num).toDouble(),
      );
      final samples = oracle['samples'] as List;
      final initial = samples.first['particles'] as List;
      final random = math.Random(oracle['seed'] as int);
      final particles = [
        for (var i = 0; i < initial.length; i++)
          ReceiptConfettiParticle.spawn(
            i,
            size,
            random,
            Color(
              0xFF000000 |
                  int.parse((initial[i][7] as String).substring(1), radix: 16),
            ),
          ),
      ];
      var frame = 0;
      var previousMs = 0.0;
      for (final sample in samples) {
        final target = sample['frame'] as int;
        while (frame < target) {
          frame++;
          final now = frame * (oracle['frameMs'] as num);
          final dt = math.min(
            2.0,
            (now - previousMs) / (oracle['frameMs'] as num),
          );
          previousMs = now.toDouble();
          for (final p in particles) {
            p.advance(dt, size.height);
          }
        }
        for (var i = 0; i < particles.length; i++) {
          final p = particles[i];
          final expected = sample['particles'][i] as List;
          final reason = 'Source HTML frame $frame, particle $i';
          expect(p.width, closeTo(expected[0] as num, 1e-9), reason: reason);
          expect(p.height, closeTo(expected[1] as num, 1e-9), reason: reason);
          expect(p.round, expected[2], reason: reason);
          expect(p.x, closeTo(expected[3] as num, 1e-7), reason: reason);
          expect(p.y, closeTo(expected[4] as num, 1e-7), reason: reason);
          expect(
            p.rotation * 180 / math.pi,
            closeTo(expected[5] as num, 1e-7),
            reason: reason,
          );
          expect(
            p.sway * 60,
            closeTo(expected[6] as num, 1e-7),
            reason: reason,
          );
          expect(
            p.alive,
            (expected[4] as num) <= size.height + 20,
            reason: reason,
          );
        }
      }
      expect(particles.every((p) => !p.alive), isTrue);
    },
  );
}
