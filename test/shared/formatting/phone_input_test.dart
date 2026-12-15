import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/formatting/phone_input.dart';

void main() {
  group('formatPhoneInput (D-503)', () {
    test('national number', () {
      expect(formatPhoneInput('09123232576'), '0912 32 32 576');
      expect(formatPhoneInput('0912'), '0912');
      expect(formatPhoneInput('09123'), '0912 3');
    });
    test('country code with and without plus', () {
      expect(formatPhoneInput('+989123232576'), '+98 912 32 32 576');
      expect(formatPhoneInput('989123232576'), '98 912 32 32 576');
      expect(formatPhoneInput('+98'), '+98');
    });
    test('pasted text with spaces is regrouped', () {
      expect(formatPhoneInput('+98 912 827 9503'), '+98 912 82 79 503');
      expect(formatPhoneInput('0912-827-9503'), '0912 82 79 503');
    });
    test('Persian digits are shown in fa and ASCII stays in en', () {
      expect(
        formatPhoneInput('۰۹۱۲۳۲۳۲۵۷۶', languageCode: 'fa'),
        '۰۹۱۲ ۳۲ ۳۲ ۵۷۶',
      );
      expect(formatPhoneInput('۰۹۱۲۳۲', languageCode: 'en'), '0912 32');
    });
    test('emails and letters are untouched', () {
      expect(formatPhoneInput('ali@mail.com'), 'ali@mail.com');
      expect(formatPhoneInput('ali'), 'ali');
      expect(formatPhoneInput(''), '');
    });
  });

  group('PhoneInputFormatter', () {
    const formatter = PhoneInputFormatter(languageCode: 'en');
    TextEditingValue type(String old, String next) =>
        formatter.formatEditUpdate(
          TextEditingValue(
            text: old,
            selection: TextSelection.collapsed(offset: old.length),
          ),
          TextEditingValue(
            text: next,
            selection: TextSelection.collapsed(offset: next.length),
          ),
        );
    test('groups while typing and keeps the caret at the end', () {
      final v = type('0912 3', '0912 32');
      expect(v.text, '0912 32');
      final w = type('0912 32', '0912 323');
      expect(w.text, '0912 32 3');
      expect(w.selection.baseOffset, w.text.length);
    });
    test('backspace over a separator removes the digit before it', () {
      final v = formatter.formatEditUpdate(
        const TextEditingValue(
          text: '0912 3',
          selection: TextSelection.collapsed(offset: 5),
        ),
        const TextEditingValue(
          text: '09123',
          selection: TextSelection.collapsed(offset: 4),
        ),
      );
      expect(v.text, '0913');
    });
    test('a whole replaced value is regrouped, not shortened', () {
      expect(type('0912 34 56 789', '09123456789').text, '0912 34 56 789');
    });
  });
}
