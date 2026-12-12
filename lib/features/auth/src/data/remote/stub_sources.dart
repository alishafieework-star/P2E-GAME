import 'package:mygame_p2e/core/errors/app_failure.dart';

import '../../domain/models.dart';
import '../../domain/repositories.dart';
import '../repositories.dart';
import '../sources.dart';
import 'users_api_client.dart';

/// OD-2: no endpoint/SDK/network is invented. Repositories map this typed fault.
Never _unconfigured() =>
    throw const AuthDataException(AuthDataFault.notConfigured);

final class RemoteWelcomeOfferSource implements WelcomeOfferSource {
  const RemoteWelcomeOfferSource();
  @override
  Future<WelcomeOfferDto> load(AuthCancellation? cancellation) async =>
      _unconfigured();
}

final class RemotePhoneSignInSource implements PhoneSignInSource {
  const RemotePhoneSignInSource() : client = null;
  RemotePhoneSignInSource.connected(this.client);
  final UsersApiClient? client;

  UsersApiClient get _client => client ?? _unconfigured();

  @override
  Future<PhoneStatusDto> checkPhone(
    String e164,
    AuthCancellation? cancellation,
  ) => _client.resolvePhone(e164, cancellation);

  @override
  Future<OtpChallengeDto> requestOtp(
    String e164,
    bool rememberDevice,
    AuthCancellation? cancellation,
  ) => _client.sendPhoneCode(e164, rememberDevice, cancellation);

  @override
  Future<OtpChallengeDto> resendOtp(
    String e164,
    bool rememberDevice,
    AuthCancellation? cancellation,
  ) => _client.sendPhoneCode(e164, rememberDevice, cancellation);

  @override
  Future<void> verifyOtp(
    String challengeId,
    String code,
    AuthCancellation? cancellation,
  ) => _client.verifyLoginCode(challengeId, code, cancellation);

  @override
  Future<void> signIn(
    String e164,
    String password,
    bool rememberDevice,
    AuthCancellation? cancellation,
  ) => _client.signIn(
    UsersApiClient.wirePhone(e164),
    password,
    rememberDevice,
    cancellation,
  );

  @override
  Future<OtpChallengeDto> requestReset(
    String e164,
    bool rememberDevice,
    AuthCancellation? cancellation,
  ) => _client.sendResetCode(
    UsersApiClient.wirePhone(e164),
    rememberDevice,
    cancellation,
  );

  /// A resend is a new send with a new request id; the screen runs the
  /// cooldown because the server reveals none (audit 07).
  @override
  Future<OtpChallengeDto> resendReset(
    String e164,
    bool rememberDevice,
    AuthCancellation? cancellation,
  ) => _client.sendResetCode(
    UsersApiClient.wirePhone(e164),
    rememberDevice,
    cancellation,
  );

  @override
  Future<void> verifyReset(
    String challengeId,
    String code,
    AuthCancellation? cancellation,
  ) => _client.verifyResetCode(challengeId, code, cancellation);

  @override
  Future<void> createPassword(
    String e164,
    String password,
    AuthCancellation? cancellation,
  ) => _client.createPassword(password, cancellation);
}

final class RemoteEmailSignInSource implements EmailSignInSource {
  const RemoteEmailSignInSource() : client = null;
  RemoteEmailSignInSource.connected(this.client);
  final UsersApiClient? client;

  UsersApiClient get _client => client ?? _unconfigured();

  @override
  Future<EmailStatusDto> checkEmail(
    String email,
    AuthCancellation? cancellation,
  ) => _client.resolveEmail(email, cancellation);

  @override
  Future<void> signIn(
    String email,
    String password,
    bool rememberDevice,
    AuthCancellation? cancellation,
  ) => _client.signIn(email, password, rememberDevice, cancellation);

  @override
  Future<OtpChallengeDto> requestReset(
    String email,
    bool rememberDevice,
    AuthCancellation? cancellation,
  ) => _client.sendResetCode(email, rememberDevice, cancellation);

