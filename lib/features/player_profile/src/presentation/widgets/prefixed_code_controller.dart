import 'package:flutter/widgets.dart';

/// Account codes carry a server prefix in the first cell (for example
/// `P46883`). A collapsed caret never sits in front of that prefix, so a tap on
/// the prefix cell edits the first digit, as the former Settings OTP did.
class PrefixedCodeController extends TextEditingController {
  @override
  set value(TextEditingValue next) {
    final selection = next.selection;
    super.value =
        next.text.isNotEmpty &&
            selection.isValid &&
            selection.isCollapsed &&
            selection.extentOffset < 1
        ? next.copyWith(selection: const TextSelection.collapsed(offset: 1))
        : next;
  }
}
