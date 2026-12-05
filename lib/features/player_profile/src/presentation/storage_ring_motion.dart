import '../../../../shared/platform/managed_cache.dart';
import 'widgets/storage_usage_ring.dart';

/// D-317: source color order. Supply the approved eased entrance progress from
/// the shared motion controller; this mapping introduces no timing literal.
const storageRingRevealOrder = [
  ManagedCacheCategory.gamesData, // blue
  ManagedCacheCategory.reelsAndVideos, // green
  ManagedCacheCategory.images, // red
  ManagedCacheCategory.cache, // yellow
  ManagedCacheCategory.other, // gray, completes after the requested colors
];

/// A measured zero is supported; a missing category is unknown and must render
/// the separate unavailable state rather than a fabricated zero/percentage.
final class StorageRingReveal {
  StorageRingReveal(Map<ManagedCacheCategory, int> measuredBytes)
    : bytes = Map.unmodifiable(measuredBytes) {
    if (storageRingRevealOrder.any(
          (category) => !bytes.containsKey(category),
        ) ||
        bytes.length != storageRingRevealOrder.length ||
        bytes.values.any((value) => value < 0)) {
      throw const FormatException(
        'Complete nonnegative storage measurements required',
      );
    }
  }
  final Map<ManagedCacheCategory, int> bytes;
  int get totalBytes => bytes.values.fold(0, (sum, value) => sum + value);

  /// Returns visible absolute fractions of the complete ring. Later slices
  /// remain zero until the preceding slice reaches its real target. A slice's
  /// share also defines its share of the approved total entrance duration.
  Map<ManagedCacheCategory, double> fractions(double progress) {
    final total = totalBytes;
    return sequentialStorageRingFractions(storageRingRevealOrder, {
      for (final category in storageRingRevealOrder)
        category: total == 0 ? 0.0 : bytes[category]! / total,
    }, progress);
  }
}