  @override
  Future<OtpChallengeDto> resendReset(
    String email,
    bool rememberDevice,
    AuthCancellation? cancellation,
  ) => _client.sendResetCode(email, rememberDevice, cancellation);

  @override
  Future<void> verifyReset(
    String challengeId,
    String code,
    AuthCancellation? cancellation,
  ) => _client.verifyResetCode(challengeId, code, cancellation);

  @override
  Future<void> createPassword(
    String email,
    String password,
    AuthCancellation? cancellation,
  ) => _client.createPassword(password, cancellation);

  /// `SendCode` with the email as the identifier (D-463).
  @override
  Future<OtpChallengeDto> requestVerification(
    String email,
    bool rememberDevice,
    AuthCancellation? cancellation,
  ) => _client.sendEmailRegistrationCode(email, rememberDevice, cancellation);

  @override
  Future<OtpChallengeDto> resendRegistration(
    String email,
    bool rememberDevice,
    AuthCancellation? cancellation,
  ) => _client.resendEmailRegistrationCode(email, rememberDevice, cancellation);

  @override
  Future<OtpChallengeDto> requestLoginCode(
    String email,
    bool rememberDevice,
    AuthCancellation? cancellation,
  ) => _client.sendLoginCode(email, rememberDevice, cancellation);

  @override
  Future<void> verifyLoginCode(
    String challengeId,
    String code,
    AuthCancellation? cancellation,
  ) => _client.verifyLoginCode(challengeId, code, cancellation);

  @override
  Future<void> verifyRegistration(
    String challengeId,
    String code,
    AuthCancellation? cancellation,
  ) => _client.verifyRegistration(challengeId, code, cancellation);
}

final class RemoteAccountSetupSource implements AccountSetupSource {
  const RemoteAccountSetupSource() : client = null;
  RemoteAccountSetupSource.connected(this.client);
  final UsersApiClient? client;

  UsersApiClient get _client => client ?? _unconfigured();

  @override
  Future<UsernameCheckDto> checkUsername(
    String username,
    AuthCancellation? cancellation,
  ) => _client.checkUsername(username, cancellation);

  @override
  Future<List<String>> usernameIdeas(
    String base,
    AuthCancellation? cancellation,
  ) => _client.usernameIdeas(base, cancellation);

  @override
  Future<void> saveEmailDraft(
    String username,
    String password,
    AuthCancellation? cancellation,
  ) => _client.saveEmailDraft(username, password, cancellation);

  /// `VerifyCode` already created the account and signed the player in.
  @override
  Future<void> finishEmailRegistration(
    Map<String, Object?> body,
    AuthCancellation? cancellation,
  ) async {}

  @override
  Future<void> complete(
    Map<String, Object?> body,
    AuthCancellation? cancellation,
  ) => _client.completeRegistration(body, cancellation);
}

/// D-155: Home opens only when `GET Me` confirms a player.
final class RemotePlayerSessionCheck implements PlayerSessionCheck {
  const RemotePlayerSessionCheck(this.client);
  final UsersApiClient client;

  @override
  Future<bool> allowsHome() => client.restorePlayer();

  @override
  Future<Result<String>?> publicName({AuthCancellation? cancellation}) =>
      readPlayerUserName(client, cancellation);
}

/// No gateway session is configured, so Home stays closed.
final class ClosedPlayerSessionCheck implements PlayerSessionCheck {
  const ClosedPlayerSessionCheck();

  @override
  Future<bool> allowsHome() async => false;

  @override
  Future<Result<String>?> publicName({AuthCancellation? cancellation}) async =>
      const Failure(BusinessFailure('backend_not_configured'));
}

final class RemoteSocialSignInSource implements SocialSignInSource {
  const RemoteSocialSignInSource();
  @override
  Future<SocialStartDto> start(
    SocialProvider provider,
    AuthCancellation? cancellation,
  ) async => _unconfigured();
}
