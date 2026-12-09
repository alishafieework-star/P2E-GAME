/// Master "Choice Row" `20604:175` (file `7P9rKyX2Qketzjwwah4peT`, Dark,
/// read-only, P6 W2 row 31 / D-435). Hand-maintained until an L2 generator
/// exists; roles and numbers only.
library;

abstract final class ChoiceRowTokens {
  static const double radius = 16;
  static const double padding = 16;
  static const double gap = 12;

  /// Selected: Palette/Primary stroke; Master grows the frame by it (72 → 75).
  static const double selectedStroke = 1.5;
  static const double tile = 40;
  static const double tileRadius = 12;
  static const double icon = 24;
  static const double titleBadgeGap = 6;

  /// Title row to subtitle: EN 2, FA 4.
  static double textGap({required bool persian}) => persian ? 4 : 2;

  /// Label-Medium.
  static const double titleSize = 16;
  static const double titleLine = 20;
  static const double titleTracking = -0.64;

  /// Body-Small (Variant): EN line 14, FA line 18.
  static const double subtitleSize = 12;
  static double subtitleLine({required bool persian}) => persian ? 18 : 14;
  static const double subtitleTracking = -0.48;
}
