import '../domain/models.dart';

enum AuthDataFault {
  blocked,
  rateLimited,
  invalidCode,
  invalidPassword,
  offline,
  server,
  notConfigured,
  unavailable,
  cancelled,

  /// PlayerLogin asked for `ChangeInitialPassword` and did not sign in (D-154).
  mustChangePassword,

  /// `Complete` created the account, then `PlayerLogin` did not (D-155).
  loginAfterRegister,

  /// D-461: finer backend answers. Until a screen gives each its own message
  /// they present like [blocked] or [invalidPassword] (see `_map`), but the
  /// reason is kept for the phase that needs it.
  contactRegistered,
  ambiguousIdentifier,
  usernameTaken,
  credentialsChanged,
  flowExpired,
  passwordRule,
  onBreak,

  /// The code's own expiry passed; nothing was sent (D-461).
  codeExpired,
}

final class AuthDataException implements Exception {
  const AuthDataException(this.fault, {this.retryAfter});
  final AuthDataFault fault;

  /// Server `Retry-After` when the fault is a lock. Absent means no extra wait.
  final Duration? retryAfter;
}

final class WelcomeOfferDto {
  const WelcomeOfferDto(this.points);
  final int points;
  WelcomeOffer toDomain() => WelcomeOffer(points);
}

final class OtpChallengeDto {
  const OtpChallengeDto({
    required this.id,
    required this.length,
    required this.resendSeconds,
    required this.expires,
    required this.destination,
    this.prefix = '',
  });
  final String id, destination, prefix;
  final int length, resendSeconds;
  final DateTime expires;
  OtpChallenge toDomain() => OtpChallenge(
    challengeId: id,
    codeLength: length,
    codePrefix: prefix,
    resendAfter: Duration(seconds: resendSeconds),
    expiresAt: expires,
    maskedDestination: destination,
  );
}

final class EmailStatusDto {
  const EmailStatusDto(this.registered, {this.canUseCode = false});
  final bool registered;

  /// D-464: `canUseOtp` from the resolve.
  final bool canUseCode;
  EmailAccountStatus toDomain() => !registered
      ? EmailAccountStatus.notRegistered
      : canUseCode
      ? EmailAccountStatus.registeredWithCode
      : EmailAccountStatus.registered;
}

final class PhoneStatusDto {
  const PhoneStatusDto(this.status);
  final PhoneAccountStatus status;
  PhoneAccountStatus toDomain() => status;
}

final class UsernameCheckDto {
  const UsernameCheckDto({
    required this.available,
    this.suggestions = const [],
  });
  final bool available;
  final List<String> suggestions;
  UsernameCheck toDomain() =>
      UsernameCheck(available: available, suggestions: suggestions);
}

final class SocialStartDto {
  const SocialStartDto();
}

abstract interface class WelcomeOfferSource {
  Future<WelcomeOfferDto> load(AuthCancellation? cancellation);
}

abstract interface class PhoneSignInSource {
  Future<PhoneStatusDto> checkPhone(
    String e164,
    AuthCancellation? cancellation,
  );
  Future<void> signIn(
    String e164,
    String password,
    bool rememberDevice,
    AuthCancellation? cancellation,
  );
  Future<OtpChallengeDto> requestReset(
    String e164,
    bool rememberDevice,
    AuthCancellation? cancellation,
  );
  Future<OtpChallengeDto> resendReset(
    String e164,
    bool rememberDevice,
    AuthCancellation? cancellation,
  );
  Future<void> verifyReset(
    String challengeId,
    String code,
    AuthCancellation? cancellation,
  );
  Future<void> createPassword(
    String e164,
    String password,
    AuthCancellation? cancellation,
  );
  Future<OtpChallengeDto> requestOtp(
    String e164,
    bool rememberDevice,
    AuthCancellation? cancellation,
  );
  Future<OtpChallengeDto> resendOtp(
    String e164,
    bool rememberDevice,
    AuthCancellation? cancellation,
  );
  Future<void> verifyOtp(
    String challengeId,
    String code,
    AuthCancellation? cancellation,
  );
}

abstract interface class EmailSignInSource {
  Future<EmailStatusDto> checkEmail(
    String email,
    AuthCancellation? cancellation,
  );
  Future<void> signIn(
    String email,
    String password,
    bool rememberDevice,
    AuthCancellation? cancellation,
  );
  Future<OtpChallengeDto> requestReset(
    String email,
    bool rememberDevice,
    AuthCancellation? cancellation,
  );
  Future<OtpChallengeDto> resendReset(
    String email,
    bool rememberDevice,
    AuthCancellation? cancellation,
  );
  Future<void> verifyReset(
    String challengeId,
    String code,
    AuthCancellation? cancellation,
  );
  Future<void> createPassword(
    String email,
    String password,
    AuthCancellation? cancellation,
  );
  Future<OtpChallengeDto> requestVerification(
    String email,
    bool rememberDevice,
    AuthCancellation? cancellation,
  );
  Future<void> verifyRegistration(
    String challengeId,
    String code,
    AuthCancellation? cancellation,
  );
  Future<OtpChallengeDto> resendRegistration(
    String email,
    bool rememberDevice,
    AuthCancellation? cancellation,
  );
  Future<OtpChallengeDto> requestLoginCode(
    String email,
    bool rememberDevice,
    AuthCancellation? cancellation,
  );
  Future<void> verifyLoginCode(
    String challengeId,
    String code,
    AuthCancellation? cancellation,
  );
}

abstract interface class AccountSetupSource {
  Future<UsernameCheckDto> checkUsername(
    String username,
    AuthCancellation? cancellation,
  );
  Future<List<String>> usernameIdeas(
    String base,
    AuthCancellation? cancellation,
  );
  Future<void> saveEmailDraft(
    String username,
    String password,
    AuthCancellation? cancellation,
  );
  Future<void> finishEmailRegistration(
    Map<String, Object?> body,
    AuthCancellation? cancellation,
  );
  Future<void> complete(
    Map<String, Object?> body,
    AuthCancellation? cancellation,
  );
}

abstract interface class SocialSignInSource {
  Future<SocialStartDto> start(
    SocialProvider provider,
    AuthCancellation? cancellation,
  );
}
