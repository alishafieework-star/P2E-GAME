/// Master "Price Tag / Points" `20078:366` and "Price Tag / Icon" `20078:314`
/// (file `7P9rKyX2Qketzjwwah4peT`, Dark, read-only snapshot of P5/FAM-11).
///
/// Hand-maintained until a Master token generator exists for L2; every number
/// below is read from the Master variants listed in
/// `docs/design-system/architecture-standardization-master-plan/evidence/p5-pricetag-cycle.md`.
library;

/// Master size axis: Small / Medium / Large.
enum PriceTagSize { small, medium, large }

/// Master style axis: Pill (chip), Plain (inline), Glass (on media).
///
/// [overlay] is not a Master style (D-452, owner direction): the Pill fill at
/// [PriceTagTokens.overlayAlpha], for a reward that sits on artwork.
enum PriceTagStyle { pill, plain, glass, overlay }

/// Master type axis. The icon is [PriceTagIconTokens] (`Price Tag / Icon`);
/// the Price Tag set has no Level type.
enum PriceTagType { points, coins, token, rial }

abstract final class PriceTagTokens {
  /// Amount/unit font size. EN 12/14/16. FA Medium is 16 in Master; FA Small
  /// and Large are extended by the same +2 step (not read from Master).
  static double fontSize(PriceTagSize size, {required bool persian}) =>
      switch (size) {
        PriceTagSize.small => persian ? 14 : 12,
        PriceTagSize.medium => persian ? 16 : 14,
        PriceTagSize.large => persian ? 18 : 16,
      };

  /// Line height in px (Number-Small 14, Number-Medium 18, Number-Large 20).
  static double lineHeight(PriceTagSize size) => switch (size) {
    PriceTagSize.small => 14,
    PriceTagSize.medium => 18,
    PriceTagSize.large => 20,
  };

  static const double pillVerticalPad = 4;
  static const double pillNearPad = 4; // icon side
  static const double pillFarPad = 8; // text side (and Rial both sides)

  /// Text-side padding next to an icon: Small 6 (read from the Settings Row
  /// Reward instance `20078:345`), Medium 8; Large extended as 8.
  static double iconFarPad(PriceTagSize size) =>
      size == PriceTagSize.small ? 6 : pillFarPad;
  static const double iconGap = 4;
  static const double amountUnitGap = 2;

  /// D-452: Pill fill alpha for [PriceTagStyle.overlay]. Provisional; Master
  /// paints the on-artwork Pill opaque.
  static const double overlayAlpha = 0.7;
  static const double glassBorder = 1;
  // Master Glass blur is 5; not painted on cards (D-129, E-120).

  /// Overlay/White-14 as an alpha applied to the white alpha role.
  static const double glassBorderAlpha = 0.14;

  /// Medium pill radius is 14 in Master; other sizes are fully rounded.
  static double radius(PriceTagSize size) => switch (size) {
    PriceTagSize.small => 12,
    PriceTagSize.medium => 14,
    PriceTagSize.large => 16,
  };
}

/// Master "Price Tag / Icon" (`20078:314`) Type axis.
enum PriceTagIconType { points, coins, token, level, rial }

/// Master "Price Tag / Icon" Size axis: 16 / 20 / 24 / 48.
enum PriceTagIconSize { small, medium, large, xLarge }

/// Master "Price Tag / Icon" (`20078:314`), read-only get_design_context and
/// get_variable_defs, 2026-12-07 (D-407).
abstract final class PriceTagIconTokens {
  /// Circular plate diameter.
  static double plate(PriceTagIconSize size) => switch (size) {
    PriceTagIconSize.small => 16,
    PriceTagIconSize.medium => 20,
    PriceTagIconSize.large => 24,
    PriceTagIconSize.xLarge => 48,
  };

  /// The Fill glyph frame: inset 6.25% / 5% / 8.33% / 6.25% of the plate.
  static double glyph(PriceTagIconSize size) => switch (size) {
    PriceTagIconSize.small => 14,
    PriceTagIconSize.medium => 18,
    PriceTagIconSize.large => 20,
    PriceTagIconSize.xLarge => 42,
  };

  /// Raw Figma plate role. Master names these `Container/*`; the skin keeps
  /// the older `Countainer/*` spelling for the same values (E-001).
  static String plateRole(PriceTagIconType type) => switch (type) {
    PriceTagIconType.points => 'Countainer/Pink',
    PriceTagIconType.coins => 'Countainer/Emerald',
    PriceTagIconType.token => 'Container/Cyan',
    PriceTagIconType.level => 'Countainer/Purple',
    PriceTagIconType.rial => 'Countainer/Teal',
  };

  /// Raw Figma glyph role.
  static String glyphRole(PriceTagIconType type) => switch (type) {
    PriceTagIconType.points => 'On Container/Pink',
    PriceTagIconType.coins => 'On Container/Emerald',
    PriceTagIconType.token => 'On Container/Cyan',
    PriceTagIconType.level => 'On Container/Purple',
    PriceTagIconType.rial => 'On Container/Teal',
  };

  /// Master symbol id per (type, size).
  static String nodeId(PriceTagIconType type, PriceTagIconSize size) =>
      switch ((type, size)) {
        (PriceTagIconType.points, PriceTagIconSize.small) => '20078:302',
        (PriceTagIconType.coins, PriceTagIconSize.small) => '20078:305',
        (PriceTagIconType.token, PriceTagIconSize.small) => '20078:308',
        (PriceTagIconType.level, PriceTagIconSize.small) => '20078:311',
        (PriceTagIconType.rial, PriceTagIconSize.small) => '20288:6',
        (PriceTagIconType.points, PriceTagIconSize.medium) => '20288:10',
        (PriceTagIconType.coins, PriceTagIconSize.medium) => '20288:19',
        (PriceTagIconType.token, PriceTagIconSize.medium) => '20288:28',
        (PriceTagIconType.level, PriceTagIconSize.medium) => '20288:37',
        (PriceTagIconType.rial, PriceTagIconSize.medium) => '20288:46',
        (PriceTagIconType.points, PriceTagIconSize.large) => '20288:13',
        (PriceTagIconType.coins, PriceTagIconSize.large) => '20288:22',
        (PriceTagIconType.token, PriceTagIconSize.large) => '20288:31',
        (PriceTagIconType.level, PriceTagIconSize.large) => '20288:40',
        (PriceTagIconType.rial, PriceTagIconSize.large) => '20288:49',
        (PriceTagIconType.points, PriceTagIconSize.xLarge) => '20288:16',
        (PriceTagIconType.coins, PriceTagIconSize.xLarge) => '20288:25',
        (PriceTagIconType.token, PriceTagIconSize.xLarge) => '20288:34',
        (PriceTagIconType.level, PriceTagIconSize.xLarge) => '20288:43',
        (PriceTagIconType.rial, PriceTagIconSize.xLarge) => '20288:52',
      };
}
