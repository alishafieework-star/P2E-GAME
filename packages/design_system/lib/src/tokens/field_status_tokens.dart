/// Master Base Text Field "Trailing Status" (`18562:5887`, Success
/// `18563:6478`, Error `18563:6508`; FA `21056:776` / `21056:801`), read-only
/// get_design_context 2026-12-07 (D-406).
abstract final class FieldStatusTokens {
  static const double paddingHorizontal = 8;
  static const double paddingVertical = 6;
  static const double radius = 10;

  /// The icon frame is 18 and holds a 14 Fill glyph.
  static const double iconSlot = 18;
  static const double iconGlyph = 14;

  /// Label-Small: 14/18 Medium, −4% tracking in English, 0 in Persian.
  static const double labelSize = 14;
  static const double labelLine = 18;
  static const double labelTrackingEn = -0.56;

  /// The fill is the tone colour at 10%.
  static const double fillAlpha = 0.1;

  /// Raw Figma roles per tone.
  static const successRole = 'Green/500';
  static const errorRole = 'Rose/500';
}
