import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show Bidi;

/// Use the first strong character so a leading number keeps its logical place.
TextDirection contentTextDirection(String value, TextDirection fallback) {
  if (Bidi.startsWithRtl(value)) return TextDirection.rtl;
  if (Bidi.startsWithLtr(value)) return TextDirection.ltr;
  return fallback;
}
