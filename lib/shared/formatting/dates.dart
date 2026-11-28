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

/// Gregorian medium date in the source English shape. Persian keeps that
/// calendar and uses Persian digits (D-049). A Jalali calendar is out of scope.
String formatMediumDate(DateTime date, {required String languageCode}) {
  final formatted = '${_months[date.month - 1]} ${date.day}, ${date.year}';
  return localizedDigits(formatted, languageCode: languageCode);
}

/// Receipt snapshot timestamp in the source paper's day/month/year form.
/// The repository supplies the timestamp; formatting never substitutes today.
String formatReceiptDate(DateTime date, {required String languageCode}) {
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return localizedDigits(
    '${date.day} ${_months[date.month - 1]} ${date.year} • $hour:$minute',
    languageCode: languageCode,
  );
}
