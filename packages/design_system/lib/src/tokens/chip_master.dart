import 'package:flutter/painting.dart';

/// Master (7P9rKyX2Qketzjwwah4peT) Chip set 19862:42707 (FIG-025), P4/FAM-07.
/// Hand-written: the Sky primitives have no skin role and the chip token
/// generator is owned by a locked change. Values come from get_variable_defs.
abstract final class ChipMasterTokens {
  static const double height = 36;
  static const double radius = 18;
  static const double gap = 6;
  static const double startInset = 12;
  static const double endInset = 14;
  static const double labelInset = 2;
  static const double metaGap = 4;
  static const double iconExtent = 20;

  /// Selected: Sky/900 fill, Sky/100 label, Sky/200 icon.
  static const Color selectedFill = Color(0xFF024A71);
  static const Color selectedLabel = Color(0xFFDFF2FE);
  static const Color selectedIcon = Color(0xFFB8E6FE);

  /// Default: Surface Container/High fill (skin role), On Surface/Base label
  /// (skin role), Sky/300 icon.
  static const Color defaultIcon = Color(0xFF74D4FF);

  static const String setId = '19862:42707';

  /// Meta divider between the label and the count (Master node 20255:207003).
  static const String countDivider = '·';

  static String variantId({required bool selected, required bool persian}) =>
      switch ((selected, persian)) {
        (true, false) => '19858:37010',
        (false, false) => '19862:42702',
        (true, true) => '21056:1608',
        (false, true) => '21056:1620',
      };
}
