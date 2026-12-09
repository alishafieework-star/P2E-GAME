/// Master "Details Card" `20207:2683`, "Receipt Card" `20278:86` and
/// "Bottom CTA" `21056:320` (file `7P9rKyX2Qketzjwwah4peT`, Dark, read-only
/// snapshot of P5/FAM-18). Hand-maintained until an L2 generator exists.
library;

/// Master Surface axis: Base sits on Surface/Base, Bright on Surface/Bright
/// screens and modals.
enum DetailsCardSurface { base, bright }

abstract final class DetailsCardTokens {
  static const double radius = 16;
  static const double padding = 12;
  static const double gap = 12;
  static const double rowsPadding = 8;
  static const double valueInline = 4;
  static const double valueNoteGap = 4;
  static const double valueUnitGap = 2;
  static const double footerInline = 8;
  static const double footerRunSpacing = 8;
  static const double priceGap = 6;

  static const double labelSize = 12;
  static const double valueSize = 14;
  static const double noteSize = 14;
  static const double unitSize = 14;

  /// Persian value is 16 (note and unit stay 14); label line 16 vs EN 14.
  static double valueFont({required bool persian}) => persian ? 16 : 14;
  static double labelLine({required bool persian}) => persian ? 16 : 14;
  static const double valueLine = 18;

  /// EN tracking is -4% (label) and -4% of 14 (value note / unit); FA is 0.
  static double labelTracking({required bool persian}) => persian ? 0 : -0.48;
  static double valueTracking({required bool persian}) => persian ? 0 : -0.56;

  /// Cut line `20207:2609`: Outline/Base, a 1.5px stroke drawn above the
  /// h-0 line (inset -1.5 top), 4px dashes with 2px gaps and the first dash
  /// cut to 2px (D-449, measured on the Master render).
  static const double cutThickness = 1.5;
  static const double dash = 4;
  static const double dashGap = 2;
  static const double dashPhase = 2;

  /// Receipt notch: 16px circle, 4px beyond the card's inner padding edge.
  static const double notch = 16;
  static const double notchOffset = 20;

  /// Receipt footer minimum height EN 46 / FA 48.
  static double receiptFooterHeight({required bool persian}) =>
      persian ? 48 : 46;
}

abstract final class BottomCtaTokens {
  static const double padding = 16;
  static const double gap = 12;
}
