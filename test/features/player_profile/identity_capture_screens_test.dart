import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:mygame_p2e/features/player_profile/src/presentation/identity_capture_screens.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/identity_capture_surfaces.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

Widget host(Widget child, {double scale = 1, bool rtl = false}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: AppThemeFactory.build(brightness: Brightness.dark, skin: productSkin),
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: MediaQuery(
    data: MediaQueryData(
      padding: const EdgeInsets.fromLTRB(0, 54, 0, 12),
      textScaler: TextScaler.linear(scale),
    ),
    child: Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: UiIdentityScope(
        routeName: 'identity.capture.fixture',
        child: RepaintBoundary(
          key: const ValueKey('identity.capture.surface'),
          child: child,
        ),
      ),
    ),
  ),
);

Finder button(String id) =>
    find.byWidgetPredicate((w) => w is AppButton && w.elementId == id);

void main() {
  // Deliberate display-only test photograph. No Figma portrait/card, real user
  // identity or native-camera/backend acceptance is represented by this image.
  final pixels = image.Image(width: 318, height: 200);
  for (var y = 0; y < pixels.height; y++) {
    for (var x = 0; x < pixels.width; x++) {
      pixels.setPixelRgb(x, y, x % 256, y, 100);
    }
  }
  final jpeg = Uint8List.fromList(image.encodeJpg(pixels));
  testWidgets(
    'private review image leaves the shared image cache when the view is removed',
    (tester) async {
      final provider = MemoryImage(jpeg);
      await tester.pumpWidget(
        host(
          IdentityFrontReviewScreen(
            jpeg: jpeg,
            onBack: () {},
            onContinue: () {},
            onRetake: () {},
            hasUnread: false,
          ),
        ),
      );
      await tester.runAsync(
        () => precacheImage(
          provider,
          tester.element(find.byType(IdentityCapturedPhoto)),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        (await tester.runAsync(
          () => provider.obtainCacheStatus(
            configuration: ImageConfiguration.empty,
          ),
        ))!.tracked,
        isTrue,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final status = await tester.runAsync(
        () =>
            provider.obtainCacheStatus(configuration: ImageConfiguration.empty),
      );
      expect(status!.tracked, isFalse);
    },
  );
  for (final kind in ['front-tips', 'front-review', 'selfie-tips']) {
    for (final scale in [1.0, 2.0]) {
      for (final rtl in [false, true]) {
        testWidgets(
          '$kind source geometry, actions and scrolling at ${scale}x RTL=$rtl',
          (tester) async {
            tester.view.physicalSize = Size(
              scale == 1 ? 402 : 320,
              scale == 1 ? 874 : 640,
            );
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            var primary = 0, secondary = 0, back = 0;
            final surface = kind == 'front-review'
                ? IdentityFrontReviewScreen(
                    jpeg: jpeg,
                    onBack: () => back++,
                    onContinue: () => primary++,
                    onRetake: () => secondary++,
                    hasUnread: true,
                  )
                : IdentityCaptureInstructionScreen(
                    kind: kind == 'front-tips'
                        ? IdentityCaptureInstructionKind.front
                        : IdentityCaptureInstructionKind.selfie,
                    onBack: () => back++,
                    onContinue: () => primary++,
                    onGallery: () => secondary++,
                    hasUnread: true,
                  );
            await tester.pumpWidget(host(surface, scale: scale, rtl: rtl));
            await tester.pumpAndSettle();
            if (kind != 'selfie-tips') {
              final ImageProvider provider = kind == 'front-tips'
                  ? AssetImage(
                      SettingsAccountArtwork.kycIntroCard.rasterAssetPath!,
                      package: 'p2e_design_system',
                    )
                  : MemoryImage(jpeg);
              await tester.runAsync(
                () => precacheImage(
                  provider,
                  tester.element(find.byType(RepaintBoundary).last),
                ),
              );
              await tester.pumpAndSettle();
              expect(
                tester.widget<RawImage>(find.byType(RawImage)).image,
                isNotNull,
              );
            }
            if (scale == 1 && !rtl) {
              final hero = switch (kind) {
                'front-tips' => find.byType(IdentityFrontTipsHero),
                'selfie-tips' => find.byType(IdentitySelfieTipsHero),
                _ => find.byType(IdentityCapturedPhoto),
              };
              expect(
                tester.getTopLeft(hero).dy,
                closeTo(kind == 'selfie-tips' ? 146.01 : 134.01, .01),
              );
              expect(
                tester.getSize(hero).height,
                kind == 'front-tips'
                    ? 200
                    : kind == 'selfie-tips'
                    ? 210
                    : 240,
              );
              final primaryBounds = tester.getRect(
                button('account.identity.$kind.primary'),
              );
              expect(primaryBounds.left, 16);
              expect(primaryBounds.right, 386);
              expect(primaryBounds.bottom, kind == 'selfie-tips' ? 850 : 796);
              if (kind == 'front-review') {
                final media = tester.getRect(find.byType(RawImage));
                expect(media.left, 42);
                expect(media.top, closeTo(158.01, .001));
                expect(media.width, 318);
                expect(media.height, 200);
              }
              await captureProductEvidence(
                tester,
                find.byKey(const ValueKey('identity.capture.surface')),
                'phase08-$kind',
                configuration: {
                  'source': kind == 'front-tips'
                      ? '23168:227083'
                      : kind == 'front-review'
                      ? '23168:227131'
                      : '23168:227181',
                  'scope': 'isolated source composition; synthetic actual-media slot for Review; no live camera/server route',
                  'selfiePoseOrder': 'owner centre-left-right, source right-left corrected under D315',
                },
              );
            }
            await tester.ensureVisible(
              button('account.identity.$kind.primary'),
            );
            await tester.tap(button('account.identity.$kind.primary'));
            await tester.pumpAndSettle();
            expect(primary, 1);
            if (kind != 'selfie-tips') {
              await tester.ensureVisible(
                button('account.identity.$kind.secondary'),
              );
              await tester.tap(button('account.identity.$kind.secondary'));
              await tester.pumpAndSettle();
              expect(secondary, 1);
            } else {
              expect(
                find.text(
                  'Hold your phone at eye level. We will ask you to look straight ahead, then turn your head left and right.',
                ),
                findsOneWidget,
              );
            }
            await tester.tap(
              find.byKey(ValueKey('account.identity.$kind.app-bar.back.hit')),
            );
            expect(back, 1);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
  testWidgets(
    'busy review disables upload/retake but permits owning coordinator cancellation',
    (tester) async {
      var actions = 0, cancellations = 0;
      await tester.pumpWidget(
        host(
          IdentityFrontReviewScreen(
            jpeg: jpeg,
            onBack: () => cancellations++,
            onContinue: () => actions++,
            onRetake: () => actions++,
            hasUnread: false,
            busy: true,
          ),
        ),
      );
      await tester.pump();
      expect(
        tester
            .widget<AppButton>(button('account.identity.front-review.primary'))
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<AppButton>(
              button('account.identity.front-review.secondary'),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(
        find.byKey(
          const ValueKey('account.identity.front-review.app-bar.back.hit'),
        ),
      );
      expect(actions, 0);
      expect(cancellations, 1);
      expect(tester.takeException(), isNull);
    },
  );
}
