import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/auth/auth.dart';

/// Default answers for the email registration and code sign-in methods of
/// [EmailSignInRepository] (D-461, P6), for test doubles that do not exercise
/// them. A double that does overrides the method.
mixin EmailRegistrationDefaults {
  Future<Result<OtpChallenge>> resendRegistration(
    Email email, {
    required bool rememberDevice,
    AuthCancellation? cancellation,
  }) async => const Failure(UnknownFailure());

  Future<Result<OtpChallenge>> requestLoginCode(
    Email email, {
    required bool rememberDevice,
    AuthCancellation? cancellation,
  }) async => const Failure(UnknownFailure());

  Future<Result<void>> verifyLoginCode(
    OtpChallenge challenge,
    String code, {
    AuthCancellation? cancellation,
  }) async => const Failure(UnknownFailure());
}

/// Default answers for the email draft methods of [AccountSetupRepository].
mixin AccountSetupDefaults {
  Future<Result<void>> saveEmailDraft({
    required String username,
    required String password,
    AuthCancellation? cancellation,
  }) async => const Success<void>(null);

  Future<Result<void>> finishEmailRegistration({
    required String username,
    required String email,
    bool remember = false,
    int avatarCharacter = 0,
    int avatarTheme = 0,
    AuthCancellation? cancellation,
  }) async => const Success<void>(null);
}
