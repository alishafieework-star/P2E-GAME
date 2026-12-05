import 'dart:typed_data';

import 'package:image/image.dart' as image;
import 'package:zxing2/qrcode.dart' as zxing;

/// Independent optical verification. This file and its decoder dependency are
/// test/tool-only: production renders the backend PNG without reconstructing it.
String decodeQrRaster(image.Image raster) {
  final pixels = Int32List(raster.width * raster.height);
  for (final pixel in raster) {
    final alpha = pixel.a.toInt();
    int whiteComposite(num value) =>
        (value.toInt() * alpha + 255 * (255 - alpha)) ~/ 255;
    pixels[pixel.y * raster.width + pixel.x] =
        (255 << 24) |
        (whiteComposite(pixel.r) << 16) |
        (whiteComposite(pixel.g) << 8) |
        whiteComposite(pixel.b);
  }
  final source = zxing.RGBLuminanceSource(raster.width, raster.height, pixels);
  return zxing.QRCodeReader()
      .decode(zxing.BinaryBitmap(zxing.HybridBinarizer(source)))
      .text;
}

String decodeQrPng(Uint8List bytes) {
  final raster = image.decodePng(bytes);
  if (raster == null) throw const FormatException('Expected PNG raster');
  return decodeQrRaster(raster);
}
