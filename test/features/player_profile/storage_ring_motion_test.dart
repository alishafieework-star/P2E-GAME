import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/storage_ring_motion.dart';
import 'package:mygame_p2e/shared/platform/managed_cache.dart';

const _bytes = {
  ManagedCacheCategory.gamesData: 50,
  ManagedCacheCategory.reelsAndVideos: 20,
  ManagedCacheCategory.images: 15,
  ManagedCacheCategory.cache: 10,
  ManagedCacheCategory.other: 5,
};

void main() {
  test(
    'first blue grows alone, then green, red, yellow and gray in sequence',
    () {
      final reveal = StorageRingReveal(_bytes);
      final expected = [
        [0, 0, 0, 0, 0],
        [.25, 0, 0, 0, 0],
        [.5, .1, 0, 0, 0],
        [.5, .2, .1, 0, 0],
        [.5, .2, .15, .05, 0],
        [.5, .2, .15, .1, .025],
        [.5, .2, .15, .1, .05],
      ];
      final progress = [0.0, .25, .6, .8, .9, .975, 1.0];
      for (var i = 0; i < progress.length; i++) {
        final actual = reveal.fractions(progress[i]);
        for (var j = 0; j < storageRingRevealOrder.length; j++) {
          expect(
            actual[storageRingRevealOrder[j]],
            closeTo(expected[i][j], 1e-10),
          );
        }
      }
    },
  );
  test(
    'real zero-byte slices are skipped without a stall or fabricated fill',
    () {
      final reveal = StorageRingReveal({
        ..._bytes,
        ManagedCacheCategory.gamesData: 0,
        ManagedCacheCategory.images: 0,
      });
      final halfway = reveal.fractions(.5);
      expect(halfway[ManagedCacheCategory.gamesData], 0);
      expect(halfway[ManagedCacheCategory.reelsAndVideos], .5);
      expect(halfway[ManagedCacheCategory.images], 0);
      expect(halfway[ManagedCacheCategory.cache], 0);
    },
  );
  test(
    'Reduced Motion final progress and bounds show exact data proportions',
    () {
      final reveal = StorageRingReveal(_bytes);
      expect(reveal.fractions(2), reveal.fractions(1));
      expect(reveal.fractions(-1).values.every((value) => value == 0), isTrue);
      expect(
        reveal.fractions(1).values.fold(0.0, (sum, value) => sum + value),
        closeTo(1, 1e-10),
      );
    },
  );
  test('absent measurements, negatives and invalid progress are rejected', () {
    expect(() => StorageRingReveal({}), throwsFormatException);
    expect(
      () => StorageRingReveal({..._bytes, ManagedCacheCategory.images: -1}),
      throwsFormatException,
    );
    expect(
      () => StorageRingReveal(_bytes).fractions(double.nan),
      throwsFormatException,
    );
  });
  test(
    'partial inventory reveals only measured subtotal shares in color order',
    () {
      final reveal = StorageRingReveal({
        ManagedCacheCategory.images: 30,
        ManagedCacheCategory.cache: 10,
      });
      expect(reveal.totalBytes, 40);
      expect(reveal.bytes.containsKey(ManagedCacheCategory.other), isFalse);
      expect(reveal.fractions(.5), {
        ManagedCacheCategory.gamesData: 0,
        ManagedCacheCategory.reelsAndVideos: 0,
        ManagedCacheCategory.images: .5,
        ManagedCacheCategory.cache: 0,
        ManagedCacheCategory.other: 0,
      });
      expect(reveal.fractions(1)[ManagedCacheCategory.images], .75);
      expect(reveal.fractions(1)[ManagedCacheCategory.cache], .25);
    },
  );
  test(
    'an entirely measured empty cache remains empty throughout entrance',
    () {
      final reveal = StorageRingReveal({
        for (final category in storageRingRevealOrder) category: 0,
      });
      for (final progress in [0.0, .5, 1.0]) {
        expect(
          reveal.fractions(progress).values.every((value) => value == 0),
          isTrue,
        );
      }
    },
  );
}
