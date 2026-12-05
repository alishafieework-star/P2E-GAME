import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/formatting/address.dart';

void main() {
  test('postal display groups source digits while the model keeps normalized values', () {
    expect(
      formatIranianPostalCode('1991945631', languageCode: 'en'),
      '19919-45631',
    );
    expect(
      formatIranianPostalCode('۱۹۹۱۹-۴۵۶۳۱', languageCode: 'en'),
      '19919-45631',
    );
    expect(
      formatIranianPostalCode('1991945631', languageCode: 'fa'),
      '۱۹۹۱۹-۴۵۶۳۱',
    );
    expect(formatIranianPostalCode('', languageCode: 'en'), isEmpty);
    expect(formatIranianPostalCode('123', languageCode: 'en'), '123');
    expect(
      formatIranianAddressPhone('09128279503', languageCode: 'en'),
      '0912 827 9503',
    );
    expect(
      formatIranianAddressPhone('۰۹۱۲-۸۲۷-۹۵۰۳', languageCode: 'en'),
      '0912 827 9503',
    );
    expect(
      formatIranianAddressPhone('09128279503', languageCode: 'fa'),
      '۰۹۱۲ ۸۲۷ ۹۵۰۳',
    );
    for (final raw in [
      '',
      '0912***9503',
      '+989128279503',
      '+1 202 555 0100',
      '02112345678',
      '123',
    ]) {
      expect(formatIranianAddressPhone(raw, languageCode: 'en'), raw);
    }
  });
}
