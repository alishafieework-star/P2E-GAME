import 'package:p2e_design_system/design_system.dart'
    show AppCalendar, AppLocaleProfile;
import 'package:intl/intl.dart' show DateFormat;
import 'package:shamsi_date/shamsi_date.dart';

import 'digits.dart';

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Medium date of the locale profile: Gregorian `Dec 14, 2026` in English,
/// Solar Hijri `۲۳ آذر ۱۴۰۵` (day, month, year) in Persian (D-208, R10).
/// Display only: the raw server value is never changed.
String formatMediumDate(DateTime date, {required String languageCode}) {
  if (_solar(languageCode)) {
    final day = Gregorian.fromDateTime(date).toJalali();
    return localizedDigits(
      '${day.day} ${_solarMonths[day.month - 1]} ${day.year}',
      languageCode: languageCode,
    );
  }
  final formatted = '${_months[date.month - 1]} ${date.day}, ${date.year}';
  return localizedDigits(formatted, languageCode: languageCode);
}

/// Receipt snapshot timestamp in the source paper's day/month/year form.
/// The repository supplies the timestamp; formatting never substitutes today.
String formatReceiptDate(DateTime date, {required String languageCode}) {
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  if (_solar(languageCode)) {
    final day = Gregorian.fromDateTime(date).toJalali();
    return localizedDigits(
      '${day.day} ${_solarMonths[day.month - 1]} ${day.year} • $hour:$minute',
      languageCode: languageCode,
    );
  }
  return localizedDigits(
    '${date.day} ${_months[date.month - 1]} ${date.year} • $hour:$minute',
    languageCode: languageCode,
  );
}

/// Day of the month in the locale's calendar, with the locale's digits (D-208).
String formatDayOfMonth(DateTime date, {required String languageCode}) {
  final day = _solar(languageCode)
      ? Gregorian.fromDateTime(date).toJalali().day
      : date.day;
  return localizedDigits('$day', languageCode: languageCode);
}

/// Short weekday label: the profile's letters where it defines them, else the
/// two first letters of the platform's short name (Home streak, Figma).
String formatWeekdayLabel(DateTime date, {required String languageCode}) {
  final narrow = AppLocaleProfile.forLanguage(languageCode).narrowWeekdays;
  if (narrow != null) return narrow[date.weekday - 1];
  final short = DateFormat.E(languageCode).format(date);
  return short.length > 2 ? short.substring(0, 2) : short;
}

bool _solar(String languageCode) =>
    AppLocaleProfile.forLanguage(languageCode).calendar ==
    AppCalendar.solarHijri;

const _solarMonths = [
  'فروردین',
  'اردیبهشت',
  'خرداد',
  'تیر',
  'مرداد',
  'شهریور',
  'مهر',
  'آبان',
  'آذر',
  'دی',
  'بهمن',
  'اسفند',
];
