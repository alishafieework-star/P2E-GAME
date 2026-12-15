import '../../../../shared/formatting/phone_input.dart';

/// D-503: a phone is grouped and shown in the locale numerals; any other
/// contact (an email) is shown exactly as the server sent it. One owner for
/// the Account Menu identity card and the Switch Account rows.
String accountContactText(
  String? value, {
  required String languageCode,
  required String unknown,
}) {
  final text = value?.trim();
  if (text == null || text.isEmpty) return unknown;
  return formatPhoneInput(text, languageCode: languageCode);
}
