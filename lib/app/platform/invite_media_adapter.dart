import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../shared/platform/invite_gallery.dart';

/// D-246: the system adds the QR to the gallery. Permission is handled first
/// so the caller can recheck account ownership before exporting any bytes.
// PLATFORM(PE-009): PhotoKit add-only and Android media storage use different native APIs.
class SystemInviteGallery implements InviteGalleryPort {
  const SystemInviteGallery();
  static const _channel = MethodChannel('ir.mci.mygame.p2e/invite_gallery');

  @override
  Future<bool> ensureAccess() async =>
      await _channel.invokeMethod<bool>('ensureAccess') ?? false;

  @override
  Future<void> savePng(Uint8List bytes) =>
      _channel.invokeMethod<void>('savePng', bytes);
}

Future<void> shareInviteQrPng(Uint8List bytes, Rect? origin) async {
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(bytes, mimeType: 'image/png')],
      fileNameOverrides: ['my-game-invite.png'],
      sharePositionOrigin: origin,
    ),
  );
}
