/// Master Base Label Text Field `18994:23694` (FIG-014), read-only
/// get_design_context 2026-12-08 (D-417). States: Default `18994:23695`,
/// Focused `18994:23724`, Written `18994:23753`, Success `18994:23782`,
/// Warning `18994:23811`, Error `18994:23838`; FA `21056:1383`..`21056:1521`.
///
/// The development snapshot has no tokens for this set, so its Master values
/// live here, as for `FieldStatusTokens` (D-406) and `OtpMasterGeometry`.
abstract final class LabelFieldTokens {
  /// Gap between the label row, the input row and the supporting row.
  static const double sectionGap = 12;

  /// Label row: horizontal padding and gap between label and indicator.
  static const double labelInset = 8;
  static const double labelGap = 6;

  /// Input Container.
  static const double padding = 14;
  static const double radius = 16;
  static const double contentGap = 12;
  static const double leadingSize = 24;
  static const double stroke = 1.5;
  static const double focusedStroke = 2;

  /// Multiline grows the Input Container to 104 (76 + 2 × 14).
  static const double multilineHeight = 104;

  /// Validation Indicator Container beside the input.
  static const double indicatorGap = 10;
  static const double indicatorMinWidth = 56;
  static const double indicatorContentGap = 4;
  static const double indicatorIcon = 20;

  /// Supporting Text row.
  static const double supportGap = 4;
  static const double supportIcon = 16;

  /// Type: size / line height in px, English tracking −4%, Persian 0.
  static const double smallSize = 14;
  static const double smallLine = 18;
  static const double bodySize = 16;
  static const double bodyLine = 20;
  static const double smallTrackingEn = -0.56;
  static const double bodyTrackingEn = -0.64;

  /// Roles.
  static const surfaceRole = 'Surface Container/Base';
  static const strokeRole = 'Outline/Variant';
  static const activeStrokeRole = 'Outline/Base';
  static const emphasisRole = 'On Surface/Emphasis';
  static const variantRole = 'On Surface/Variant';
  static const mutedRole = 'On Surface/Muted';
  static const errorRole = 'Rose/500';
}
