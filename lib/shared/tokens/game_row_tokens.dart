/// Master "Game Row" `21058:43878` (EN `19864:50100`, FA `21058:43856`) and
/// its instance in "Games Expand Card" `18457:14486` (EN `18457:12229`), file
/// `7P9rKyX2Qketzjwwah4peT`, Dark, read with `get_design_context` on
/// 2026-12-07. Hand-maintained until an L2 generator exists; see
/// `evidence/p6-game-row-cycle.md`.
library;

abstract final class GameRowTokens {
  /// Featured layout: Master standalone Game Row icon is 54 (`19864:50088`);
  /// the Expand Card instance keeps 48 through `HomeTokens.infoCardIcon` (D-449).
  static const double icon = 54;

  /// Caption under the action: Baseline/Status-Medium SemiBold 10.
  /// EN line 12 with -4% tracking; FA line 14 with no tracking.
  static const double captionSize = 10;
  static double captionLine({required bool persian}) => persian ? 14 : 12;
  static double captionTracking({required bool persian}) => persian ? 0 : -0.4;
}
