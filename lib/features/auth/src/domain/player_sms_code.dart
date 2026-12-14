import 'models.dart';

/// Player SMS OTP shape from the Users contract: one letter, a dash, five digits.
///
/// The dash is not stored. The field value is the letter plus the digits (`P50069`).
/// The data layer still prepends `codePrefix`, so verify sends the digits only.
abstract final class PlayerSmsCode {
  static const digitCount = 5;

  static final _prefix = RegExp(r'^[A-Za-z]-$');

  /// A complete code standing on its own. Letter, then five ASCII digits.
  static final _code = RegExp(
    r'(?:^|[^A-Za-z0-9])([A-Za-z])-([0-9]{5})(?![A-Za-z0-9])',
  );

  static bool isSegmented(OtpChallenge challenge) =>
      _prefix.hasMatch(challenge.codePrefix) &&
      challenge.codeLength == digitCount;

  static String letterOf(OtpChallenge challenge) =>
      challenge.codePrefix[0].toUpperCase();

  /// D-157: digits come from the number keyboard, but only away from the letter
  /// cell. On that cell (D-484: the letter selected, or the cursor just after
  /// it with digits following), or with no letter yet, the player needs the
  /// text keyboard to type it.
  static bool wantsNumberKeyboard(String field, int start, int end) {
    if (!RegExp(r'^[A-Za-z]').hasMatch(field)) return false;
    if (start == 0) return false;
    return !(start == end && start == 1 && field.length > 1);
  }

  /// One `P50069` when the message has exactly one distinct code. Otherwise null.
  static String? singleCode(String message) {
    final codes = _codes(_normalize(message));
    if (codes.length != 1) return null;
    return _compact(codes.single);
  }

  /// Field text for a parsed code that matches [challenge]. Null keeps the
  /// player's current value.
  static String? fieldFor(String parsed, OtpChallenge challenge) {
    if (!isSegmented(challenge)) return null;
    final compact = _asCompact(parsed);
    if (compact == null) return null;
    if (compact[0] != letterOf(challenge)) return null;
    return compact;
  }

  /// Typing and paste. Null means the text is ambiguous and must be left as it was.
  static String? edit(String raw, String prefixLetter) {
    final text = _normalize(raw);
    if (text.contains('-')) {
      final codes = _codes(text);
      if (codes.length > 1) return null;
      if (codes.length == 1) return _compact(codes.single);
    }
    if (RegExp(r'^[0-9]{5}$').hasMatch(text) && prefixLetter.length == 1) {
      return '$prefixLetter$text';
    }
    final letter = RegExp('[A-Za-z]').firstMatch(text)?.group(0)?.toUpperCase();
    final digits = text.replaceAll(RegExp('[^0-9]'), '');
    final taken = digits.length > digitCount
        ? digits.substring(0, digitCount)
        : digits;
    if (letter == null) return taken;
    return '$letter$taken';
  }

  static int digitsIn(String value) =>
      _normalize(value).replaceAll(RegExp('[^0-9]'), '').length;

  static bool letterMismatch(String value, OtpChallenge challenge) {
    if (!isSegmented(challenge)) return false;
    final letter = RegExp('[A-Za-z]').firstMatch(_normalize(value))?.group(0);
    if (letter == null) return false;
    return letter.toUpperCase() != letterOf(challenge);
  }

  /// Digits for the data layer, which adds [OtpChallenge.codePrefix] itself.
  /// Only ASCII digits of the exact length are returned (Persian and
  /// Arabic-Indic digits are normalized). A malformed code burns a server
  /// attempt, so anything else is null and is never sent (D-461).
  static String? wireDigits(String value, OtpChallenge challenge) {
    if (!isSegmented(challenge)) {
      final text = _normalize(value).trim();
      if (text.length != challenge.codeLength) return null;
      // The real contract is `codePrefix` plus digits. A challenge without a
      // prefix exists only in the development fake, whose code is alphanumeric.
      if (challenge.codePrefix.isEmpty) return text;
      return RegExp(r'^[0-9]+$').hasMatch(text) ? text : null;
    }
    if (letterMismatch(value, challenge)) return null;
    final digits = _normalize(value).replaceAll(RegExp('[^0-9]'), '');
    if (digits.length != challenge.codeLength) return null;
    return digits;
  }

  static String _normalize(String value) => String.fromCharCodes(
    value.runes.map((rune) {
      if (rune >= 0x06f0 && rune <= 0x06f9) return rune - 0x06f0 + 0x30;
      if (rune >= 0x0660 && rune <= 0x0669) return rune - 0x0660 + 0x30;
      return rune;
    }),
  );

  static Set<String> _codes(String text) {
    final found = <String>{};
    for (final match in _code.allMatches(text)) {
      final letter = match.group(1)!.toUpperCase();
      found.add('$letter-${match.group(2)}');
    }
    return found;
  }

  static String _compact(String dashed) => '${dashed[0]}${dashed.substring(2)}';

  static String? _asCompact(String parsed) {
    final text = _normalize(parsed);
    if (RegExp(r'^[A-Za-z][0-9]{5}$').hasMatch(text)) {
      return '${text[0].toUpperCase()}${text.substring(1)}';
    }
    final codes = _codes(text);
    if (codes.length != 1) return null;
    return _compact(codes.single);
  }
}
