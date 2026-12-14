import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/auth/src/presentation/password/password_rules.dart';

void main() {
  test('empty password is level 0', () {
    expect(PasswordRules.level(''), 0);
  });

  test('any non-empty password is at least Weak', () {
    expect(PasswordRules.level('abc'), 1);
  });

  test('Good needs all four rules and Strong also needs length', () {
    expect(PasswordRules.level('abcdefgh'), 1);
    expect(PasswordRules.level('abcdefg1'), 1);
    expect(PasswordRules.level('Abcdefg1'), 2);
    expect(PasswordRules.level('Pl@y123'), 2);
    expect(PasswordRules.level('Abcdef1!'), 3);
    expect(PasswordRules.level('Abcdefghi1!'), 3); // 11
    expect(PasswordRules.level('Abcdefghij1!'), 4); // 12
  });

  test('score and acceptable stay strict', () {
    expect(PasswordRules.score('abc'), 0);
    expect(PasswordRules.score('Abcdefg1'), 3);
    expect(PasswordRules.acceptable('Abcdefg1', 'Abcdefg1'), isFalse);
    expect(PasswordRules.acceptable('Abcdef1!', 'Abcdef1!'), isTrue);
    expect(PasswordRules.acceptable('Abcdef1!', 'Abcdef1?'), isFalse);
  });

  test('length counts characters: 8 to 128, at most 256 UTF-16 units', () {
    expect(PasswordRules.longEnough('Abcde1!'), isFalse); // 7
    expect(PasswordRules.longEnough('Abcdef1!'), isTrue); // 8
    expect(PasswordRules.longEnough('a' * 128), isTrue);
    expect(PasswordRules.longEnough('a' * 129), isFalse);
    // 128 emoji are 128 characters but 256 units: still allowed.
    expect(PasswordRules.longEnough('\u{1F600}' * 128), isTrue);
    expect(PasswordRules.longEnough('\u{1F600}' * 129), isFalse);
    // 8 emoji count as 8 characters, not 16.
    expect(PasswordRules.longEnough('\u{1F600}' * 7), isFalse);
    expect(PasswordRules.longEnough('\u{1F600}' * 8), isTrue);
  });

  test('a symbol is any character that is not a letter or a digit', () {
    expect(PasswordRules.hasSymbol('Abcdefg1!'), isTrue);
    expect(PasswordRules.hasSymbol('Abcdefg1 '), isTrue); // a space counts
    expect(PasswordRules.hasSymbol('\u{1F600}'), isTrue); // an emoji counts
    // A Persian letter is a letter, so it is not a symbol (backend rule).
    expect(PasswordRules.hasSymbol('Abcdefg1ب'), isFalse);
    expect(PasswordRules.hasSymbol('Abcdefg1'), isFalse);
  });

  test('a Persian or Arabic-Indic digit is a digit', () {
    expect(PasswordRules.hasNumber('Abcdefg۱'), isTrue);
    expect(PasswordRules.hasNumber('Abcdefg١'), isTrue);
    expect(PasswordRules.hasNumber('Abcdefgh'), isFalse);
  });

  test('mixed case means ASCII upper and lower case', () {
    expect(PasswordRules.hasMixedCase('abcDEF'), isTrue);
    expect(PasswordRules.hasMixedCase('abcdef'), isFalse);
    expect(PasswordRules.hasMixedCase('باب'), isFalse);
  });
}
