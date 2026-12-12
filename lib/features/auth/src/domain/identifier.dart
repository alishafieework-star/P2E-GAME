sealed class SignInIdentifier {
  const SignInIdentifier();
}

final class Phone extends SignInIdentifier {
  const Phone._(this.e164);
  final String e164;
}

final class Email extends SignInIdentifier {
  const Email._(this.normalized);
  final String normalized;
}

enum InvalidIdentifierReason { phone, email }

final class Invalid extends SignInIdentifier {
  const Invalid(this.reason);
  final InvalidIdentifierReason reason;
}

final class Empty extends SignInIdentifier {
  const Empty();
}

/// Business normalization stays in this pure domain boundary; raw editing text
/// is never modified. No shared/Flutter formatting dependency enters domain.
abstract final class IdentifierClassifier {
  static SignInIdentifier classify(String raw) {
    final text = String.fromCharCodes(
      raw.trim().runes.map(
        (r) => r >= 0x06f0 && r <= 0x06f9
            ? r - 0x06f0 + 0x30
            : r >= 0x0660 && r <= 0x0669
            ? r - 0x0660 + 0x30
            : r,
      ),
    );
    if (text.isEmpty) return const Empty();
    if (text.contains('@')) {
      final parts = text.split('@');
      if (parts.length != 2 ||
          parts[0].isEmpty ||
          parts[0].startsWith('.') ||
          parts[0].endsWith('.') ||
          parts[0].contains('..') ||
          !RegExp(r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+$").hasMatch(parts[0]) ||
          !RegExp(
            r'^[a-zA-Z0-9](?:[a-zA-Z0-9-]*[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]*[a-zA-Z0-9])?)+$',
          ).hasMatch(parts[1])) {
        return const Invalid(InvalidIdentifierReason.email);
      }
      return Email._('${parts[0]}@${parts[1].toLowerCase()}');
    }
    // Backend `MobileNumber.Normalize`: separators and parentheses go, then
    // `0098`, `+98`, `98` (only when the value is 12 characters) or a
    // leading `0`.
    var number = text.replaceAll(RegExp(r'[\s()\u2010-\u2015-]'), '');
    if (number.startsWith('0098')) {
      number = number.substring(4);
    } else if (number.startsWith('+98')) {
      number = number.substring(3);
    } else if (number.startsWith('98') && number.length == 12) {
      number = number.substring(2);
    } else if (number.startsWith('0')) {
      number = number.substring(1);
    }
    if (RegExp(r'^9[0-9]{9}$').hasMatch(number)) return Phone._('+98$number');
    return const Invalid(InvalidIdentifierReason.phone);
  }
}

/// D-465: sign-in by username (`identifierKind` 3) is prepared but not shipped.
/// The wire shape is here so enabling it later needs no contract change; no
/// screen reads it while [enabled] is false.
abstract final class UsernameSignIn {
  static const enabled = false;
  static final _shape = RegExp(r'^[a-z0-9_.]{3,100}$');

  /// The lower-cased username the backend accepts as an identifier, or null.
  static String? normalize(String raw) {
    final value = raw.trim().toLowerCase();
    return _shape.hasMatch(value) ? value : null;
  }
}
