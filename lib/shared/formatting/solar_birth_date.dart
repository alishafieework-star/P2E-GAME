import 'package:shamsi_date/shamsi_date.dart';

typedef SolarBirthDate = Jalali;

/// D-324: date-only calendar conversion. No current-time/default/age policy and
/// no timezone conversion: the backend's Gregorian civil day is authoritative.
Jalali solarBirthDate(DateTime day) =>
    Gregorian(day.year, day.month, day.day).toJalali();

DateTime solarBirthDateToWire(Jalali day) {
  final value = day.toGregorian();
  return DateTime.utc(value.year, value.month, value.day);
}

String formatSolarBirthDate(DateTime day) {
  final value = solarBirthDate(day);
  return '${value.year.toString().padLeft(4, '0')}/${value.month.toString().padLeft(2, '0')}/${value.day.toString().padLeft(2, '0')}';
}

/// Server-supplied civil-date bounds; changing month/year clamps only an
/// impossible day (31→30 or non-leap Esfand29), then clamps to the server range.
final class SolarBirthDateRange {
  SolarBirthDateRange({required DateTime minimum, required DateTime maximum})
    : minimum = DateTime.utc(minimum.year, minimum.month, minimum.day),
      maximum = DateTime.utc(maximum.year, maximum.month, maximum.day) {
    if (this.minimum.isAfter(this.maximum)) {
      throw const FormatException('Invalid birth-date bounds');
    }
    solarBirthDate(this.minimum);
    solarBirthDate(this.maximum);
  }
  final DateTime minimum, maximum;
  Jalali clamp(Jalali day) {
    final civil = solarBirthDateToWire(day);
    return solarBirthDate(
      civil.isBefore(minimum)
          ? minimum
          : civil.isAfter(maximum)
          ? maximum
          : civil,
    );
  }

  Jalali select(Jalali current, {int? year, int? month, int? day}) {
    final targetYear = year ?? current.year,
        targetMonth = month ?? current.month;
    final length = Jalali(targetYear, targetMonth).monthLength;
    return clamp(
      Jalali(targetYear, targetMonth, (day ?? current.day).clamp(1, length)),
    );
  }

  List<int> get years => [
    for (
      var year = solarBirthDate(minimum).year;
      year <= solarBirthDate(maximum).year;
      year++
    )
      year,
  ];
  List<int> months(int year) => [
    for (var month = 1; month <= 12; month++)
      if (!solarBirthDateToWire(
            Jalali(year, month, Jalali(year, month).monthLength),
          ).isBefore(minimum) &&
          !solarBirthDateToWire(Jalali(year, month)).isAfter(maximum))
        month,
  ];
  List<int> days(int year, int month) => [
    for (var day = 1; day <= Jalali(year, month).monthLength; day++)
      if (!solarBirthDateToWire(Jalali(year, month, day)).isBefore(minimum) &&
          !solarBirthDateToWire(Jalali(year, month, day)).isAfter(maximum))
        day,
  ];
}
