import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';

import '../domain/shop_catalog.dart';
import 'shop_providers.dart';
export '../domain/shop_catalog.dart';

final shopCatalogLoadProvider = FutureProvider(
  (ref) => ref.watch(shopRepositoryProvider).loadCatalog(),
);
final shopHistoryProvider = FutureProvider(
  (ref) => ref.watch(shopRepositoryProvider).loadHistory(),
);

/// Derived synchronous view model preserves the existing screen-state contract.
final shopCatalogProvider = Provider<ShopCatalog>((ref) {
  final result = ref.watch(shopCatalogLoadProvider).value;
  return switch (result) {
    Success(:final value) => value,
    Failure(:final error) =>
      error is NetworkFailure || error is OfflineFailure
          ? ShopCatalog.offline
          : ShopCatalog.failed,
    _ => ShopCatalog.loading,
  };
});

/// The shell consumes server data, never a hard-coded presentation count.
final shopNavigationBadgeCountProvider = Provider<int?>((ref) {
  final catalog = ref.watch(shopCatalogProvider);
  final count = catalog.navigationBadgeCount;
  return catalog.status == ShopPageStatus.ready && count != null && count > 0
      ? count
      : null;
});
