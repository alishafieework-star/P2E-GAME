/// Cached server identity for a device-remembered account. It contains neither
/// credentials nor a claim that the account's session is currently authorized.
final class RememberedAccount {
  const RememberedAccount({
    required this.id,
    required this.username,
    required this.contact,
  });
  final String id, username, contact;
}

final class AccountRoster {
  AccountRoster({
    required Iterable<RememberedAccount> accounts,
    required this.activeId,
  }) : accounts = List.unmodifiable(accounts);
  final List<RememberedAccount> accounts;

  /// Verified by a current server read, never inferred from a cached token.
  final String activeId;
}

enum AccountSelectionResult { switched, authenticationRequired }

abstract interface class AccountSessions {
  Future<AccountRoster> load();

  /// Each selection validates that account's credentials with the server.
  /// Network errors preserve the active account and are distinct from rejection.
  Future<AccountSelectionResult> select(String id);
}
