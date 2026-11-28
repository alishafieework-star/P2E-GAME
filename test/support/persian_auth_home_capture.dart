import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> capturePersianAuthHome(WidgetTester tester, String name) async {
  if (!const bool.fromEnvironment('CAPTURE_PERSIAN_AUTH_HOME')) return;
  await tester.runAsync(() async {
    final view = tester.binding.renderViews.single;
    final layer = view.debugLayer! as OffsetLayer;
    final image = await layer.toImage(Offset.zero & view.size);
    try {
      final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      final directory = Directory('build/persian-auth-home');
      await directory.create(recursive: true);
      await File('${directory.path}/$name.png').writeAsBytes(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
    } finally {
      image.dispose();
    }
  });
}
