enum AccountPasswordChannel { email, phone }

final class AccountPasswordContact {
  const AccountPasswordContact(this.channel, this.destination);
  final AccountPasswordChannel channel;
  final String destination;
}

final class AccountPasswordOptions {
  const AccountPasswordOptions(this.contacts, this.minLength, this.maxLength);
  final List<AccountPasswordContact> contacts;
  final int minLength, maxLength;
  int score(String password) => [
    password.length >= minLength && password.length <= maxLength,
    RegExp('[a-z]').hasMatch(password) && RegExp('[A-Z]').hasMatch(password),
    RegExp('[0-9]').hasMatch(password),
    RegExp('[^A-Za-z0-9]').hasMatch(password),
  ].where((met) => met).length;
}

final class AccountPasswordChallenge {
  const AccountPasswordChallenge({
    required this.id,
    required this.channel,
    required this.destination,
    required this.expiresAt,
    required this.prefix,
    required this.resendAt,
  });
  final String id, destination, prefix;
  final AccountPasswordChannel channel;
  final DateTime expiresAt, resendAt;
}

final class AccountPasswordFailure implements Exception {
  const AccountPasswordFailure(this.code);
  final String code;
}

/// One flow owns this request. Session changes or leaving abort its transport.
final class AccountPasswordRequest {
  bool cancelled = false;
  void Function()? _abort;
  void attach(void Function() abort) {
    if (cancelled) {
      abort();
    } else {
      _abort = abort;
    }
  }

  void cancel() {
    cancelled = true;
    _abort?.call();
  }
}

abstract interface class AccountPasswordGateway {
  Future<AccountPasswordOptions> options(AccountPasswordRequest request);
  Future<String> verifyCurrent(String password, AccountPasswordRequest request);
  Future<AccountPasswordChallenge> requestCode(
    AccountPasswordChannel channel,
    String requestId,
    AccountPasswordRequest request,
  );
  Future<String> verifyCode(
    String challenge,
    String code,
    AccountPasswordRequest request,
  );
  Future<void> commit(
    String ticket,
    String password,
    AccountPasswordRequest request,
  );
}
