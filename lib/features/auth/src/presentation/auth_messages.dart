import 'package:mygame_p2e/core/errors/app_failure.dart';

enum AuthMessage {
  offline,
  server,
  notConfigured,
  socialUnavailable,
  blocked,
  invalidCode,
  prefixMismatch,
  invalidPassword,
  rateLimited,
  unknown,
  urlMissing,
  urlFailed,

  /// D-461: `CREDENTIALS_CHANGED`. The flow must start again.
  credentialsChanged,

  /// D-461: `ON_BREAK`. Responsible-play break; no sign-in for now.
  onBreak,

  /// The code's expiry passed on this device; nothing was sent.
  codeExpired,

  /// `PLAYER_CONTACT_REGISTERED`: the number or email already has an account.
  contactRegistered,

  /// `PLAYER_IDENTIFIER_AMBIGUOUS`: more than one account matches this email.
  ambiguousIdentifier,

  /// `PLAYER_IDENTITY_TAKEN_OR_PROOF_USED`: another player took the name.
  usernameTaken,

  /// `PASSWORD_RULE`: the server refused the new password.
  passwordRejected,
}

final class AuthFailurePresentation {
  const AuthFailurePresentation({this.field, this.toast});
  final AuthMessage? field, toast;
}

abstract final class AuthFailureMapper {
  static AuthFailurePresentation map(AppFailure failure) => switch (failure) {
    ValidationFailure(:final fields) => AuthFailurePresentation(
      field: switch (fields['reason']) {
        'credentials_changed' => AuthMessage.credentialsChanged,
        'on_break' => AuthMessage.onBreak,
        'contact_registered' => AuthMessage.contactRegistered,
        'ambiguous_identifier' => AuthMessage.ambiguousIdentifier,
        'username_taken' => AuthMessage.usernameTaken,
        'password_rule' => AuthMessage.passwordRejected,
        _ =>
          fields['otp'] == 'expired'
              ? AuthMessage.codeExpired
              : fields['otp'] == 'invalid'
              ? AuthMessage.invalidCode
              : fields['password'] == 'invalid'
              ? AuthMessage.invalidPassword
              : fields['identifier'] == 'rate_limited'
              ? AuthMessage.rateLimited
              : AuthMessage.blocked,
      },
    ),
    OfflineFailure() || NetworkFailure() || TimeoutFailure() =>
      const AuthFailurePresentation(toast: AuthMessage.offline),
    BusinessFailure(code: 'backend_not_configured') =>
      const AuthFailurePresentation(toast: AuthMessage.notConfigured),
    BusinessFailure(code: 'social_unavailable') =>
      const AuthFailurePresentation(toast: AuthMessage.socialUnavailable),
    BusinessFailure(code: 'url_missing') => const AuthFailurePresentation(
      toast: AuthMessage.urlMissing,
    ),
    BusinessFailure(code: 'url_failed') => const AuthFailurePresentation(
      toast: AuthMessage.urlFailed,
    ),
    ServerFailure() => const AuthFailurePresentation(toast: AuthMessage.server),
    _ => const AuthFailurePresentation(toast: AuthMessage.unknown),
  };
}
