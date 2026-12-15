/// Master "Settings Row" `20686:198749` (file `7P9rKyX2Qketzjwwah4peT`, Dark,
/// read-only snapshot of P5/FAM-17). Hand-maintained until an L2 generator exists.
library;

/// Master Trailing axis. Trailing=Value with no value is Master
/// `showValue=false` (an empty trailing slot). [badge] is the sibling Master
/// set Menu Item `21058:74580` (D-430): same geometry, Emphasis label and a
/// Large primary Badge; with no value it is Menu Item `showBadge=false`.
enum ListRowTrailing { chevron, value, toggle, radio, reward, badge }

/// Text tone (D-429). Master Settings Row has only [standard]; [destructive]
/// (Rose/500 label and icon) and [muted] (one gray for every part, the HTML
/// `uniformGray` Settings rows) are the Settings product tones D-391 moved here.
enum ListRowTone { standard, destructive, muted }

/// How the trailing value shares the row width (D-429): [hug] sizes to the
/// text; [flexible] / [extended] give it 1 / 2 parts of 3 against the label's
/// 2; [intrinsic] hugs up to half the row.
enum ListRowValueLayout { hug, flexible, extended, intrinsic }

abstract final class ListRowTokens {
  static const double minHeight = 56;
  static const double paddingInline = 18;
  static const double paddingBlock = 16;
  static const double gap = 14;
  static const double icon = 24;
  static const double chevron = 20;
  static const double trailingGap = 6;

  /// Gap between label and detail: EN 2, FA 4.
  static double metaGap({required bool persian}) => persian ? 4 : 2;

  static const double labelSize = 16;
  static const double detailSize = 12;
  static const double valueSize = 14;

  /// Master text uses "normal" leading; Outfit resolves it to these lines.
  static const double labelLine = 20;

  /// Settings rows in the FA frames use automatic Kalameh leading: label 27,
  /// detail 20, value 24 (measured on Master frames 21061:174977 and
  /// 20688:198163; row 59 vs EN 56).
  static const double labelLineFa = 27;
  static const double detailLineFa = 20;
  static const double valueLineFa = 24;

  /// Menu Item FA label line (Persian/Variant/Body-Large).
  static const double menuLabelLineFa = 24;

  /// Menu Item EN label tracking (English/Variant/Body-Large, -4%).
  static const double menuLabelTracking = -0.64;
  static const double detailLine = 15;
  static const double valueLine = 18;

  /// Trailing=Toggle switch slot (AppSwitch extent).
  static const double switchWidth = 48;
  static const double switchHeight = 28;
}
