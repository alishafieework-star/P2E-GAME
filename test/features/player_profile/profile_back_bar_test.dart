import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_source_artwork.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_back_bar.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

void main() {
  for (final width in [402.0, 320.0]) {
    for (final rtl in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('source Back bar $width RTL=$rtl scale=$scale', (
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
                              child: ProfileBackBar(
                                elementId: 'profile.header',
                                backLabel: rtl ? 'برگشت' : 'Back',
                                notificationsLabel: rtl
                                    ? 'اعلان‌ها'
                                    : 'Notifications',
                                onBack: () => backs++,
                                onNotifications: null,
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
          final bar = tester.widget<ProfileBackBar>(
            find.byType(ProfileBackBar),
          );
          expect(bar.preferredSize.height, 64);
          expect(tester.getSize(find.byType(ProfileBackBar)), Size(width, 64));
          final back = find.byKey(const ValueKey('profile.header.back'));
          final bell = find.byKey(
            const ValueKey('profile.header.notifications'),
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
          expect(bar.onNotifications, isNull);
          await captureProductEvidence(
            tester,
            find.byKey(const ValueKey('back-bar.capture')),
            'back-bar-${rtl ? 'rtl' : 'en'}-${width.toInt()}-${scale.toInt()}x',
            configuration: {
              'sourceInstance': '23168:224890',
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
