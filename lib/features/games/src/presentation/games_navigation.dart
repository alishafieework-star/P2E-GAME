import 'package:mygame_p2e/shared/navigation/app_locations.dart';

import '../domain/games_catalog.dart';

/// Server keys may contain `_`. Identity v1.1 only allows that after `:`.
String gamesElement(String scope, [String? key]) {
  final base = scope
      .split('.')
      .map((part) => part.toLowerCase().replaceAll(RegExp(r'[^a-z0-9-]'), '-'))
      .join('.');
  if (key == null || key.isEmpty) return base;
  final safe = key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_-]'), '-');
  return '$base:$safe';
}

/// Appends one keyed slot without rewriting a parent that already has `:`.
String gamesSlot(String parent, String slot, String key) {
  final safeSlot = slot.toLowerCase().replaceAll(RegExp(r'[^a-z0-9-]'), '-');
  final safe = key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_-]'), '-');
  if (safe.isEmpty) return '$parent:$safeSlot';
  return '$parent.$safeSlot:$safe';
}

/// Resolve a server action against the known catalog and app routes.
String? gamesRouteFor({
  required String origin,
  required GamesCatalog catalog,
  required GamesAction action,
  String? reelModuleId,
}) => switch (action.kind) {
  'game' when catalog.games.containsKey(action.id) => AppLocations.gameFrom(
    origin,
    action.id,
  ),
  'studio' when catalog.studios.containsKey(action.id) => AppLocations.studioOn(
    AppLocations.tabOf(origin),
    action.id,
  ),
  'reel' when catalog.reels.containsKey(action.id) => AppLocations.gamesReel(
    action.id,
    moduleId: reelModuleId,
  ),
  'bookmarks' when action.id == 'saved' => AppLocations.gamesBookmarks,
  'downloads' when action.id == 'manage' => AppLocations.gamesDownloads,
  'search' when action.id == 'discover' => AppLocations.gamesSearch,
  'charts' when catalog.charts.any((chart) => chart.id == action.id) => Uri(
    path: AppLocations.gamesCharts,
    queryParameters: {'filter': action.id},
  ).toString(),
  'account' when action.id == 'profile' => AppLocations.accountMenu,
  'wallet' when action.id == 'coins' => AppLocations.shopCoins,
  _ => null,
};
