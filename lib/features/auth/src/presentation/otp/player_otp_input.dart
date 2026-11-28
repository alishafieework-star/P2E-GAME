import 'package:flutter/services.dart';
import 'package:mygame_p2e/shared/formatting/digits.dart';

import 'package:mygame_p2e/core/diagnostics/agent_debug_log.dart';

import '../../domain/player_sms_code.dart';

/// Case-independent OTP entry, including paste and native autofill edits.
final class UppercaseOtpInputFormatter extends TextInputFormatter {
  const UppercaseOtpInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(
    text: normalizeDigits(newValue.text)
        .replaceAllMapped(RegExp('[a-z]'), (match) => match[0]!.toUpperCase()),
  );
}

/// Keeps a player SMS code as one letter plus up to five ASCII digits.
final class PlayerOtpInputFormatter extends TextInputFormatter {
  const PlayerOtpInputFormatter(this.prefixLetter);
  final String prefixLetter;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final next = PlayerSmsCode.edit(newValue.text, prefixLetter);
    // #region agent log
    agentDebugLog(
      location: 'player_otp_input.dart:formatEditUpdate',
      message: 'otp edit',
      hypothesisId: 'H5',
      data: {
        'oldLen': oldValue.text.length,
        'incomingLen': newValue.text.length,
        'nextLen': next?.length,
        'keptOld': next == null,
        'prefixSupplied': prefixLetter.length == 1,
      },
    );
    // #endregion
    if (next == null) return oldValue;
    // Case and digit normalization do not change offsets. Preserve native
    // selection/composition during ordinary typing, replacement and deletion.
    if (next.length == newValue.text.length) {
      return newValue.copyWith(text: next);
    }
    return TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
  }
}
