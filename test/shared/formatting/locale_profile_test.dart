import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mygame_p2e/shared/formatting/dates.dart';
import 'package:mygame_p2e/shared/formatting/digits.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/formatting/rewards.dart';
import 'package:p2e_design_system/design_system.dart';

/// Rules R2, R9, R10 (`docs/RTL/01-rulebook.md`), D-497, D-498.
void main() {
  test('profiles resolve per language and fall back to English', () {
    expect(AppLocaleProfile.forLanguage('fa').direction, TextDirection.rtl);
    expect(AppLocaleProfile.forLanguage('fa').usesArabicScript, isTrue);
    expect(AppLocaleProfile.forLanguage('en').usesArabicScript, isFalse);
    expect(AppLocaleProfile.forLanguage('de'), AppLocaleProfile.english);
    expect(AppLocaleProfile.forLanguage(null), AppLocaleProfile.english);
    expect(AppLocaleProfile.persian.firstDayOfWeek, DateTime.saturday);
  });

  test('input digits normalize to ASCII from Persian and Arabic-Indic', () {
    expect(normalizeDigits('P-۱۲۳٤٥'), 'P-12345');
    expect(normalizeDigits('٠٩١٢'), '0912');
  });

  test('display numbers follow the profile', () {
    expect(formatCount(12450, languageCode: 'fa'), '۱۲٬۴۵۰');
    expect(formatCount(12450, languageCode: 'en'), '12,450');
    // D-497 C4: ratings keep a dot in Persian.
    expect(formatRating(4.4, languageCode: 'fa'), '۴.۴');
    expect(formatRating(4.4, languageCode: 'en'), '4.4');
    expect(formatWelcomeBonus(3500, languageCode: 'fa'), '+۳٬۵۰۰');
    expect(formatWelcomeBonus(3500, languageCode: 'en'), '+3,500');
  });

  test('dates use Solar Hijri in Persian and keep Gregorian in English', () {
    final day = DateTime.utc(2026, 12, 14, 9, 5);
    expect(formatMediumDate(day, languageCode: 'fa'), '۲۳ آذر ۱۴۰۵');
    expect(formatMediumDate(day, languageCode: 'en'), 'Dec 14, 2026');
    expect(formatReceiptDate(day, languageCode: 'fa'), '۲۳ آذر ۱۴۰۵ • ۰۹:۰۵');
  });

  test(
    'streak weekdays and day numbers follow the profile (Figma Home)',
    () async {
      await initializeDateFormatting('en');
      // 2026-12-14 is a Monday; 23 Azar 1405 in Solar Hijri.
      final monday = DateTime.utc(2026, 12, 14);
      expect(formatWeekdayLabel(monday, languageCode: 'fa'), 'د');
      expect(
        [
          for (var i = 5; i <= 11; i++)
            formatWeekdayLabel(DateTime.utc(2026, 12, i), languageCode: 'fa'),
        ],
        ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'],
      );
      expect(formatWeekdayLabel(monday, languageCode: 'en'), 'Mo');
      expect(formatDayOfMonth(monday, languageCode: 'fa'), '۲۳');
      expect(formatDayOfMonth(monday, languageCode: 'en'), '14');
    },
  );
}
