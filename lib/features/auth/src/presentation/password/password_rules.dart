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

  /// From this length a password that meets all four rules reads Strong.
  static const strongLength = 12;

  /// Meter level (D-483): 0 empty, 1 Weak (up to two rules), 2 Fair (three),
  /// 3 Good (all four, so it can be created), 4 Strong (all four and at least
  /// [strongLength] characters).
  static int level(String value) {
    if (value.isEmpty) return 0;
    final met = score(value);
    if (met < 4) return met == 3 ? 2 : 1;
    return value.runes.length >= strongLength ? 4 : 3;
  }

  static bool acceptable(String value, String confirm) =>
      value.isNotEmpty && value == confirm && score(value) == 4;
}
