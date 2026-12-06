import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/formatting/solar_birth_date.dart';

void main() {
  test('source birth date converts as a civil day, with leading zeroes', () {
    final day = DateTime.utc(1995, 9, 12);
    expect(formatSolarBirthDate(day), '1374/06/21');
    expect(solarBirthDateToWire(solarBirthDate(day)), day);
    expect(formatSolarBirthDate(DateTime(1995, 9, 12, 23, 59)), '1374/06/21');
  });
  test('Nowruz and leap Esfand round-trip without timezone changes', () {
    for (final year in [1399, 1400, 1403, 1404]) {
      for (final month in [1, 12]) {
        final date = SolarBirthDate(year, month);
        for (final day in [1, date.monthLength]) {
          final value = SolarBirthDate(year, month, day);
          final roundTrip = solarBirthDate(solarBirthDateToWire(value));
          expect(
            [roundTrip.year, roundTrip.month, roundTrip.day],
            [year, month, day],
          );
        }
      }
    }
    expect(formatSolarBirthDate(DateTime.utc(2024, 3, 20)), '1403/01/01');
  });
  test('changing month or leap year clamps only an impossible day', () {
    final range = SolarBirthDateRange(
      minimum: DateTime.utc(1900),
      maximum: DateTime.utc(2026),
    );
    expect(range.select(SolarBirthDate(1403, 6, 31), month: 7).day, 30);
    final changed = range.select(SolarBirthDate(1399, 12, 30), year: 1400);
    expect([changed.year, changed.month, changed.day], [1400, 12, 29]);
  });
  test('partial server bounds determine all available wheel values', () {
    final range = SolarBirthDateRange(
      minimum: solarBirthDateToWire(SolarBirthDate(1400, 6, 21)),
      maximum: solarBirthDateToWire(SolarBirthDate(1401, 2, 4)),
    );
    expect(range.years, [1400, 1401]);
    expect(range.months(1400), [6, 7, 8, 9, 10, 11, 12]);
    expect(range.months(1401), [1, 2]);
    expect(range.days(1400, 6), List.generate(11, (i) => i + 21));
    expect(range.days(1401, 2), [1, 2, 3, 4]);
    expect(range.clamp(SolarBirthDate(1399)).day, 21);
    expect(range.clamp(SolarBirthDate(1402)).day, 4);
    expect(
      () => SolarBirthDateRange(
        minimum: DateTime.utc(2026),
        maximum: DateTime.utc(2025),
      ),
      throwsFormatException,
    );
  });
}
