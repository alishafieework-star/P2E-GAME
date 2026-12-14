import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/auth/auth.dart';

void main() {
  test('the letter cell keeps the text keyboard for a correction', () {
    bool number(String field, int start, [int? end]) =>
        PlayerSmsCode.wantsNumberKeyboard(field, start, end ?? start);
    expect(number('', 0), isFalse);
    expect(number('P', 1), isTrue);
    expect(number('P10034', 6), isTrue);
    expect(number('P10034', 0), isFalse);
    expect(number('P10034', 0, 1), isFalse); // the letter cell, tapped
    expect(number('P10034', 1), isFalse); // cursor after the letter
    expect(number('P10034', 1, 2), isTrue); // the first digit, tapped
    expect(number('10034', 5), isFalse);
  });

  const sample = 'سلام، کد شما P-50069 است. اعتبار ۱۰ دقیقه. لغو=11';

  OtpChallenge challenge({String prefix = 'P-', int digits = 5}) =>
      OtpChallenge(
        challengeId: 'ch',
        codeLength: digits,
        codePrefix: prefix,
        resendAfter: Duration.zero,
        expiresAt: DateTime.utc(2026, 11, 10),
        maskedDestination: '09',
      );

  test('parser keeps one standalone five-digit code', () {
    expect(PlayerSmsCode.singleCode(sample), 'P50069');
    expect(PlayerSmsCode.singleCode('code\n\np-50069\n'), 'P50069');
    expect(PlayerSmsCode.singleCode('A-00007'), 'A00007');
    expect(PlayerSmsCode.singleCode('no code here 12345'), isNull);
    expect(PlayerSmsCode.singleCode('P-5006'), isNull);
    expect(PlayerSmsCode.singleCode('P-500690'), isNull);
    expect(PlayerSmsCode.singleCode('AP-50069'), isNull);
    expect(PlayerSmsCode.singleCode('P-50069 and P-11111'), isNull);
  });

  test('a mismatched or ambiguous code does not replace the field', () {
    final active = challenge();
    expect(PlayerSmsCode.fieldFor('P50069', active), 'P50069');
    expect(PlayerSmsCode.fieldFor('A00007', active), isNull);
    expect(PlayerSmsCode.fieldFor('P50069', challenge(prefix: 'Q-')), isNull);
  });

  test('editing uppercases the letter and keeps five digits', () {
    expect(PlayerSmsCode.edit('p', 'P'), 'P');
    expect(PlayerSmsCode.edit('P5006', 'P'), 'P5006');
    expect(PlayerSmsCode.edit('۵۰۰۶۹', 'P'), 'P50069');
    expect(PlayerSmsCode.edit('P-50069', 'P'), 'P50069');
    expect(PlayerSmsCode.edit('P-50069 Q-11111', 'P'), isNull);
    expect(PlayerSmsCode.wireDigits('P50069', challenge()), '50069');
    expect(PlayerSmsCode.wireDigits('Q50069', challenge()), isNull);
    expect(PlayerSmsCode.wireDigits('P5006', challenge()), isNull);
  });

  test('a prefix whose digit count is not five stays unsegmented', () {
    expect(PlayerSmsCode.isSegmented(challenge(digits: 4)), isFalse);
    final email = challenge(prefix: 'GAME-', digits: 8);
    expect(PlayerSmsCode.isSegmented(email), isFalse);
    expect(PlayerSmsCode.wireDigits('12345678', email), '12345678');
  });

  test('an unsegmented real code sends only exact ASCII digits (D-461)', () {
    final other = challenge(prefix: 'GAME-', digits: 8);
    // Persian and Arabic-Indic digits are normalized; outer spaces trimmed.
    expect(PlayerSmsCode.wireDigits(' ۱۲۳۴۵۶۷۸ ', other), '12345678');
    expect(PlayerSmsCode.wireDigits('٠١٢٣٤٥٦٧', other), '01234567');
    // Anything else would burn a server attempt, so it is never produced.
    expect(PlayerSmsCode.wireDigits('GAME-12345678', other), isNull);
    expect(PlayerSmsCode.wireDigits('1234567a', other), isNull);
    expect(PlayerSmsCode.wireDigits('1234567', other), isNull);
    expect(PlayerSmsCode.wireDigits('123456789', other), isNull);
    expect(PlayerSmsCode.wireDigits('1234 5678', other), isNull);
    // A challenge without a prefix is the development fake: alphanumeric.
    final fake = challenge(prefix: '', digits: 6);
    expect(PlayerSmsCode.wireDigits('A1B2C3', fake), 'A1B2C3');
  });

  test('the segmented shape still needs the exact digit count', () {
    final active = challenge();
    expect(PlayerSmsCode.wireDigits('P50069', active), '50069');
    expect(PlayerSmsCode.wireDigits('P5006', active), isNull);
    expect(PlayerSmsCode.wireDigits('Q50069', active), isNull);
  });
}
