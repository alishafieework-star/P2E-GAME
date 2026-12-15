import 'package:flutter/widgets.dart';

/// Alignment for a Latin-only value (username, password) that is edited left to
/// right in every locale: it starts on the reading side, so on the right in RTL
/// (Master FA 21061:3882 and 21061:3950).
TextAlign latinFieldAlign(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    // PHYSICAL: LTR editor whose value starts on the RTL reading side.
    ? TextAlign.right
    : TextAlign.left;
