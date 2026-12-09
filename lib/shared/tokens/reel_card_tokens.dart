/// Master "Reel Card" `21032:122459` (EN `19864:45888`, FA `21032:122445`,
/// file `7P9rKyX2Qketzjwwah4peT`, Dark), read with `get_design_context` on
/// 2026-12-07. Hand-maintained until an L2 generator exists; see
/// `evidence/p6-reel-card-cycle.md`.
library;

abstract final class ReelCardTokens {
  static const double width = 140;
  static const double height = 248;
  static const double radius = 16;

  /// Shade: transparent at 35% to Alpha/Black 85% at the bottom.
  static const double shadeStart = 0.35;
  static const double shadeOpacity = 0.85;

  /// Views pill (Overlay/Black-50) at the top-start corner.
  static const double viewsInset = 8;
  static const double viewsOpacity = 0.5;
  static const double viewsPadStart = 6;
  static const double viewsPadEnd = 8;
  static const double viewsPadVertical = 4;
  static const double viewsRadius = 6;
  static const double viewsGap = 2;
  static const double viewsIcon = 14;

  /// Caption block pinned to the bottom.
  static const double captionPadHorizontal = 10;
  static const double captionPadBottom = 10;
  static const double captionGap = 6;
  static const double gameIcon = 18;
  static const double gameRadius = 5;

  /// Views Status-Medium SemiBold 10, caption Body-Small SemiBold 12,
  /// game Status-Medium Medium 10. EN tracks -4%, FA does not.
  static const double viewsSize = 10;
  static const double captionSize = 12;
  static const double gameSize = 10;
  static double viewsLine({required bool persian}) => persian ? 14 : 12;
  static double captionLine({required bool persian}) => persian ? 18 : 14;
  static double gameLine({required bool persian}) => persian ? 14 : 12;
  static double tracking(double size, {required bool persian}) =>
      persian ? 0 : size * -0.04;
}
