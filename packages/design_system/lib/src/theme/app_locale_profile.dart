import 'package:flutter/widgets.dart';

/// Writing system of a language. It selects the font set (D-207, D-497).
enum AppScript { latin, arabic }

/// Digit glyphs shown to the user. Wire values are always ASCII (D-049).
enum AppNumerals { latin, persian }

/// Calendar used for display only; raw server timestamps never change (D-208).
enum AppCalendar { gregorian, solarHijri }

/// Everything that differs per language, resolved once from the locale
/// (rule R2, `docs/RTL/01-rulebook.md`). Widgets and formatters read this
/// profile instead of comparing language codes, so a new language is one new
/// profile plus one ARB file.
@immutable
final class AppLocaleProfile {
  const AppLocaleProfile._({
    required this.languageCode,
    required this.direction,
    required this.script,
    required this.numerals,
    required this.groupSeparator,
    required this.decimalSeparator,
    required this.calendar,
    required this.firstDayOfWeek,
    this.narrowWeekdays,
  });

  static const english = AppLocaleProfile._(
    languageCode: 'en',
    direction: TextDirection.ltr,
    script: AppScript.latin,
    numerals: AppNumerals.latin,
    groupSeparator: ',',
    decimalSeparator: '.',
    calendar: AppCalendar.gregorian,
    firstDayOfWeek: DateTime.monday,
  );

  /// Figma RTL rules `21039:158683`: thousands `٬`; ratings and statistics
  /// keep `.` (D-497 C4); the week starts on Saturday.
  static const persian = AppLocaleProfile._(
    languageCode: 'fa',
    direction: TextDirection.rtl,
    script: AppScript.arabic,
    numerals: AppNumerals.persian,
    groupSeparator: '٬',
    decimalSeparator: '.',
    calendar: AppCalendar.solarHijri,
    firstDayOfWeek: DateTime.saturday,
    // Figma RTL rules `21039:158683`: ش ی د س چ پ ج.
    narrowWeekdays: ['د', 'س', 'چ', 'پ', 'ج', 'ش', 'ی'],
  );

  static const _byLanguage = {'en': english, 'fa': persian};

  /// Unknown languages fall back to English, matching gen-l10n resolution.
  static AppLocaleProfile forLanguage(String? languageCode) =>
      _byLanguage[languageCode] ?? english;

  static AppLocaleProfile of(BuildContext context) =>
      forLanguage(Localizations.maybeLocaleOf(context)?.languageCode);

  final String languageCode;
  final TextDirection direction;
  final AppScript script;
  final AppNumerals numerals;
  final String groupSeparator;
  final String decimalSeparator;
  final AppCalendar calendar;

  /// [DateTime.monday] … [DateTime.sunday].
  final int firstDayOfWeek;

  /// One-letter weekday labels in [DateTime.weekday] order (Monday first),
  /// or null to use the platform's short names.
  final List<String>? narrowWeekdays;

  bool get usesArabicScript => script == AppScript.arabic;

  /// Replaces ASCII digits with this language's digit glyphs. Other characters
  /// are kept, so callers can convert an already formatted string.
  String digits(String ascii) => switch (numerals) {
    AppNumerals.latin => ascii,
    AppNumerals.persian => String.fromCharCodes(
      ascii.runes.map((r) => r >= 0x30 && r <= 0x39 ? r - 0x30 + 0x06f0 : r),
    ),
  };
}
