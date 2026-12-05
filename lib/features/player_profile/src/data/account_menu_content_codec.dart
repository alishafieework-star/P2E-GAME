import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as image;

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
    AccountInviteData.from(json, qrPng: _decodeInvitePng(json['inviteQrPng']));

Uint8List? _decodeInvitePng(Object? value) {
  if (value == null) return null;
  if (value is! String) throw const FormatException('Invalid invite PNG data');
  if (value.trim().isEmpty) return null;
  if (value.length > 350000) {
    throw const FormatException('Invite QR exceeds size limit');
  }
  final bytes = base64Decode(value);
  if (bytes.length < 33) throw const FormatException('Invalid invite PNG');
  final fields = ByteData.sublistView(bytes);
  final width = fields.getUint32(16);
  final height = fields.getUint32(20);
  if (fields.getUint32(0) != 0x89504e47 ||
      fields.getUint32(4) != 0x0d0a1a0a ||
      fields.getUint32(8) != 13 ||
      fields.getUint32(12) != 0x49484452 ||
      width != height ||
      width < 64 ||
      width > 1024) {
    throw const FormatException('Invalid invite PNG header');
  }
  final decoder = image.PngDecoder(maxPixels: width * height);
  final info = decoder.startDecode(bytes);
  if (info == null ||
      info.width != width ||
      info.height != height ||
      info.numFrames != 1 ||
      decoder.decodeFrame(0) == null) {
    throw const FormatException('Invalid invite PNG image');
  }
  return bytes.asUnmodifiableView();
}
