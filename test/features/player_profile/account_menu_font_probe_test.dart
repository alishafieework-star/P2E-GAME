import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_menu_item.g.dart';

/// Diagnostic label-only renders. These are not alternate product styles.
/// Never change the source500 token merely to select the closest probe image.
void main() {
  final output = Platform.environment['SETTINGS_CAPTURE_DIR'];
  if (output == null || output.isEmpty) {
    test(
      'Settings font probe is opt-in',
      () {},
      skip: 'Capture output required.',
    );
    return;
  }
  for (final weight in [
    FontWeight.w400,
    FontWeight.w500,
    FontWeight.w600,
    FontWeight.w700,
  ]) {
    testWidgets('probe bundled Outfit ${weight.value}', (tester) async {
      final roles = productSkin.valuesFor(Brightness.dark);
      final painter = TextPainter(
        text: TextSpan(
          text: 'Your profile',
          style: SettingsMenuItemText.label(persian: false)
              .copyWith(color: roles.onSurfaceEmphasis, fontWeight: weight),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 300);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 374, 56),
        Paint()..color = roles.surfaceContainerBase,
      );
      painter.paint(canvas, const Offset(56, 18));
      final picture = recorder.endRecording();
      try {
        await tester.runAsync(() async {
          final image = await picture.toImage(374, 56);
          try {
            final bytes = (await image.toByteData(
              format: ui.ImageByteFormat.png,
            ))!;
            final directory = Directory('$output/font-probe');
            await directory.create(recursive: true);
            await File('${directory.path}/outfit-${weight.value}.png')
                .writeAsBytes(
                  bytes.buffer.asUint8List(
                    bytes.offsetInBytes,
                    bytes.lengthInBytes,
                  ),
                );
            await File('${directory.path}/outfit-${weight.value}.json')
                .writeAsString(
                  const JsonEncoder.withIndent('  ').convert({
                    'fontFamily': painter.text!.style!.fontFamily,
                    'weight': weight.value,
                    'fontSize': painter.text!.style!.fontSize,
                    'lineHeight': painter.text!.style!.height,
                    'letterSpacing': painter.text!.style!.letterSpacing,
                    'layoutWidth': painter.width,
                    'layoutHeight': painter.height,
                    'diagnosticOnly': true,
                    'sourceDeclaredWeight': 500,
                  }),
                );
          } finally {
            image.dispose();
          }
        });
      } finally {
        picture.dispose();
        painter.dispose();
      }
    });
  }
}
