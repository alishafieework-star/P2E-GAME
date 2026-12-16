import 'dart:ui';

import 'digits.dart';

/// Keeps a phone number or digit groups in their own order inside
/// right-to-left text. Left-to-right text needs no marks.
String isolateLtr(String value, TextDirection direction) =>
    direction == TextDirection.rtl ? '\u2066$value\u2069' : value;

/// Current Iranian10-digit address contract. Storage/wire remain plain ASCII;
/// the editable display follows the source five/five postal grouping.
String formatIranianPostalCode(String raw, {required String languageCode}) {
  final plain = normalizeDigits(raw).replaceAll(RegExp(r'[\s-]'), '');
  final display = RegExp(r'^\d{10}$').hasMatch(plain)
      ? '${plain.substring(0, 5)}-${plain.substring(5)}'
      : raw;
  return localizedDigits(display, languageCode: languageCode);
}

/// D-312: source saved-address cards group an Iranian local mobile as4/3/4.
/// Masked, international and other unsupported formats remain server text.
/// This is a display value only; callers retain the original model/wire value.
String formatIranianAddressPhone(String raw, {required String languageCode}) {
  final plain = normalizeDigits(raw).replaceAll(RegExp(r'[\s-]'), '');
  final display = RegExp(r'^09\d{9}$').hasMatch(plain)
      ? '${plain.substring(0, 4)} ${plain.substring(4, 7)} ${plain.substring(7)}'
      : raw;
  return localizedDigits(display, languageCode: languageCode);
}
