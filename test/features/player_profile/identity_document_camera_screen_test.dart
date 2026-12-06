import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:mygame_p2e/features/player_profile/src/presentation/identity_document_camera_screen.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/identity_document_camera_surface.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

void main() {
  for (final kind in IdentityCameraDocumentVisual.values) {
    for (final scale in [1.0, 2.0]) {
      for (final rtl in [false, true]) {
        testWidgets('source document camera $kind at ${scale}x RTL=$rtl', (
          tester,
        ) async {
          tester.view.physicalSize = Size(
            scale == 1 ? 402 : 320,
            scale == 1 ? 874 : 640,
          );
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          var close = 0, flash = 0, gallery = 0, capture = 0;
          final id = kind == IdentityCameraDocumentVisual.front
              ? 'front-camera'
              : 'back-camera';
          await tester.pumpWidget(
            MaterialApp(
              theme: AppThemeFactory.build(
                brightness: Brightness.dark,
                skin: productSkin,
              ),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: MediaQuery(
                data: MediaQueryData(
                  padding: const EdgeInsets.fromLTRB(0, 54, 0, 34),
                  textScaler: TextScaler.linear(scale),
                ),
                child: Directionality(
                  textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                  child: UiIdentityScope(
                    routeName: 'identity.document-camera.fixture',
                    child: RepaintBoundary(
                      key: const ValueKey('camera.surface.capture'),
                      child: IdentityDocumentCameraScreen(
                        kind: kind,
                        document: IdentityDocumentVisual.nationalCard,
                        preview: const ColoredBox(color: Colors.blueGrey),
                        onClose: () => close++,
                        onFlash: () => flash++,
                        onGallery: () => gallery++,
                        onCapture: () => capture++,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          if (scale == 1 && !rtl) {
            final guide = tester.getRect(
              find.byKey(const ValueKey('identity.camera.guide')),
            );
            expect(guide.left, 32);
            expect(guide.top, closeTo(304.005, .01));
            expect(guide.width, 338);
            expect(guide.height, 214);
            final shutter = tester.getRect(
              find.byKey(ValueKey('account.identity.$id.capture')),
            );
            expect(shutter, const Rect.fromLTWH(165, 768, 72, 72));
            await captureProductEvidence(
              tester,
              find.byKey(const ValueKey('camera.surface.capture')),
              'phase08-$id',
              configuration: {
                'source': kind == IdentityCameraDocumentVisual.front
                    ? '23168:227129'
                    : '23168:227179',
                'scope': 'isolated original overlay on explicit solid diagnostic preview; no Figma sample document/scene or native camera claim',
              },
            );
            final pixels = image.decodePng(
              File('build/product-verification/phase08-$id.png')
                  .readAsBytesSync(),
            )!;
            final inside = pixels.getPixel(200, 410),
                outside = pixels.getPixel(10, 410);
            expect(outside.r, lessThan(inside.r / 2));
            expect(outside.g, lessThan(inside.g / 2));
            expect(outside.b, lessThan(inside.b / 2));
          }
          await tester.tap(
            find.byKey(ValueKey('account.identity.$id.capture')),
          );
          await tester.tap(
            find.byKey(ValueKey('account.identity.$id.gallery')),
          );
          await tester.tap(find.byKey(ValueKey('account.identity.$id.flash')));
          await tester.tap(find.byKey(ValueKey('account.identity.$id.close')));
          expect([capture, gallery, flash, close], [1, 1, 1, 1]);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
