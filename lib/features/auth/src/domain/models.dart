final class WelcomeOffer {
  const WelcomeOffer(this.points);
  final int points;
}

final class OtpChallenge {
  const OtpChallenge({
    required this.challengeId,
    required this.codeLength,
    required this.resendAfter,
    required this.expiresAt,
    required this.maskedDestination,
    this.codePrefix = '',
  });
  final String challengeId, maskedDestination;

  /// Server prefix such as `P-` or `GAME-`. The remote source sends
  /// `codePrefix + digits` (D-152). A `P-` player code shows the letter in the
  /// field (D-156).
  final String codePrefix;

  /// Digit count (`codeDigits`), not the length of the prefixed code.
  final int codeLength;
  final Duration resendAfter;
  final DateTime expiresAt;
}

enum EmailAccountStatus {
  registered,

  /// D-464: the account also accepts a sign-in code (`canUseOtp`).
  registeredWithCode,
  notRegistered,
}

/// HTML account split for a phone number (D-139).
enum PhoneAccountStatus {
  registeredWithPassword,

  /// D-464: the account also accepts a sign-in code (`canUseOtp`). The
  /// Password screen offers "Sign in with a code instead".
  registeredWithPasswordAndCode,
  registered,
  notRegistered,
}

/// Users `CheckUserName` / `SaveUserName` shape (D-161).
///
/// Server trims and lower-cases, then applies `\A[a-z][a-z0-9]{2,15}\z`
/// (3 to 16 characters, starting with a letter; D-461, backend
/// `PlayerLoginService.RegistrationUserName`). A username created before that
/// rule may be longer; it still signs in but is not a registration name.
abstract final class UsernamePolicy {
  static const minLength = 3;
  static const maxLength = 16;
  static final shape = RegExp(r'^[A-Za-z][A-Za-z0-9]{2,15}$');
  static final wire = RegExp(r'^[a-z][a-z0-9]{2,15}$');

  static String normalize(String value) => value.trim().toLowerCase();

  static bool hasLegalShape(String value) => shape.hasMatch(value.trim());

  static bool matchesWire(String value) => wire.hasMatch(normalize(value));
}

/// Username availability from Users `CheckUserName` (D-161).
final class UsernameCheck {
  const UsernameCheck({required this.available, this.suggestions = const []});
  final bool available;
  final List<String> suggestions;
}

enum SocialProvider { playStation, xbox, google }

/// Per-operation cancellation, not a singleton or transport dependency.
final class AuthCancellation {
  bool _cancelled = false;
  bool get isCancelled => _cancelled;
  final List<void Function()> _listeners = [];
  void onCancel(void Function() listener) {
    if (_cancelled) {
      listener();
    } else {
      _listeners.add(listener);
    }
  }

  void removeListener(void Function() listener) => _listeners.remove(listener);
  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    for (final listener in List<void Function()>.of(_listeners)) {
      listener();
    }
    _listeners.clear();
  }
}
