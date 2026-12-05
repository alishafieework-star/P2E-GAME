import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as image;

/// Bounded JPEG/PNG envelope used by the authenticated profile contract.
final class ProfileAvatarMedia {
  const ProfileAvatarMedia._(this.mimeType, this.bytes);

  static const maxBytes = 2 * 1024 * 1024;
  static const maxExtent = 2048;

  final String mimeType;
  final Uint8List bytes;

  factory ProfileAvatarMedia.fromJson(Object? value) {
    if (value is! Map<String, Object?> ||
        value['mimeType'] is! String ||
        value['data'] is! String) {
      throw const FormatException('Invalid profile photo envelope');
    }
    final mime = value['mimeType']! as String;
    final encoded = value['data']! as String;
    if (encoded.length > ((maxBytes + 2) ~/ 3) * 4) {
      throw const FormatException('Profile photo exceeds size limit');
    }
    final bytes = base64Decode(encoded);
    return _fromBytes(mime, bytes);
  }

  factory ProfileAvatarMedia.fromSelection(Uint8List bytes) {
    if (bytes.isEmpty || bytes.length > maxBytes) {
      throw const FormatException('Invalid profile photo size');
    }
    final mime = switch (bytes.first) {
      0x89 => 'image/png',
      0xff => 'image/jpeg',
      _ => throw const FormatException('Unsupported profile photo type'),
    };
    final photo = _fromBytes(mime, bytes);
    if (!photo.isSingleImage()) {
      throw const FormatException('Profile photo is not a valid still image');
    }
    return photo;
  }

  static ProfileAvatarMedia _fromBytes(String mime, Uint8List bytes) {
    if (bytes.length > maxBytes || !_matchingHeader(mime, bytes)) {
      throw const FormatException('Invalid profile photo payload');
    }
    return ProfileAvatarMedia._(mime, bytes.asUnmodifiableView());
  }

  Map<String, Object?> toJson() => {
    'mimeType': mimeType,
    'data': base64Encode(bytes),
  };

  bool isSingleImage() {
    final image.Decoder decoder = mimeType == 'image/png'
        ? image.PngDecoder()
        : image.JpegDecoder();
    final info = decoder.startDecode(bytes);
    return info != null &&
        info.numFrames == 1 &&
        info.width > 0 &&
        info.height > 0 &&
        info.width <= maxExtent &&
        info.height <= maxExtent &&
        decoder.decodeFrame(0) != null;
  }

  static bool _matchingHeader(String mime, Uint8List bytes) {
    if (mime == 'image/png' && bytes.length >= 33) {
      final data = ByteData.sublistView(bytes);
      final width = data.getUint32(16);
      final height = data.getUint32(20);
      return data.getUint32(0) == 0x89504e47 &&
          data.getUint32(4) == 0x0d0a1a0a &&
          data.getUint32(12) == 0x49484452 &&
          width > 0 &&
          width <= maxExtent &&
          height > 0 &&
          height <= maxExtent;
    }
    if (mime != 'image/jpeg' ||
        bytes.length < 4 ||
        bytes[bytes.length - 2] != 0xff ||
        bytes.last != 0xd9) {
      return false;
    }
    final info = image.JpegDecoder().startDecode(bytes);
    return info != null &&
        info.width > 0 &&
        info.width <= maxExtent &&
        info.height > 0 &&
        info.height <= maxExtent;
  }
}
