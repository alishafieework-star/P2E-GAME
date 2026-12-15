/// Figma sizes of the post-registration journey pages (Allow Notifications
/// `20433:179110`, All Set `20433:179161`, Welcome Back `20433:178653`).
/// They replace the HTML prototype values where the two differ (D-135: Figma
/// appearance wins for screens that exist in Figma).
abstract final class JourneyFigmaTokens {
  /// Call-to-action frame padding: the 370px button sits 16px from each edge.
  static const ctaInset = 16.0;

  /// Width of the centered Text Label under a journey title (Figma 322px,
  /// FA 21061:3655 and EN 20433:178591).
  static const bodyMax = 322.0;

  /// Allow Notifications: the bell is a 48px icon inside the 96px circle.
  static const bellIcon = 48.0;

  /// The rows sit 24px from the sides and 16px from the header and the CTA.
  static const itemsInsetH = 24.0;
  static const itemsInsetV = 16.0;

  /// All Set reward row: 52px pink tile with a 10px radius inside 12px padding.
  static const rewardTile = 52.0;
  static const rewardTileRadius = 10.0;

  /// Tour tip `20433:181354`: 370px wide, 12px padding, 16px radius, 14px between
  /// the text and the step row, 6px between the step dots and the buttons.
  static const tipWidth = 370.0;
  static const tipPad = 12.0;
  static const tipRadius = 16.0;
  static const tipFootGap = 14.0;
  static const tipButtonGap = 6.0;

  /// Create password `20433:178897`: the strength block (bar then label).
  static const powerInsetH = 8.0;
  static const powerInsetV = 14.0;
  static const powerGap = 6.0;

  /// Gap between the two password fields and the form inset.
  static const fieldsGap = 8.0;

  /// Daily Streak details sheet `20433:182199`: day tiles in rows of four.
  static const streakGridGap = 8.0;
  static const streakTextGap = 4.0;
  static const streakTileRadius = 16.0;
  static const streakTileBorder = 2.0;
  static const streakTilePadV = 16.0;
  static const streakTileGap = 8.0;
  static const streakRowGap = 12.0;
  static const streakTitle = 20.0;
  static const streakTitleLine = 26.0;
  static const streakBody = 16.0;
  static const streakBodyLine = 20.0;
  static const streakGlyph = 24.0;
  static const streakGlyphInner = 16.0;

  /// Why This Ad sheet `20433:182095`: one card, a row per reason.
  static const whyAdGap = 16.0;
  static const whyAdHairline = 2.0;
  static const whyAdPadH = 16.0;
  static const whyAdPadV = 12.0;
  static const whyAdIconGap = 12.0;
}
