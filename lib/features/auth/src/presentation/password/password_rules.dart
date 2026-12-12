import 'dart:math' as math;

/// Rules shown on Create / Set a New Password. Figma 18707:15598.
///
/// D-461: the backend rule is the authority (`PlayerPasswordPolicy.Evaluate`):
/// 8 to 128 Unicode characters, ASCII upper and lower case, a digit, and a
/// symbol, which is any character that is not a letter or a digit (a Persian
/// letter is a letter, so it is not a symbol). The server also refuses common
/// passwords; that answer arrives as `PASSWORD_RULE`.
abstract final class PasswordRules {
  static const minLength = 8;
  static const maxLength = 128;

  /// The backend refuses a password longer than 256 UTF-16 units before it
  /// counts characters.
  static const maxUnits = 256;

  static final _digit = RegExp(r'\p{Nd}', unicode: true);
  static final _letter = RegExp(r'\p{L}', unicode: true);

  static bool longEnough(String value) {
    if (value.length > maxUnits) return false;
    final count = value.runes.length;
    return count >= minLength && count <= maxLength;
  }

  /// Any decimal digit, Persian and Arabic-Indic included.
  static bool hasNumber(String value) => _digit.hasMatch(value);

  static bool hasMixedCase(String value) =>
      RegExp('[a-z]').hasMatch(value) && RegExp('[A-Z]').hasMatch(value);

  /// A symbol is any character that is neither a letter nor a digit.
  static bool hasSymbol(String value) => value.runes
      .map(String.fromCharCode)
      .any((c) => !_letter.hasMatch(c) && !_digit.hasMatch(c));

  static int score(String value) => [
    longEnough(value),
    hasNumber(value),
    hasMixedCase(value),
    hasSymbol(value),
  ].where((met) => met).length;

  /// Meter level (HTML prototype): empty is 0, any non-empty password is at
  /// least 1 (Weak).
  static int level(String value) =>
      value.isEmpty ? 0 : math.max(1, score(value));

  static bool acceptable(String value, String confirm) =>
      value.isNotEmpty && value == confirm && score(value) == 4;
}
