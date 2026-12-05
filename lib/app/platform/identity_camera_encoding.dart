import 'dart:typed_data';
import 'dart:isolate';

import 'package:image/image.dart' as image;

/// Camera pixel-buffer formats, not presentation/theme choices.
enum IdentityPixelFormat { yuv420, nv21, bgra8888, jpeg }

final class IdentityPixelPlane {
  IdentityPixelPlane({
    required Uint8List bytes,
    required this.rowStride,
    required this.pixelStride,
  }) : bytes = Uint8List.fromList(bytes);
  final Uint8List bytes;
  final int rowStride, pixelStride;
}

final class IdentityPixelFrame {
  IdentityPixelFrame({
    required this.width,
    required this.height,
    required this.format,
    required List<IdentityPixelPlane> planes,
  }) : planes = List.unmodifiable(planes);
  final int width, height;
  final IdentityPixelFormat format;
  final List<IdentityPixelPlane> planes;
}

/// Isolate closure lives outside a native session so it cannot capture an
/// unsendable CameraController/subscription along with copied pixel buffers.
Future<Uint8List> encodeIdentityCameraFrameAsync(IdentityPixelFrame frame) =>
    Isolate.run(() => encodeIdentityCameraFrame(frame));

/// One shared codec handles supplied format/stride metadata. No platform guess
/// or preview mirroring is applied to server sample pixels. Orientation/facing
/// travel separately so a backend can apply its declared analysis transform.
Uint8List encodeIdentityCameraFrame(IdentityPixelFrame frame) {
  if (frame.width <= 0 ||
      frame.height <= 0 ||
      frame.width * frame.height > 12000000 ||
      frame.planes.isEmpty) {
    throw const FormatException('Unsupported camera dimensions');
  }
  final first = frame.planes.first;
  if (frame.format == IdentityPixelFormat.jpeg) {
    if (first.bytes.length < 4 ||
        first.bytes[0] != 255 ||
        first.bytes[1] != 216) {
      throw const FormatException('Invalid camera JPEG');
    }
    return Uint8List.fromList(first.bytes);
  }
  if (frame.format == IdentityPixelFormat.bgra8888) {
    if (first.pixelStride != 4 ||
        first.rowStride < frame.width * 4 ||
        first.bytes.length <
            (frame.height - 1) * first.rowStride + frame.width * 4) {
      throw const FormatException('Invalid camera BGRA strides');
    }
    final pixels = image.Image.fromBytes(
      width: frame.width,
      height: frame.height,
      bytes: first.bytes.buffer,
      bytesOffset: first.bytes.offsetInBytes,
      numChannels: 4,
      rowStride: first.rowStride,
      order: image.ChannelOrder.bgra,
    );
    return image.encodeJpg(pixels, quality: 85);
  }
  final nv21 = frame.format == IdentityPixelFormat.nv21;
  if ((!nv21 && frame.planes.length != 2 && frame.planes.length != 3) ||
      (nv21 && frame.planes.length != 1)) {
    throw const FormatException('Unsupported camera YUV planes');
  }
  int sample(IdentityPixelPlane plane, int x, int y, [int component = 0]) {
    if (plane.rowStride <= 0 || plane.pixelStride <= 0) {
      throw const FormatException('Invalid camera plane strides');
    }
    final index = y * plane.rowStride + x * plane.pixelStride + component;
    if (index < 0 || index >= plane.bytes.length) {
      throw const FormatException('Truncated camera plane');
    }
    return plane.bytes[index];
  }

  final pixels = image.Image(width: frame.width, height: frame.height);
  for (var y = 0; y < frame.height; y++) {
    for (var x = 0; x < frame.width; x++) {
      final yy = sample(first, x, y);
      int u, v;
      if (nv21) {
        final index =
            first.rowStride * frame.height +
            (y ~/ 2) * first.rowStride +
            (x ~/ 2) * 2;
        if (index + 1 >= first.bytes.length) {
          throw const FormatException('Truncated NV21 camera plane');
        }
        v = first.bytes[index];
        u = first.bytes[index + 1];
      } else if (frame.planes.length == 2) {
        u = sample(frame.planes[1], x ~/ 2, y ~/ 2);
        v = sample(frame.planes[1], x ~/ 2, y ~/ 2, 1);
      } else {
        u = sample(frame.planes[1], x ~/ 2, y ~/ 2);
        v = sample(frame.planes[2], x ~/ 2, y ~/ 2);
      }
      // BT.601 limited-range YUV to RGB. These are media conversion
      // coefficients, not UI color values or a face-quality heuristic.
      final luminance = 1.16438356 * (yy - 16), cb = u - 128, cr = v - 128;
      int channel(double value) => value.round().clamp(0, 255);
      pixels.setPixelRgb(
        x,
        y,
        channel(luminance + 1.59602678 * cr),
        channel(luminance - 0.39176229 * cb - 0.81296764 * cr),
        channel(luminance + 2.01723214 * cb),
      );
    }
  }
  return image.encodeJpg(pixels, quality: 85);
}
