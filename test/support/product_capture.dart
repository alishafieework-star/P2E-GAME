import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Product evidence is a source-review artifact, never a replacement for the
/// caller's geometry/interaction assertions or an automatically approved golden.
Future<void> captureProductEvidence(
  WidgetTester tester,
  Finder finder,
  String name, {
  required Map<String, Object?> configuration,
}) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(finder);
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    try {
      final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      final directory = Directory('build/product-verification')
        ..createSync(recursive: true);
      await File('${directory.path}/$name.png').writeAsBytes(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      await File('${directory.path}/$name.json').writeAsString(
        const JsonEncoder.withIndent('  ').convert({
          ...configuration,
          'width': image.width,
          'height': image.height,
          'dpr': 1,
          'visualVerdict': 'requires source comparison; not a golden baseline',
        }),
      );
    } finally {
      image.dispose();
    }
  });
}
