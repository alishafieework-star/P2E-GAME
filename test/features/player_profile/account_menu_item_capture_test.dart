import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_item.dart';
import 'package:p2e_design_system/design_system.dart';

/// Opt-in rendered evidence, not a product golden or an automatic visual pass.
/// Bundled fonts are loaded by test/flutter_test_config.dart.
void main() {
  final output = Platform.environment['SETTINGS_CAPTURE_DIR'];
  if (output == null || output.isEmpty) {
    test(
      'Settings row image capture is opt-in',
      () {},
      skip: 'Run tool/settings/run_phase01_checks.ps1 to capture evidence.',
    );
    return;
  }

  final directory = Directory(output);
  for (final width in [374.0, 700.0]) {
    for (final direction in TextDirection.values) {
      for (final scale in [1.0, 2.0]) {
        final locale = direction == TextDirection.rtl ? 'fa' : 'en';
        final caseId = '$locale-${width.toInt()}-${scale.toInt()}x';
        testWidgets('capture Account row $caseId', (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, 600);
          addTearDown(tester.view.reset);
          final boundaryKey = GlobalKey();
          await tester.pumpWidget(
            MaterialApp(
              theme: AppThemeFactory.build(
                brightness: Brightness.dark,
                skin: productSkin,
              ),
              home: MediaQuery(
                data: MediaQueryData(
                  size: Size(width, 600),
                  textScaler: TextScaler.linear(scale),
                  disableAnimations: true,
                ),
                child: Directionality(
                  textDirection: direction,
                  child: Scaffold(
                    body: UiIdentityScope(
                      routeName: 'account.menu',
                      child: Align(
                        alignment: AlignmentDirectional.topStart,
                        child: RepaintBoundary(
                          key: boundaryKey,
                          child: Builder(
                            builder: (context) {
                              final roles = SkinTheme.of(context)
                                  .valuesFor(Brightness.dark);
                              // Source crop includes the first row's parent
                              // top corners and the page behind them. This is
                              // fixture context, not styling in the widget.
                              return ColoredBox(
                                color: roles.surfaceBase,
                                child: ClipRRect(
                                  borderRadius:
                                      const BorderRadiusDirectional.only(
                                        topStart: Radius.circular(26),
                                        topEnd: Radius.circular(26),
                                      ),
                                  child: Material(
                                    color: roles.surfaceContainerBase,
                                    child: SizedBox(
                                      width: width,
                                      child: AccountMenuItem(
                                        elementId: 'account.menu.profile',
                                        label: locale == 'en'
                                            ? 'Your profile'
                                            : 'نمایهٔ شما',
                                        leadingIcon: const AssetAppIcon(
                                          AppIconId.person,
                                        ),
                                        onPressed: () {},
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(boundaryKey),
          );
          final logicalSize = boundary.size;
          if (locale == 'en' && scale == 1) {
            expect(logicalSize.height, 56);
          }
          await tester.runAsync(() async {
            await directory.create(recursive: true);
            final image = await boundary.toImage(pixelRatio: 1);
            try {
              final data = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              expect(data, isNotNull);
              final capturedBytes = data!;
              await File('${directory.path}/$caseId.png').writeAsBytes(
                capturedBytes.buffer.asUint8List(
                  capturedBytes.offsetInBytes,
                  capturedBytes.lengthInBytes,
                ),
              );
              await File('${directory.path}/$caseId.json').writeAsString(
                const JsonEncoder.withIndent('  ').convert({
                  'caseId': caseId,
                  'widget': 'AccountMenuItem',
                  'elementId': 'account.menu.profile',
                  'locale': locale,
                  'direction': direction.name,
                  'theme': 'dark',
                  'skin': 'product',
                  'textScale': scale,
                  'devicePixelRatio': 1,
                  'width': logicalSize.width,
                  'height': logicalSize.height,
                  'fonts': ['Outfit', 'Vazirmatn'],
                  'sourceNode': '23168:224146',
                  'directSourcePair':
                      locale == 'en' && scale == 1 && width == 374,
                  'visualVerdict': 'requires_source_comparison',
                  'capturedAtUtc': DateTime.now().toUtc().toIso8601String(),
                }),
              );
            } finally {
              image.dispose();
            }
          });
        });
      }
    }
  }
}
