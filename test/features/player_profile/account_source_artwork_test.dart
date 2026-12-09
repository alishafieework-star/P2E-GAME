import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

void main() {
  testWidgets(
    'every original Account artwork paints at native geometry with its canonical SVG retained',
    (tester) async {
      tester.view.physicalSize = const Size(700, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final artwork in SettingsAccountArtwork.values) {
        final svg = await rootBundle.loadString(
          'packages/p2e_design_system/${artwork.assetPath}',
        );
        expect(
          svg,
          contains('<svg'),
          reason: 'Canonical ${artwork.name} SVG remains packaged.',
        );
        final boundary = GlobalKey();
        final icon = AccountSourceArtwork(artwork);
        expect(identical(icon.forControl(AppIconStyle.fill), icon), isTrue);
        expect(identical(icon.forControl(AppIconStyle.outline), icon), isTrue);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            home: Scaffold(
              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: RepaintBoundary(
                  key: boundary,
                  child: SizedBox(
                    width: artwork.width,
                    height: artwork.height,
                    child: icon,
                  ),
                ),
              ),
            ),
          ),
        );
        if (artwork.rasterAssetPath case final asset?) {
          await tester.runAsync(
            () => precacheImage(
              AssetImage(asset, package: 'p2e_design_system'),
              boundary.currentContext!,
            ),
          );
        }
        await tester.pumpAndSettle();
        expect(
          tester.getSize(find.byType(AccountSourceArtwork)),
          Size(artwork.width, artwork.height),
        );
        final pixels = await tester.runAsync(() async {
          final image =
              await (boundary.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary)
                  .toImage();
          try {
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            );
            return bytes!.buffer.asUint8List(
              bytes.offsetInBytes,
              bytes.lengthInBytes,
            );
          } finally {
            image.dispose();
          }
        });
        var ink = 0;
        for (var alpha = 3; alpha < pixels!.length; alpha += 4) {
          if (pixels[alpha] > 0) ink++;
        }
        expect(
          ink,
          greaterThan(0),
          reason: 'Original ${artwork.name} must render actual pixels',
        );
        expect(tester.takeException(), isNull, reason: artwork.name);
      }
    },
  );
}
