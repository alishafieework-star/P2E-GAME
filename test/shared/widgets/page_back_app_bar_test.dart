import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/page_back_app_bar.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

void main() {
  for (final width in [402.0, 320.0]) {
    for (final rtl in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('Master Back bar $width RTL=$rtl scale=$scale', (
          tester,
        ) async {
          tester.view.physicalSize = Size(width, 200);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          var backs = 0;
          await tester.pumpWidget(
            MaterialApp(
              theme: AppThemeFactory.build(
                brightness: Brightness.dark,
                skin: productSkin,
              ),
              home: Directionality(
                textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                child: MediaQuery(
                  data: MediaQueryData(
                    size: Size(width, 200),
                    textScaler: TextScaler.linear(scale),
                  ),
                  child: Scaffold(
                    body: UiIdentityScope(
                      routeName: 'back-bar.fixture',
                      child: Align(
                        alignment: AlignmentDirectional.topStart,
                        child: RepaintBoundary(
                          key: const ValueKey('back-bar.capture'),
                          child: Builder(
                            builder: (context) => ColoredBox(
                              color: SkinTheme.of(context)
                                  .valuesFor(Brightness.dark)
                                  .surfaceBase,
                              child: PageBackAppBar.notifications(
                                elementId: 'profile.header',
                                backLabel: rtl ? 'برگشت' : 'Back',
                                notificationsLabel: rtl
                                    ? 'اعلان‌ها'
                                    : 'Notifications',
                                onBack: () => backs++,
                                hasUnread: true,
                              ),
                            ),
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
          final bar = tester.widget<PageBackAppBar>(
            find.byType(PageBackAppBar),
          );
          expect(bar.preferredSize.height, 64);
          expect(tester.getSize(find.byType(PageBackAppBar)), Size(width, 64));
          final back = find.byKey(const ValueKey('profile.header.back.hit'));
          final bell = find.byKey(
            const ValueKey('profile.header.notifications.hit'),
          );
          expect(tester.getSize(back), const Size.square(48));
          expect(tester.getSize(bell), const Size.square(48));
          expect(tester.getCenter(back).dx, rtl ? width - 40 : 40);
          expect(tester.getCenter(bell).dx, rtl ? 40 : width - 40);
          final glyphs = tester
              .widgetList<AssetAppIcon>(find.byType(AssetAppIcon))
              .toList();
          expect(
            glyphs.singleWhere((icon) => icon.id == AppIconId.arrowLeft).size,
            16,
          );
          final unread = tester.widget<AccountSourceArtwork>(
            find.descendant(
              of: bell,
              matching: find.byType(AccountSourceArtwork),
            ),
          );
          expect(unread.artwork, SettingsAccountArtwork.profileUnread);
          // D-245: the bell (L1 trailing slot) stays disabled.
          expect(bar.configuration.help?.onPressed, isNull);
          await captureProductEvidence(
            tester,
            find.byKey(const ValueKey('back-bar.capture')),
            'back-bar-${rtl ? 'rtl' : 'en'}-${width.toInt()}-${scale.toInt()}x',
            configuration: {
              'sourceInstance': '18618:13169',
              'textScale': scale,
              'appearanceAuthority':
                  'EN/Dark Figma only; RTL is regression coverage',
            },
          );
          await tester.tap(back);
          await tester.pumpAndSettle();
          expect(backs, 1);
          await tester.tapAt(tester.getCenter(bell));
          await tester.pumpAndSettle();
          expect(backs, 1);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
