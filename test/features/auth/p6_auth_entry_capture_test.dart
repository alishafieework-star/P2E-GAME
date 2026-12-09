import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/auth_harness.dart';

// P6 W2 row 35 / Auth Entry against Master (owner: redesign per Master):
// idle = "Authentication - Need Help" body 20433:179901 (sheet closed),
// keyboard = "Login with Phone" 20433:179857. 402×874, Dark, DPR 1.
const _state = 'after';

void main() {
  for (final locale in ['en', 'fa']) {
    testWidgets('$_state idle $locale', (tester) async {
      addTearDown(tester.view.reset);
      await pumpAuth(tester, locale: locale);
      await tester.pump(const Duration(seconds: 2));
      await _capture(tester, 'idle', locale);
    });

    testWidgets('$_state keyboard $locale', (tester) async {
      addTearDown(tester.view.reset);
      await pumpAuth(
        tester,
        locale: locale,
        keyboard: true,
        focused: true,
        raw: '09128279503',
      );
      await tester.pump(const Duration(seconds: 2));
      await _capture(tester, 'keyboard', locale);
    });
  }
}

Future<void> _capture(WidgetTester tester, String scene, String locale) async {
  expect(tester.takeException(), isNull);
  await tester.runAsync(() async {
    final view = tester.binding.renderViews.single;
    final layer = view.debugLayer! as OffsetLayer;
    final image = await layer.toImage(Offset.zero & view.size);
    try {
      final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      final directory = Directory('build/product-verification')
        ..createSync(recursive: true);
      await File('${directory.path}/p6-auth-entry-$scene-$_state-$locale.png')
          .writeAsBytes(
            bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
          );
    } finally {
      image.dispose();
    }
  });
}
