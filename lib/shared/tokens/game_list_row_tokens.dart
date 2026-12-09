/// Master "Game List Row" `19914:397` (file `7P9rKyX2Qketzjwwah4peT`, Dark,
/// read-only snapshot of P5/FAM-23). Hand-maintained until an L2 generator
/// exists; numbers come from the Master variants in
/// `docs/design-system/architecture-standardization-master-plan/evidence/p5-game-rows-cycle.md`.
library;

/// Master State axis.
enum GameListRowState { downloading, waiting, update, installed, bookmarked }

abstract final class GameListRowTokens {
  static const double radius = 20;
  static const double padding = 12;
  static const double gap = 14;

  /// Master Game Icon is 54x54 in every state (`19914:352`, `19914:275`); its
  /// aspect-48/48 frame is a ratio, not the size (D-449).
  static const double icon = 54;
  static const double iconRadius = 10;

  /// Master content floor: every non-downloading row is 78 tall (24 + 54).
  static const double contentMinHeight = 54;
  static const double ctaGap = 8;
  static const double star = 14;
  static const double metaGap = 4;
  static const double ratingGap = 2;
  static const double badgeGap = 4;

  static const double nameSize = 20;
  static const double nameLine = 26;
  static const double metaSize = 14;
  static const double metaLine = 18;

  /// FA divider glyph in the details group has line height 22 (Master).
  static const double faDividerLine = 22;

  /// EN: -4% of size; FA: 0.
  static double nameTracking({required bool persian}) => persian ? 0 : -0.8;
  static double metaTracking({required bool persian}) => persian ? 0 : -0.56;

  /// Downloading rows space name, meta and progress by 6; FA non-downloading
  /// rows by 4; EN non-downloading rows have no gap.
  static double infoGap({required bool downloading, required bool persian}) =>
      downloading ? 6 : (persian ? 4 : 0);
}
