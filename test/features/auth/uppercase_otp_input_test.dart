import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/auth/src/presentation/otp/player_otp_input.dart';

void main() {
  const playerFormatter = PlayerOtpInputFormatter('P');
  test(
    'segmented real entry preserves selection and composing while editing',
    () {
      for (final edit in [
        const TextEditingValue(
          text: 'p12345',
          selection: TextSelection(baseOffset: 1, extentOffset: 3),
          composing: TextRange(start: 0, end: 1),
        ),
        const TextEditingValue(
          text: 'p1345',
          selection: TextSelection.collapsed(offset: 2),
        ),
        const TextEditingValue(
          text: 'p19345',
          selection: TextSelection.collapsed(offset: 3),
        ),
      ]) {
        final result = playerFormatter.formatEditUpdate(
          const TextEditingValue(text: 'P12345'),
          edit,
        );
        expect(result.text, edit.text.toUpperCase());
        expect(result.selection, edit.selection);
        expect(result.composing, edit.composing);
      }
    },
  );
  test('segmented paste retains prefix and five-digit wire shape', () {
    for (final input in ['p12345', 'P12345', 'p-12345', '12345']) {
      final result = playerFormatter.formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(
          text: input,
          selection: TextSelection.collapsed(offset: input.length),
        ),
      );
      expect(result.text, 'P12345');
    }
  });
  const formatter = UppercaseOtpInputFormatter();
  test('mixed digits normalize without changing selection or composition', () {
    const incoming = TextEditingValue(
      text: 'p۱2٣۴5',
      selection: TextSelection(baseOffset: 1, extentOffset: 4),
      composing: TextRange(start: 1, end: 4),
    );
    expect(
      formatter.formatEditUpdate(TextEditingValue.empty, incoming),
      incoming.copyWith(text: 'P12345'),
    );
  });
  test(
    'manual, paste and autofill edits uppercase without moving selection',
    () {
      for (final code in ['p', 'p12345', 'P12345', 'a12b34']) {
        final incoming = TextEditingValue(
          text: code,
          selection: TextSelection.collapsed(offset: code.length),
        );
        final result = formatter.formatEditUpdate(
          TextEditingValue.empty,
          incoming,
        );
        expect(result.text, code.toUpperCase());
        expect(result.selection, incoming.selection);
      }
    },
  );
  test(
    'deleting or replacing in the middle keeps the cursor and composing range',
    () {
      const before = TextEditingValue(text: 'P12345');
      const incoming = TextEditingValue(
        text: 'p2345',
        selection: TextSelection.collapsed(offset: 1),
        composing: TextRange(start: 0, end: 1),
      );
      final result = formatter.formatEditUpdate(before, incoming);
      expect(result.text, 'P2345');
      expect(result.selection, incoming.selection);
      expect(result.composing, incoming.composing);
      expect(
        formatter.formatEditUpdate(before, TextEditingValue.empty).text,
        isEmpty,
      );
    },
  );
}
