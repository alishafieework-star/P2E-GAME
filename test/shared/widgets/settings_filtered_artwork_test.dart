import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

void main() {
  for (final artwork in [
    SettingsAccountArtwork.mapPin,
    SettingsAccountArtwork.mapPreviewPin,
  ]) {
    for (final density in [1.0, 3.0]) {
      testWidgets(
        '${artwork.name} paints exact source pixels including shadow at ${density}x',
        (tester) async {
          tester.view.physicalSize = const Size(800, 800);
          tester.view.devicePixelRatio = density;
          addTearDown(tester.view.reset);
          const capture = ValueKey('filtered.artwork.capture');
          await tester.pumpWidget(
            MaterialApp(
              theme: AppThemeFactory.build(
                brightness: Brightness.dark,
                skin: productSkin,
              ),
              home: Center(
                child: RepaintBoundary(
                  key: capture,
                  child: SizedBox(
                    width: artwork.width,
                    height: artwork.height,
                    child: AccountSourceArtwork(artwork),
                  ),
                ),
              ),
            ),
          );
          final asset = AssetImage(
            artwork.rasterAssetPath!,
            package: 'p2e_design_system',
          );
          final key = await asset.obtainKey(
            ImageConfiguration(devicePixelRatio: density),
          );
          expect(key.scale, density);
          await tester.runAsync(
            () => precacheImage(asset, tester.element(find.byKey(capture))),
          );
          await tester.pump();
          final actual = tester.widget<Image>(find.byType(Image));
          expect(actual.excludeFromSemantics, isTrue);
          expect(actual.width, artwork.width);
          expect(actual.height, artwork.height);
          await tester.runAsync(() async {
            final bytes = await rootBundle.load(key.name);
            final codec = await ui.instantiateImageCodec(
              bytes.buffer.asUint8List(
                bytes.offsetInBytes,
                bytes.lengthInBytes,
              ),
            );
            final frame = await codec.getNextFrame();
            final rendered = await tester
                .renderObject<RenderRepaintBoundary>(find.byKey(capture))
                .toImage(pixelRatio: density);
            try {
              expect(rendered.width, frame.image.width);
              expect(rendered.height, frame.image.height);
              final expected = (await frame.image.toByteData(
                format: ui.ImageByteFormat.rawRgba,
              ))!.buffer.asUint8List();
              final painted = (await rendered.toByteData(
                format: ui.ImageByteFormat.rawRgba,
              ))!.buffer.asUint8List();
              expect(
                listEquals(expected, painted),
                isTrue,
                reason: 'Original source PNG pixels must survive the AppIcon renderer unchanged.',
              );
              final shadowPixel =
                  ((28 * density).round() * rendered.width +
                      (7 * density).round()) *
                  4;
              expect(
                painted[shadowPixel + 3],
                greaterThan(0),
                reason: 'The source shadow outside the disc must be painted.',
              );
            } finally {
              rendered.dispose();
              frame.image.dispose();
              codec.dispose();
            }
          });
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
