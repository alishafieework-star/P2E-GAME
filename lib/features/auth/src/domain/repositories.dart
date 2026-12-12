import 'package:mygame_p2e/core/errors/app_failure.dart';

import 'identifier.dart';
import 'models.dart';

abstract interface class WelcomeOfferRepository {
  Future<Result<WelcomeOffer>> load({AuthCancellation? cancellation});
}

abstract interface class PhoneSignInRepository {
  Future<Result<PhoneAccountStatus>> checkPhone(
    Phone phone, {
    AuthCancellation? cancellation,
  });
  Future<Result<void>> signInPhone(
    Phone phone,
    String password, {
    required bool rememberDevice,
    AuthCancellation? cancellation,
  });
  Future<Result<OtpChallenge>> requestPhoneReset(
    Phone phone, {
    required bool rememberDevice,
    AuthCancellation? cancellation,
  });
  Future<Result<OtpChallenge>> resendPhoneReset(
    Phone phone, {
    required bool rememberDevice,
    AuthCancellation? cancellation,
  });
  Future<Result<void>> verifyPhoneReset(
    OtpChallenge challenge,
    String code, {
    AuthCancellation? cancellation,
  });
  Future<Result<void>> createPhonePassword(
    Phone phone,
    String password, {
    AuthCancellation? cancellation,
  });
  Future<Result<OtpChallenge>> requestOtp(
    Phone phone, {
    required bool rememberDevice,
    AuthCancellation? cancellation,
  });
  Future<Result<OtpChallenge>> resendOtp(
    Phone phone, {
    required bool rememberDevice,
    AuthCancellation? cancellation,
  });
  Future<Result<void>> verifyOtp(
    OtpChallenge challenge,
    String code, {
    AuthCancellation? cancellation,
  });
}

abstract interface class EmailSignInRepository {
  Future<Result<EmailAccountStatus>> checkEmail(
    Email email, {
    AuthCancellation? cancellation,
  });
  Future<Result<void>> signIn(
    Email email,
    String password, {
    required bool rememberDevice,
    AuthCancellation? cancellation,
  });
  Future<Result<OtpChallenge>> requestReset(
    Email email, {
    required bool rememberDevice,
    AuthCancellation? cancellation,
  });
  Future<Result<OtpChallenge>> resendReset(
    Email email, {
    required bool rememberDevice,
    AuthCancellation? cancellation,
  });
  Future<Result<void>> verifyReset(
    OtpChallenge challenge,
    String code, {
    AuthCancellation? cancellation,
  });
  Future<Result<void>> createPassword(
    Email email,
    String password, {
    AuthCancellation? cancellation,
  });
  Future<Result<OtpChallenge>> requestVerification(
    Email email, {
    required bool rememberDevice,
    AuthCancellation? cancellation,
  });
  Future<Result<void>> verifyRegistration(
    OtpChallenge challenge,
    String code, {
    AuthCancellation? cancellation,
  });

  /// A new code for the same new email (a new server attempt). The data layer
  /// saves the username and password again for it (D-463).
  Future<Result<OtpChallenge>> resendRegistration(
    Email email, {
    required bool rememberDevice,
    AuthCancellation? cancellation,
  });

  /// D-464: sign in with a code (`SendPlayerLoginCode`, `PlayerLogin` method 2).
  Future<Result<OtpChallenge>> requestLoginCode(
    Email email, {
    required bool rememberDevice,
    AuthCancellation? cancellation,
  });
  Future<Result<void>> verifyLoginCode(
    OtpChallenge challenge,
    String code, {
    AuthCancellation? cancellation,
  });
}

/// New-account username check and completion (D-139). Remote stays not_configured.
abstract interface class AccountSetupRepository {
  Future<Result<UsernameCheck>> checkUsername(
    String username, {
    AuthCancellation? cancellation,
  });
  Future<Result<List<String>>> usernameIdeas(
    String base, {
    AuthCancellation? cancellation,
  });

  /// Email registration (D-463): saves the username and the password as the
  /// server draft. The password stays only in memory, in the data layer, until
  /// the code is verified and the player signs in; it is never kept by a screen.
  Future<Result<void>> saveEmailDraft({
    required String username,
    required String password,
    AuthCancellation? cancellation,
  });

  /// Email registration, after the code is verified: the account exists and
  /// the player is signed in (remote), or the local account is made (fake).
  Future<Result<void>> finishEmailRegistration({
    required String username,
    required String email,
    bool remember = false,
    int avatarCharacter,
    int avatarTheme,
    AuthCancellation? cancellation,
  });

  Future<Result<void>> complete({
    required String username,
    required String password,
    String? email,
    String? phone,
    bool remember = false,
    int avatarCharacter,
    int avatarTheme,
    AuthCancellation? cancellation,
  });
}

/// Whether Home may open. Remote builds ask `GET Me`. The fake journey does
/// not have a Users session, so it allows Home after the local account step.
abstract interface class PlayerSessionCheck {
  Future<bool> allowsHome();

  /// Public handle for Welcome Back (D-158).
  ///
  /// Remote reads `userName` from `GET player/profile/Mine`. Null means this
  /// build has no Mine call, so the journey username stays (fake, gallery).
  Future<Result<String>?> publicName({AuthCancellation? cancellation});
}

abstract interface class SocialSignInRepository {
  Future<Result<void>> start(
    SocialProvider provider, {
    AuthCancellation? cancellation,
  });
}
