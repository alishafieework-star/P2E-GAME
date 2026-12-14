import 'package:p2e_design_system/design_system.dart' show AppLocaleProfile;

/// The shared digit normalizer (rule R9, D-498): Persian (U+06F0–06F9) and
/// Arabic-Indic (U+0660–0669) digits become ASCII; other text is unchanged.
/// Pure domain code keeps its own copies under D-055
/// (`auth/src/domain/identifier.dart`, `player_sms_code.dart`).
String normalizeDigits(String value) => String.fromCharCodes(
  value.runes.map((r) {
    if (r >= 0x06f0 && r <= 0x06f9) return r - 0x06f0 + 0x30;
    if (r >= 0x0660 && r <= 0x0669) return r - 0x0660 + 0x30;
    return r;
  }),
);

/// Display digits for [languageCode]'s locale profile (D-049).
String localizedDigits(String value, {required String languageCode}) =>
    AppLocaleProfile.forLanguage(languageCode).digits(normalizeDigits(value));
