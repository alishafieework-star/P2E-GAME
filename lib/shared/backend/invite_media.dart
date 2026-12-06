import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as image;

/// A server-confirmed invitation artifact. The link, code and exact PNG are
/// persisted together so an older image cannot be paired with a new link.
final class InviteMedia {
  const InviteMedia._(this.link, this.code, this.png);

  final Uri link;
  final String? code;
  final Uint8List png;

  static InviteMedia? fromAccount(Map<String, Object?> data) {
    final sections = data['inviteSections'];
    if (sections is! List || !sections.contains('invite')) return null;
    return fromJson(data);
  }

  static InviteMedia? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final text = raw['inviteLink'];
    final code = raw['inviteCode'];
    if (text is! String ||
        text.length > 2048 ||
        (code != null && (code is! String || code.length > 256))) {
      return null;
    }
    final link = Uri.tryParse(text);
    if (link == null ||
        link.scheme != 'https' ||
        link.host.isEmpty ||
        link.userInfo.isNotEmpty) {
      return null;
    }
    final png = decodeInvitePng(raw['inviteQrPng']);
    return png == null ? null : InviteMedia._(link, code as String?, png);
  }

  Map<String, Object?> toJson() => {
    'inviteLink': link.toString(),
    'inviteCode': code,
    'inviteQrPng': base64Encode(png),
  };
}

Uint8List? decodeInvitePng(Object? value) {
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
