/// Master "Stat Tile" `21058:74563` and "Verify Status" `20604:196` (file
/// `7P9rKyX2Qketzjwwah4peT`, Dark, read-only snapshot of P5/FAM-30).
/// Hand-maintained until an L2 generator exists; see
/// `evidence/p5-stat-verify-cycle.md`.
library;

import 'dart:ui' show Color;

/// Plate and glyph roles of a Stat Tile instance. [source] is the component
/// default (Home total roles); the others are the Account Menu instance
/// overrides: `Container/<tone>` plate with `On Container/<tone>` glyph.
enum StatTileTone {
  source,
  pink,
  emerald,
  purple;

  /// Raw skin roles (plate, glyph); null for [source].
  (String, String)? get roles => switch (this) {
    StatTileTone.source => null,
    StatTileTone.pink => ('Countainer/Pink', 'On Container/Pink'),
    StatTileTone.emerald => ('Countainer/Emerald', 'On Container/Emerald'),
    StatTileTone.purple => ('Countainer/Purple', 'On Container/Purple'),
  };
}

/// Master Status axis.
enum VerifyStatusKind { notVerified, inReview, verified, rejected }

abstract final class StatTileTokens {
  static const double radius = 18;
  static const double paddingVertical = 10;
  static const double gap = 4;
  static const double plate = 28;
  static const double glyph = 14;

  /// Gap between tiles in a Master "Stats" row (Account Menu `20433:222668`).
  static const double groupGap = 10;

  /// Value EN 16/20 (-4%), FA 16/24; label EN 12/14 (-4%), FA 12/18.
  static double valueLine({required bool persian}) => persian ? 24 : 20;
  static double labelLine({required bool persian}) => persian ? 18 : 14;
  static double valueTracking({required bool persian}) => persian ? 0 : -0.64;
  static double labelTracking({required bool persian}) => persian ? 0 : -0.48;
}

abstract final class VerifyStatusTokens {
  static const double radius = 6;
  static const double paddingHorizontal = 8;
  static const double paddingVertical = 4;
  static const double gap = 4;
  static const double icon = 14;
  static const double fontSize = 12;
  static double line({required bool persian}) => persian ? 16 : 14;
  static double tracking({required bool persian}) => persian ? 0 : -0.48;

  /// Master Status/Warning, Palette/Primary, Status/Success, Status/Error.
  static const Color warning = Color(0xFFFE9A00);
  static const Color primary = Color(0xFF00A6F4);
  static const Color success = Color(0xFF00C951);
  static const Color error = Color(0xFFFF2056);

  /// Master container fills are the same hues at 10%.
  static const double containerAlpha = 0.1;

  static Color ink(VerifyStatusKind kind) => switch (kind) {
    VerifyStatusKind.notVerified => warning,
    VerifyStatusKind.inReview => primary,
    VerifyStatusKind.verified => success,
    VerifyStatusKind.rejected => error,
  };
}
