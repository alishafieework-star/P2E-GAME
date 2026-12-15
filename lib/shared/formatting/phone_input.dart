import 'package:flutter/services.dart';

import 'digits.dart';

/// Shows a phone number the way the owner defined it (D-503): digits are
/// grouped while the person types or pastes, in every language.
///
/// - country code written (`+98…`, `0098…` or `98…`): `+98 912 32 32 576`,
///   `98 912 32 32 576`
/// - national number: `0912 32 32 576`
///
/// Text that is not phone-like (an email, letters) is returned unchanged. Digits
/// are shown in the locale's numerals; the value sent to the server is always
/// normalized to ASCII by the identifier classifier.
String formatPhoneInput(String input, {String languageCode = 'en'}) {
  final ascii = normalizeDigits(input);
  if (!RegExp(r'^[+\d\s()\-‐-―]*$').hasMatch(ascii)) return input;
  final plus = ascii.trimLeft().startsWith('+');
  final digits = ascii.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) {
    return plus ? '+' : '';
  }
  String prefix = '';
  String rest = digits;
  var groups = const [3, 2, 2, 3];
  if (digits.startsWith('0098')) {
    prefix = '0098';
    rest = digits.substring(4);
  } else if (plus && !digits.startsWith('98')) {
    return localizedDigits('+$digits', languageCode: languageCode);
  } else if (plus || digits.startsWith('98')) {
    prefix = '${plus ? '+' : ''}98';
    rest = digits.substring(2);
  } else if (digits.startsWith('0')) {
    groups = const [4, 2, 2, 3];
  }
  final parts = <String>[if (prefix.isNotEmpty) prefix];
  var at = 0;
  for (var i = 0; i < groups.length && at < rest.length; i++) {
    final last = i == groups.length - 1;
    final end = last ? rest.length : (at + groups[i]).clamp(0, rest.length);
    parts.add(rest.substring(at, end));
    at = end;
  }
  return localizedDigits(parts.join(' '), languageCode: languageCode);
}

/// Formats [formatPhoneInput] while typing and keeps the caret next to the
/// same digit.
class PhoneInputFormatter extends TextInputFormatter {
  const PhoneInputFormatter({required this.languageCode});

  final String languageCode;

  static int _digitsBefore(String text, int offset) {
    var count = 0;
    final end = offset.clamp(0, text.length);
    for (final r in text.substring(0, end).runes) {
      final v = normalizeDigits(String.fromCharCode(r)).codeUnitAt(0);
      if (v >= 0x30 && v <= 0x39) count++;
    }
    return count;
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var next = newValue;
    // Backspace over a separator removes the digit before it. Only a single
    // deleted space qualifies, so a replaced or pasted value is kept as is.
    final cut = newValue.selection.baseOffset;
    if (newValue.selection.isCollapsed &&
        oldValue.text.length - newValue.text.length == 1 &&
        cut > 0 &&
        cut < oldValue.text.length &&
        oldValue.text[cut] == ' ' &&
        oldValue.text.substring(0, cut) + oldValue.text.substring(cut + 1) ==
            newValue.text) {
      final text = newValue.text;
      next = TextEditingValue(
        text: text.substring(0, cut - 1) + text.substring(cut),
        selection: TextSelection.collapsed(offset: cut - 1),
      );
    }
    final formatted = formatPhoneInput(next.text, languageCode: languageCode);
    if (formatted == next.text) return next;
    final wanted = _digitsBefore(next.text, next.selection.end);
    var offset = 0;
    var seen = 0;
    while (offset < formatted.length && seen < wanted) {
      final v = normalizeDigits(formatted[offset]).codeUnitAt(0);
      if (v >= 0x30 && v <= 0x39) seen++;
      offset++;
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
