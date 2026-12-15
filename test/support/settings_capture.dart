import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Review capture for the Settings Persian program (docs/RTL/setting). Opt-in:
/// `--dart-define=CAPTURE_SETTINGS=true`; PNGs go to `build/settings-fa/`.
/// Not a golden: it is compared by eye with the Figma FA frame.
Future<void> captureSettings(WidgetTester tester, String name) async {
  if (!const bool.fromEnvironment('CAPTURE_SETTINGS')) return;
  await tester.runAsync(() async {
    final view = tester.binding.renderViews.single;
    final layer = view.debugLayer! as OffsetLayer;
    final image = await layer.toImage(Offset.zero & view.size);
    try {
      final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      final directory = Directory('build/settings-fa')
        ..createSync(recursive: true);
      await File('${directory.path}/$name.png').writeAsBytes(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
    } finally {
      image.dispose();
    }
  });
}
