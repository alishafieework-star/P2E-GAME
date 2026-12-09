import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_menu_item.g.dart';

/// Bounded diagnostic: compare the existing multi-face test family with exactly
/// one real500 face. No product font/style or baseline is changed.
void main() {
  testWidgets('compare registered Outfit500 with isolated exact500 asset', (
    tester,
  ) async {
    final loader = FontLoader('SettingsDiagnostic500')
      ..addFont(
        rootBundle.load(
          'packages/p2e_design_system/assets/fonts/outfit/Outfit-500.ttf',
        ),
      );
    await loader.load();
    final images = <String, List<int>>{};
    for (final entry in {
      'registered': 'packages/p2e_design_system/Outfit',
      'single': 'SettingsDiagnostic500',
    }.entries) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 374, 56),
        Paint()..color = productSkin.dark.surfaceContainerBase,
      );
      final text = TextPainter(
        text: TextSpan(
          text: 'Your profile',
          style: SettingsMenuItemText.label(persian: false).copyWith(
            fontFamily: entry.value,
            color: productSkin.dark.onSurfaceEmphasis,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, const Offset(56, 18));
      final picture = recorder.endRecording();
      await tester.runAsync(() async {
        final rendered = await picture.toImage(374, 56);
        final pixels = await rendered.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        images[entry.key] = pixels!.buffer.asUint8List();
        final png = await rendered.toByteData(format: ui.ImageByteFormat.png);
        final directory = Directory(
          'docs/reports/setting/evidence/phase-02/font-face-diagnostic',
        )..createSync(recursive: true);
        await File('${directory.path}/${entry.key}.png')
            .writeAsBytes(png!.buffer.asUint8List());
        rendered.dispose();
      });
      picture.dispose();
      text.dispose();
    }
    final a = images['registered']!, b = images['single']!;
    final changes = Iterable<int>.generate(a.length)
        .where((i) => a[i] != b[i])
        .length;
    await tester.runAsync(
      () =>
          File(
            'docs/reports/setting/evidence/phase-02/font-face-diagnostic/result.txt',
          ).writeAsString(
            'Different RGBA bytes: $changes / ${a.length}\nNo product font weight or visual acceptance changed.\n',
          ),
    );
    expect(a.length, b.length);
  });
}
