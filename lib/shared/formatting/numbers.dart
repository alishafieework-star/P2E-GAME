import 'package:intl/intl.dart' show NumberFormat;

import 'package:p2e_design_system/design_system.dart' show AppLocaleProfile;

import 'digits.dart';

/// Grouping in English digits; reused, because per-call intl allocation is
/// pure waste on every badge and row build.
final NumberFormat _grouped = NumberFormat.decimalPattern('en');
final NumberFormat _compact = NumberFormat.compact(locale: 'en')
  ..maximumFractionDigits = 1;

/// Display-only grouped integer in the locale's digits and separator.
String formatCount(int value, {required String languageCode}) =>
    localizedDigits(
      _group(_grouped.format(value), languageCode),
      languageCode: languageCode,
    );

/// Compact display count for dense badges, with the caller's digits.
String formatCompactCount(int value, {required String languageCode}) =>
    localizedDigits(
      _compact.format(value).replaceAll('.', _decimal(languageCode)),
      languageCode: languageCode,
    );

/// An earned amount, shown with a leading plus sign.
String formatGain(int value, {required String languageCode}) =>
    '+${formatCount(value, languageCode: languageCode)}';

/// One decimal place, with the locale's decimal separator.
String formatRating(double value, {required String languageCode}) =>
    localizedDigits(
      value.toStringAsFixed(1).replaceAll('.', _decimal(languageCode)),
      languageCode: languageCode,
    );

/// A zero-padded two-digit clock value.
String formatTwoDigits(int value, {required String languageCode}) =>
    localizedDigits(
      value.toString().padLeft(2, '0'),
      languageCode: languageCode,
    );

/// Thousands separator of the locale profile (`٬` in Persian).
String _group(String ascii, String languageCode) => ascii.replaceAll(
  ',',
  AppLocaleProfile.forLanguage(languageCode).groupSeparator,
);

/// Decimal mark of the locale profile; `.` in every language today (D-497).
String _decimal(String languageCode) =>
    AppLocaleProfile.forLanguage(languageCode).decimalSeparator;

/// Public grouping for other formatters in this folder.
String groupThousands(int value, {required String languageCode}) =>
    _group(_grouped.format(value), languageCode);
