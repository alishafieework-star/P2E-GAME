import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:mygame_p2e/app/platform/identity_camera_encoding.dart';

IdentityPixelPlane plane(List<int> bytes, int row, int pixel) =>
    IdentityPixelPlane(
      bytes: Uint8List.fromList(bytes),
      rowStride: row,
      pixelStride: pixel,
    );

void main() {
  test('three-plane padded YUV and two-plane UV preserve grayscale without stride padding artifacts', () {
    final three = IdentityPixelFrame(
      width: 2,
      height: 2,
      format: IdentityPixelFormat.yuv420,
      planes: [
        plane([16, 235, 99, 99, 81, 145, 99, 99], 4, 1),
        plane([128], 1, 1),
        plane([128], 1, 1),
      ],
    );
    final two = IdentityPixelFrame(
      width: 2,
      height: 2,
      format: IdentityPixelFormat.yuv420,
      planes: [
        plane([16, 235, 99, 99, 81, 145, 99, 99], 4, 1),
        plane([128, 128, 99, 99], 4, 2),
      ],
    );
    final a = encodeIdentityCameraFrame(three),
        b = encodeIdentityCameraFrame(two);
    expect(a, b);
    final pixels = image.decodeJpg(a)!;
    expect(pixels.width, 2);
    expect(pixels.height, 2);
    expect(pixels.getPixel(0, 0).r, lessThan(30));
    expect(pixels.getPixel(1, 0).r, greaterThan(220));
  });
  test(
    'NV21 interleaved VU produces the same encoded pixels as planar YUV',
    () {
      final nv = IdentityPixelFrame(
        width: 2,
        height: 2,
        format: IdentityPixelFormat.nv21,
        planes: [
          plane([81, 81, 81, 81, 240, 90], 2, 1),
        ],
      );
      final yuv = IdentityPixelFrame(
        width: 2,
        height: 2,
        format: IdentityPixelFormat.yuv420,
        planes: [
          plane([81, 81, 81, 81], 2, 1),
          plane([90], 1, 1),
          plane([240], 1, 1),
        ],
      );
      expect(encodeIdentityCameraFrame(nv), encodeIdentityCameraFrame(yuv));
      final pixels = image.decodeJpg(encodeIdentityCameraFrame(nv))!;
      expect(pixels.first.r, greaterThan(200));
      expect(pixels.first.b, lessThan(30));
    },
  );
  test('padded BGRA retains channel order and source dimensions', () {
    final bytes = encodeIdentityCameraFrame(
      IdentityPixelFrame(
        width: 2,
        height: 1,
        format: IdentityPixelFormat.bgra8888,
        planes: [
          plane([0, 0, 255, 255, 0, 0, 255, 255, 77, 77, 77, 77], 12, 4),
        ],
      ),
    );
    final pixels = image.decodeJpg(bytes)!;
    expect(pixels.width, 2);
    expect(pixels.height, 1);
    expect(pixels.first.r, greaterThan(220));
    expect(pixels.first.b, lessThan(30));
  });
  test('copied planes and JPEG pass-through do not alias native buffers', () {
    final original = Uint8List.fromList([255, 216, 255, 217]);
    final p = IdentityPixelPlane(bytes: original, rowStride: 4, pixelStride: 1);
    original[0] = 0;
    final output = encodeIdentityCameraFrame(
      IdentityPixelFrame(
        width: 1,
        height: 1,
        format: IdentityPixelFormat.jpeg,
        planes: [p],
      ),
    );
    expect(output.first, 255);
    output[0] = 0;
    expect(p.bytes.first, 255);
  });
  test('malformed buffers/dimensions/strides fail rather than send fabricated black frames', () {
    for (final f in [
      IdentityPixelFrame(
        width: 0,
        height: 1,
        format: IdentityPixelFormat.yuv420,
        planes: [],
      ),
      IdentityPixelFrame(
        width: 2,
        height: 2,
        format: IdentityPixelFormat.yuv420,
        planes: [
          plane([0], 1, 1),
        ],
      ),
      IdentityPixelFrame(
        width: 2,
        height: 2,
        format: IdentityPixelFormat.yuv420,
        planes: [
          plane([0], 2, 1),
          plane([0], 1, 1),
          plane([0], 1, 1),
        ],
      ),
      IdentityPixelFrame(
        width: 2,
        height: 1,
        format: IdentityPixelFormat.bgra8888,
        planes: [
          plane([0, 0, 0, 0], 4, 4),
        ],
      ),
      IdentityPixelFrame(
        width: 1,
        height: 1,
        format: IdentityPixelFormat.jpeg,
        planes: [
          plane([0, 0, 0, 0], 4, 1),
        ],
      ),
    ]) {
      expect(() => encodeIdentityCameraFrame(f), throwsFormatException);
    }
  });
}
