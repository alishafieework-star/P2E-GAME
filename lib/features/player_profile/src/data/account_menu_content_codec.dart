import '../../../../shared/backend/invite_media.dart';
import '../domain/account_invite_data.dart';
import '../domain/account_menu_content.dart';
import '../domain/account_menu_data.dart';

/// Reads the existing development account-menu fields without visual defaults.
///
/// Unknown extra fields remain available through the legacy contract during
/// migration. Malformed known fields reject the response rather than showing a
/// fabricated zero, false preference or design sample. Error messages identify
/// only the field, never contact details or the rejected value.
AccountMenuContent decodeAccountMenuContent(Map<String, Object?> json) {
  T? optional<T>(String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is T) return value as T;
    throw FormatException('Invalid account-menu field: $key');
  }

  int? count(String key) {
    final value = optional<int>(key);
    if (value != null && value < 0) {
      throw FormatException('Invalid account-menu field: $key');
    }
    return value;
  }

  return AccountMenuContent(
    displayName: optional<String>('displayName'),
    username: optional<String>('username'),
    contact: optional<String>('contact'),
    level: optional<int>('level'),
    avatarTheme: optional<int>('avatarTheme'),
    walletMinor: optional<int>('walletMinor'),
    walletCurrency: optional<String>('walletCurrency'),
    discoverableByUsername: optional<bool>('discoverableByUsername'),
    online: optional<bool>('online'),
    savedAddressCount: count('savedAddressCount'),
    activeInventoryCount: count('activeInventoryCount'),
    verificationNeeded: optional<bool>('verificationNeeded'),
  );
}

AccountInviteData decodeAccountInviteData(AccountMenuData json) =>
    AccountInviteData.from(json, qrPng: decodeInvitePng(json['inviteQrPng']));
