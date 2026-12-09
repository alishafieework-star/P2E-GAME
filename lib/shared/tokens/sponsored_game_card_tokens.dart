/// Master "Sponsored Game Card" `21033:135766` (EN `20229:129995`, FA
/// `21033:135737`, file `7P9rKyX2Qketzjwwah4peT`, Dark), read with
/// `get_design_context` on 2026-12-07. Hand-maintained until an L2 generator
/// exists; see `evidence/p6-sponsored-card-cycle.md`.
library;

abstract final class SponsoredGameCardTokens {
  static const double width = 276;
  static const double radius = 16;
  static const double padding = 12;
  static const double image = 80;
  static const double imageRadius = 12;
  static const double gap = 12;
  static const double infoGap = 4;

  /// Rate pill: Surface Container/Low, radius 8, horizontal 6 (FA adds 2
  /// vertical), star 14.
  static const double rateRadius = 8;
  static const double ratePadHorizontal = 6;
  static double ratePadVertical({required bool persian}) => persian ? 2 : 0;
  static const double star = 14;

  /// Title Label-Medium SemiBold 16/20; meta Body-Medium Regular 14 (EN 18,
  /// FA 22); rating Number-Medium Regular (EN 14/18, FA 16/18).
  static const double titleSize = 16;
  static const double titleLine = 20;
  static const double metaSize = 14;
  static double metaLine({required bool persian}) => persian ? 22 : 18;
  static double ratingSize({required bool persian}) => persian ? 16 : 14;
  static const double ratingLine = 18;
  static double tracking(double size, {required bool persian}) =>
      persian ? 0 : size * -0.04;
}
