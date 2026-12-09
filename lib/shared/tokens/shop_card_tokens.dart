/// Master "Shop Card" `20122:322` (file `7P9rKyX2Qketzjwwah4peT`, Dark,
/// read-only, P6 W2 rows 11 + 15, D-419): Coin Pack `20122:156` and MCI Pack
/// `20122:224`. Hand-maintained until the Shop tokens leave the Design System
/// barrel (W3, R-DS-02); see `evidence/p6-shop-card-cycle.md`.
///
/// The consumer is the Shop feature's `ShopPackCard` (Local); the values sit
/// here with the other hand-maintained Master tokens.
library;

abstract final class ShopCardTokens {
  /// Pack Image: 6 inset around a radius-10 Image Frame, 80 high.
  static const double imageInset = 6;
  static const double imageRadius = 10;
  static const double imageHeight = 80;

  /// Gap between Pack Image, Pack Information and CTA Section.
  static const double sectionGap = 8;

  /// Pack Information horizontal inset (the 4px text inset sits inside it).
  static const double infoInline = 10;

  /// Pack Header gap between title and details; Pack Details row height.
  static const double headerGap = 2;
  static const double detailsRow = 16;

  /// CTA Section inset around View Pack / Progress Bar.
  static const double ctaInset = 6;

  /// Token Badge offset from the Pack Image section's top-end corner.
  static const double tokenInset = 8;
}

/// Master "Inventory Item" `20366:802` (Dark, read-only, P6 W2 row 16,
/// D-421). Consumer: the Shop feature's `ShopOwnedItemCard` (Local).
abstract final class ShopInventoryItemTokens {
  /// Row padding, gap between Tile / Content / Chevron, and corner radius.
  static const double padding = 16;
  static const double gap = 12;
  static const double radius = 16;

  /// Tile 56 with radius 14; its icon is 28.
  static const double tile = 56;
  static const double tileRadius = 14;
  static const double tileIcon = 28;

  /// Content column gap; Meta gap around the "·"; Status Row gap.
  static const double contentGap = 6;
  static const double metaGap = 4;
  static const double statusGap = 8;

  /// Trailing chevron.
  static const double chevron = 20;
}

/// Master "Payment Method" `19862:43237` (Dark, read-only, P6 W2 row 17,
/// D-422). Consumer: the Shop feature's `ShopPaymentMethodRow` (Local).
abstract final class ShopPaymentMethodTokens {
  /// Subtitle and Balance rows are 24 high; the title row is content-sized.
  static const double infoRow = 24;
}

/// Master "Transaction Card" `18994:23130` (Dark, read-only, P6 W2 row 18,
/// D-423). Consumer: the Shop feature's `ShopTransactionCard` (Local).
abstract final class ShopTransactionTokens {
  /// Point Price icon: Price Tag / Icon Medium (20).
  static const double priceIcon = 20;
}
