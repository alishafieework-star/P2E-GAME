import 'package:flutter/painting.dart';

/// Measured from Figma Master "Notification settings" `20689:197692`
/// (Dark, read-only). Hand-maintained until an L2 generator exists; every
/// value below is a Figma instance value, never a free choice (D-455).
abstract final class NotificationTokens {
  // Summary card `20689:197815` first child.
  static const double summaryRadius = 20;
  static const double summaryPadding = 16;
  static const double summaryGap = 14;
  static const double tileRadius = 12;
  static const double tilePadding = 8;
  static const double summaryTitleSize = 16;
  static const double summaryTitleLine = 20;
  static const double summaryDetailSize = 12;
  static const double summaryDetailLine = 15;
  static const double metaGap = 2;

  // Switch slot of the summary card (Master Switch 48x28).
  static const double switchWidth = 48;
  static const double switchHeight = 28;

  // Time wheel (provisional, R-147): five rows, 44 each, like the date wheel.
  static const double wheelRowHeight = 44;
  static const int wheelVisibleRows = 5;
  static const int minuteStep = 5;

  // Weekday chips `20689:198731`: 40px circles.
  static const double dayChip = 40;
  static const double dayChipGap = 6;
  static const double timeTilePadding = 14;
  static const double timeTileRadius = 14;
}

/// Measured from Figma Master "Notifications" `20433:181634` (Dark,
/// read-only). Same rule as [NotificationTokens]: Figma values only (D-457).
abstract final class NotificationInboxTokens {
  // Icon-frame fills: Master Container/Pink, Cyan, Teal, Emerald (O-004).
  static const framePink = Color(0xFFEEB0C6); // OVERRIDE(O-004): pink
  static const frameCyan = Color(0xFFC0F0FF); // OVERRIDE(O-004): cyan
  static const frameTeal = Color(0xFFD3F7FF); // OVERRIDE(O-004): teal
  static const frameEmerald = Color(0xFFA1F2DC); // OVERRIDE(O-004): green

  // Page and sections: Today/Earlier frames are 16-padded, 12 apart.
  static const double pageInset = 16;
  static const double sectionGap = 12;
  static const double sectionLabelInset = 8;
  static const double groupRadius = 16;

  // Header `20433:181640`.
  static const double headerBlock = 8;
  static const double headerTitleInset = 8;
  static const double markAllHeight = 34;
  static const double markAllInset = 10;
  static const double markAllRadius = 10;

  // Category tabs `20433:181644`.
  static const double tabsBlock = 6;
  static const double tabsGap = 6;

  // Row `20433:181660`.
  static const double rowPadding = 12;
  static const double rowGap = 12;
  static const double frameSize = 42;
  static const double frameRadius = 10;
  static const double glyphSize = 24;
  static const double topGap = 8;
  static const double contentGap = 4;
  static const double unreadDot = 8;
  static const double actionsTop = 6;
  static const double actionsGap = 8;

  // Footer card `20433:181810`.
  static const double footerGap = 16;
  static const double footerTrailing = 42;
}

/// In-app banner (D-459). Not in Master: it reuses the inbox row on the inbox
/// card surface, so only the timing and lift are chosen here.
abstract final class NotificationBannerTokens {
  static const Duration showFor = Duration(seconds: 5);
  static const Duration motion = Duration(milliseconds: 220);
  static const double elevation = 8;
  static const double topGap = 8;
}
