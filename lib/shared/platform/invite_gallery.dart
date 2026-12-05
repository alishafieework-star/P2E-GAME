import 'dart:typed_data';

abstract interface class InviteGalleryPort {
  Future<bool> ensureAccess();
  Future<void> savePng(Uint8List bytes);
}
