import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/account_menu_avatar.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_identity_block.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_stats_card.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

void main() {
  for (final width in [402.0, 320.0]) {
    for (final persian in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        final locale = persian ? 'fa' : 'en';
        final name = 'profile-parts-$locale-${width.toInt()}-${scale.toInt()}x';
        testWidgets('source geometry and capture $name', (tester) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          const capture = ValueKey('profile.parts.capture');
          await tester.pumpWidget(
            MaterialApp(
              theme: AppThemeFactory.build(
                brightness: Brightness.dark,
                skin: productSkin,
              ),
              home: Directionality(
                textDirection: persian ? TextDirection.rtl : TextDirection.ltr,
                child: MediaQuery(
                  data: MediaQueryData(
                    size: Size(width, 900),
                    textScaler: TextScaler.linear(scale),
                  ),
                  child: Scaffold(
                    body: UiIdentityScope(
                      routeName: 'profile.parts.fixture',
                      child: Align(
                        alignment: AlignmentDirectional.topStart,
                        child: RepaintBoundary(
                          key: capture,
                          child: Builder(
                            builder: (context) => ColoredBox(
                              color: SkinTheme.of(context)
                                  .valuesFor(Brightness.dark)
                                  .surfaceBase,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ProfileIdentityBlock(
                                    elementId: 'profile.identity',
                                    avatar: AccountMenuAvatar(
                                      elementId: 'profile.avatar',
                                      initial: persian ? 'آ' : 'A',
                                      usage: AccountMenuAvatarUsage.profile,
                                    ),
                                    username: '@ardeshir_r',
                                    memberSince: persian
                                        ? 'عضو از اکتبر ۲۰۲۶'
                                        : 'Member since Oct 2026',
                                  ),
                                  Padding(
                                    padding: const EdgeInsetsDirectional.all(
                                      16,
                                    ),
                                    child: ProfileStatsCard(
                                      elementId: 'profile.stats',
                                      level: (
                                        label: persian ? 'سطح' : 'Level',
                                        value: persian ? '۱۱' : '11',
                                      ),
                                      points: (
                                        label: persian ? 'امتیاز' : 'Points',
                                        value: persian ? '۱۲٬۴۵۰' : '12,450',
                                      ),
                                      coins: (
                                        label: persian ? 'سکه' : 'Coins',
                                        value: persian ? '۱٬۴۵۰' : '1,450',
                                      ),
                                    ),
                                  ),
                                ],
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
          expect(tester.takeException(), isNull);
          expect(
            tester.getSize(find.byType(AccountMenuAvatar)),
            const Size.square(96),
          );
          if (!persian && scale == 1) {
            expect(
              tester.getSize(find.byType(ProfileIdentityBlock)).height,
              164,
            );
            expect(
              tester.getSize(find.byType(ProfileStatsCard)),
              Size(width - 32, 70),
            );
            final avatarStyle = tester.widget<Text>(find.text('A')).style!;
            expect(avatarStyle.fontSize, 24);
            expect(avatarStyle.height, 30 / 24);
            expect(avatarStyle.letterSpacing, -.96);
            final memberStyle = tester
                .widget<Text>(find.text('Member since Oct 2026'))
                .style!;
            expect(
              memberStyle.color,
              SkinTheme.of(tester.element(find.byType(ProfileIdentityBlock)))
                  .valuesFor(Brightness.dark)
                  .color('On Surface/Muted'),
            );
          }
          final levelCenter = tester
              .getCenter(find.text(persian ? 'سطح' : 'Level'))
              .dx;
          final coinsCenter = tester
              .getCenter(find.text(persian ? 'سکه' : 'Coins'))
              .dx;
          if (levelCenter == coinsCenter) {
            expect(
              tester.getTopLeft(find.text(persian ? 'سطح' : 'Level')).dy,
              lessThan(
                tester.getTopLeft(find.text(persian ? 'سکه' : 'Coins')).dy,
              ),
            );
          } else {
            expect(levelCenter < coinsCenter, !persian);
          }
          expect(
            tester.getSize(find.text(persian ? '۱۲٬۴۵۰' : '12,450')).height,
            closeTo(26 * scale, .01),
          );
          final identities = tester.widgetList<ElementIdentity>(
            find.byType(ElementIdentity),
          );
          expect(
            identities.map((w) => w.variantId),
            containsAll(['23168:224352', '23168:224353', '23168:224368']),
          );
          for (final identity in identities) {
            expect(identity.resolved.toString(), isNot(contains('ardeshir')));
          }
          await captureProductEvidence(
            tester,
            find.byKey(capture),
            name,
            configuration: {
              'locale': locale,
              'textScale': scale,
              'sourceOriginY': 118,
              'sourceNodes': ['23168:224352', '23168:224368'],
              'scope':
                  'isolated Profile parts; no full-screen visual acceptance',
            },
          );
        });
      }
    }
  }
}
