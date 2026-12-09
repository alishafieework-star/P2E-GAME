import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/tour/tour.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'Tour paints both side borders inside the viewport in $brightness',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(402, 300);
        addTearDown(tester.view.reset);
        final boundaryKey = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            theme: AppThemeFactory.build(
              skin: productSkin,
              brightness: brightness,
            ),
            home: UiIdentityScope(
              routeName: 'test.tour-focus',
              child: Scaffold(
                body: RepaintBoundary(
                  key: boundaryKey,
                  // Grey frame; the Master blue line is 4 outside it (D-403).
                  child: const TourSpotlight(
                    hole: Rect.fromLTRB(10, 10, 392, 290),
                    radius: 25.5,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        final boundary =
            boundaryKey.currentContext!.findRenderObject()
                as RenderRepaintBoundary;
        final pixels = await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1);
          try {
            return await image.toByteData(format: ui.ImageByteFormat.rawRgba);
          } finally {
            image.dispose();
          }
        });
        expect(pixels, isNotNull);
        Color sample(int x, int y) {
          final offset = (y * 402 + x) * 4;
          return Color.fromARGB(
            pixels!.getUint8(offset + 3),
            pixels.getUint8(offset),
            pixels.getUint8(offset + 1),
            pixels.getUint8(offset + 2),
          );
        }

        final roles = productSkin.valuesFor(brightness);
        // Raster evidence is8-bit; compare exact ARGB bytes, not source floats.
        expect(sample(6, 150).toARGB32(), roles.actionAccent.toARGB32());
        expect(sample(395, 150).toARGB32(), roles.actionAccent.toARGB32());
        expect(sample(10, 150).toARGB32(), roles.outlineBase.toARGB32());
        expect(sample(391, 150).toARGB32(), roles.outlineBase.toARGB32());
        expect(tester.takeException(), isNull);
      },
    );
  }
}
