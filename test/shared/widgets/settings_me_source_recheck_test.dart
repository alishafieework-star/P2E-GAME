import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

void main() {
  for (final density in [1.0, 3.0]) {
    testWidgets(
      'Existing Me export matches live child artwork pixels at ${density}x',
      (tester) async {
        final live = File(
          'design/figma/2026-12-02_settings-map-projection-instances/artwork/mapme.svg',
        ).readAsStringSync();
        await tester.pumpWidget(
          MaterialApp(
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            home: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const RepaintBoundary(
                    key: ValueKey('retained'),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: AccountSourceArtwork(SettingsAccountArtwork.mapMe),
                    ),
                  ),
                  RepaintBoundary(
                    key: const ValueKey('live'),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: SvgPicture.string(live),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          final actual = await tester
              .renderObject<RenderRepaintBoundary>(
                find.byKey(const ValueKey('retained')),
              )
              .toImage(pixelRatio: density);
          final expected = await tester
              .renderObject<RenderRepaintBoundary>(
                find.byKey(const ValueKey('live')),
              )
              .toImage(pixelRatio: density);
          try {
            final a = (await actual.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            ))!.buffer.asUint8List();
            final b = (await expected.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            ))!.buffer.asUint8List();
            expect(a, contains(isNonZero));
            expect(
              listEquals(a, b),
              isTrue,
              reason: 'Whole-instance export and live child SVG must paint identical pixels',
            );
          } finally {
            actual.dispose();
            expected.dispose();
          }
        });
      },
    );
  }
}
