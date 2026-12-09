/// Master "Leaderboard Row" `20247:143755` (file `7P9rKyX2Qketzjwwah4peT`,
/// Dark, read-only snapshot of P5/FAM-27). Hand-maintained until an L2
/// generator exists; see `evidence/p5-leaderboard-cycle.md`.
library;

/// Master State axis.
enum LeaderboardRowState { defaultState, skeleton }

abstract final class LeaderboardRowTokens {
  static const double height = 64;
  static const double radius = 20;
  static const double padding = 16;
  static const double gap = 12;
  static const double rankWidth = 38;
  static const double rankHeight = 32;
  static const double branchWidth = 14;
  static const double branchOverhang = 2;
  static const double rankLabelWidth = 18;
  static const double skeletonWidth = 102;
  static const double skeletonHeight = 12;
  static const double skeletonRadius = 6;

  /// EN rank 16/20, FA 18/20; name EN 16/20 (-4%), FA 16/24.
  static double rankFont({required bool persian}) => persian ? 18 : 16;
  static const double rankLine = 20;
  static const double nameSize = 16;
  static double nameLine({required bool persian}) => persian ? 24 : 20;
  static double nameTracking({required bool persian}) => persian ? 0 : -0.64;
}
