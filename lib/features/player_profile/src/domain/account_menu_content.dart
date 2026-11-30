/// Typed account-menu fields supplied by the existing account read contract.
///
/// This is display data, not proof of authentication or an operation's success.
/// The caller owns account scope and joins the shared profile/balance read models.
/// Missing fields stay unknown; the model supplies no design sample defaults.
final class AccountMenuContent {
  const AccountMenuContent({
    this.displayName,
    this.username,
    this.contact,
    this.level,
    this.avatarTheme,
    this.walletMinor,
    this.walletCurrency,
    this.discoverableByUsername,
    this.online,
    this.savedAddressCount,
    this.activeInventoryCount,
    this.verificationNeeded,
  });

  final String? displayName;
  final String? username;
  final String? contact;
  final int? level;
  final int? avatarTheme;

  /// Raw server amount and currency; formatting belongs to presentation.
  final int? walletMinor;
  final String? walletCurrency;

  /// Independent server preferences (D-211); neither defaults from the other.
  final bool? discoverableByUsername;
  final bool? online;
  final int? savedAddressCount, activeInventoryCount;
  final bool? verificationNeeded;
}
