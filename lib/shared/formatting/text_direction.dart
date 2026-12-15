import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show Bidi;

/// Use the first strong character so a leading number keeps its logical place.
TextDirection contentTextDirection(String value, TextDirection fallback) {
  if (Bidi.startsWithRtl(value)) return TextDirection.rtl;
  if (Bidi.startsWithLtr(value)) return TextDirection.ltr;
  return fallback;
}

/// Server-supplied text (a game title) shown inside a sentence in the other
/// direction: wrapped in a first-strong isolate so it neither reorders the
/// sentence nor takes locale digits (text class A, R6).
String isolatedServerText(String value) => '\u2068$value\u2069';
