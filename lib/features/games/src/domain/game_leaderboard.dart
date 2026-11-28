/// An authenticated leaderboard read model. Points and position are returned by
/// the server for the requested filter.
final class GameLeaderboard {
  const GameLeaderboard({
    required this.filters,
    required this.selectedFilter,
    required this.rows,
    required this.position,
  });

  final List<GameLeaderboardFilter> filters;
  final String selectedFilter;
  final List<GameLeaderboardPlayer> rows;
  final GameLeaderboardPosition? position;
}

typedef GameLeaderboardFilter = ({String id, String label});
typedef GameLeaderboardPlayer = ({
  String id,
  String name,
  int rank,
  int points,
  int avatarTheme,
});

final class GameLeaderboardPosition {
  const GameLeaderboardPosition({
    required this.player,
    required this.pointsToNextRank,
    required this.nearby,
  });

  final GameLeaderboardPlayer player;
  final int? pointsToNextRank;
  final List<GameLeaderboardPlayer> nearby;
}

abstract interface class GameLeaderboardRepository {
  Future<GameLeaderboard> load({
    required String gameId,
    required String filter,
    required String language,
  });
}
