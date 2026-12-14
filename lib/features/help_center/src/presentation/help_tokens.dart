import 'package:flutter/painting.dart';

/// Measured from Figma Master "Help Center" `20439:178352` (Dark, read-only).
/// Hand-maintained like the notification tokens; Figma values only (D-470).
abstract final class HelpTokens {
  // Colors missing from the skin roles (registered as O-005).
  static const containerPurple = Color(0xFFD0C4E8); // OVERRIDE(O-005)
  static const overlayWhite90 = Color(0xE6FFFFFF); // OVERRIDE(O-005)
  static const overlayBlack35 = Color(0x59000000); // OVERRIDE(O-005)
  static const overlayWhite6 = Color(0x0FFFFFFF); // OVERRIDE(O-005)
  static const islandShadow = Color(0x80000000); // OVERRIDE(O-005)

  static const double pageInset = 16;
  static const double sectionGap = 16;
  static const double bodyBottom = 96;

  // Quick cards `20448:179114`.
  static const double quickGap = 12;
  static const double quickHeight = 172;
  static const double quickRadius = 20;
  static const double quickPadding = 16;
  static const double quickFrame = 40;
  static const double quickFrameRadius = 12;
  static const double quickArrow = 32;
  static const double quickArrowRadius = 10;

  // Trending chips.
  static const double chipHeight = 36;
  static const double chipRadius = 18;
  static const double chipPadding = 12;
  static const double chipGap = 8;

  // FAQ rows `20453:179440`.
  static const double rowPaddingH = 16;
  static const double rowPaddingV = 14;
  static const double rowGap = 12;
  static const double listRadius = 16;

  // Still need help ladder `20448:178735`.
  static const double ladderRadius = 20;
  static const double ladderPadding = 16;
  static const double ladderGap = 14;
  static const double stepTile = 28;
  static const double stepRadius = 8;
  static const double stepGap = 12;

  // New request row `20461:180447`.
  static const double requestIcon = 42;
  static const double requestIconRadius = 12;
  static const double requestPaddingV = 14;
  static const double requestIconGlyph = 24;
  static const double requestChevron = 20;

  // New Ticket `20739:205669`.
  static const double progressHeight = 4;
  static const double progressRadius = 2;
  static const double progressGap = 6;
  static const double pillRadius = 8;
  static const double pillPadH = 10;
  static const double pillPadV = 6;
  static const double orderRadius = 14;
  static const double orderPad = 12;

  // Help Island `20448:179349`.
  static const double islandPadding = 6;
  static const double islandRadius = 24;
  static const double islandTabRadius = 16;
  static const double islandTabPaddingH = 18;
  static const double islandTabPaddingV = 8;
  static const double islandSearch = 60;
  static const double islandSearchRadius = 20;
  static const double islandGap = 10;
  static const double islandBottom = 8;
  static const double iconSize = 24;

  // Answer `20457:180104`.
  static const double stepNumber = 28;
  static const double stepNumberRadius = 8;
  static const double cardRadius = 16;
  static const double cardPadding = 16;
  static const double buttonRadius = 10;

  // Attachments `20862:203181`.
  static const double attachTile = 72;
  static const double attachRadius = 12;
  static const double attachGap = 10;
  static const double attachRemove = 22;
  static const double attachRemoveInset = 4;
  static const double bubbleImage = 120;
}
