/// Measured app-owned, disposable data. Unknown/unregistered categories are not
/// represented as zero bytes and essential state is never an implicit category.
enum ManagedCacheCategory { gamesData, reelsAndVideos, images, cache, other }

final class ManagedCacheUsage {
  const ManagedCacheUsage({
    required this.category,
    required this.bytes,
    required this.files,
  });
  final ManagedCacheCategory category;
  final int bytes, files;
}

final class ManagedCacheInventory {
  ManagedCacheInventory(Iterable<ManagedCacheUsage> categories)
    : categories = List.unmodifiable(categories) {
    if (this.categories.any((entry) => entry.bytes < 0 || entry.files < 0) ||
        measuredCategories.length != this.categories.length) {
      throw const FormatException(
        'Unique nonnegative cache measurements required',
      );
    }
  }
  final List<ManagedCacheUsage> categories;
  int get measuredBytes =>
      categories.fold(0, (sum, entry) => sum + entry.bytes);
  Set<ManagedCacheCategory> get measuredCategories =>
      categories.map((entry) => entry.category).toSet();
}

enum ManagedCacheIssue {
  changedSinceMeasurement,
  unavailable,
  failed,
  accountChanged,
}

final class ManagedCacheClearResult {
  ManagedCacheClearResult({
    required this.before,
    required this.after,
    required this.deletedFiles,
    required this.deletedBytes,
    required Map<String, ManagedCacheIssue> issues,
    Set<ManagedCacheCategory> unavailableCategories = const {},
  }) : issues = Map.unmodifiable(issues),
       unavailableCategories = Set.unmodifiable(unavailableCategories);
  final ManagedCacheInventory before, after;
  final int deletedFiles, deletedBytes;

  /// Opaque entry ids, not paths or content. Partial failures remain retryable.
  final Map<String, ManagedCacheIssue> issues;
  final Set<ManagedCacheCategory> unavailableCategories;
  bool get complete => issues.isEmpty && unavailableCategories.isEmpty;
}

abstract interface class ManagedCache {
  Future<ManagedCacheInventory> measure();
  Future<ManagedCacheClearResult> clear(Set<ManagedCacheCategory> selected);
}
