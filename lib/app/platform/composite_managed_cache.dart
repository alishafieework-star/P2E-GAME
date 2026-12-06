import '../../shared/platform/managed_cache.dart';

/// Combines disjoint file owners, retaining measurements when one owner fails.
final class CompositeManagedCache implements ManagedCache {
  const CompositeManagedCache(this.owners);
  final Map<ManagedCacheCategory, ManagedCache> owners;

  @override
  Future<ManagedCacheInventory> measure() async {
    final entries = <ManagedCacheUsage>[];
    for (final owner in owners.values.toSet()) {
      try {
        final inventory = await owner.measure();
        entries.addAll(
          inventory.categories.where(
            (item) => identical(owners[item.category], owner),
          ),
        );
      } on Exception {
        // A missing owner does not turn its bytes into a zero measurement.
      }
    }
    return ManagedCacheInventory(entries);
  }

  @override
  Future<ManagedCacheClearResult> clear(
    Set<ManagedCacheCategory> selected,
  ) async {
    final before = await measure();
    final issues = <String, ManagedCacheIssue>{};
    final unavailable = selected.difference(owners.keys.toSet());
    var files = 0;
    var bytes = 0;
    for (final owner in owners.values.toSet()) {
      final categories = selected
          .where((item) => identical(owners[item], owner))
          .toSet();
      if (categories.isEmpty) continue;
      try {
        final result = await owner.clear(categories);
        files += result.deletedFiles;
        bytes += result.deletedBytes;
        issues.addAll(result.issues);
        unavailable.addAll(result.unavailableCategories);
      } on Exception {
        unavailable.addAll(categories);
      }
    }
    return ManagedCacheClearResult(
      before: before,
      after: await measure(),
      deletedFiles: files,
      deletedBytes: bytes,
      issues: issues,
      unavailableCategories: unavailable,
    );
  }
}
