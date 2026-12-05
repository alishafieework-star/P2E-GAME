import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_favourite_games.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_preference_row.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

void main() {
  for (final width in [402.0, 320.0]) {
    for (final persian in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        final name =
            'edit-selection-${persian ? 'fa' : 'en'}-${width.toInt()}-${scale.toInt()}x';
        testWidgets('source selection parts and interactions $name', (
          tester,
        ) async {
          tester.view.physicalSize = Size(width, 1200);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final selected = <String>{'8 Ball Pool'};
          var leaderboard = true;
          var discoverable = true;
          var leaderboardChanges = 0;
          var discoveryChanges = 0;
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
                    size: Size(width, 1200),
                    textScaler: TextScaler.linear(scale),
                  ),
                  child: Scaffold(
                    body: UiIdentityScope(
                      routeName: 'edit.selection.fixture',
                      child: StatefulBuilder(
                        builder: (context, setState) => SingleChildScrollView(
                          child: RepaintBoundary(
                            key: const ValueKey('edit.selection.capture'),
                            child: ColoredBox(
                              color: SkinTheme.of(context)
                                  .valuesFor(Brightness.dark)
                                  .surfaceBase,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Padding(
                                    padding: const EdgeInsetsDirectional.all(
                                      16,
                                    ),
                                    child: ProfileFavouriteGames(
                                      elementId: 'edit.favourites',
                                      heading: persian
                                          ? 'بازی‌های موردعلاقه'
                                          : 'Favourite games',
                                      options: const [
                                        '8 Ball Pool',
                                        'Chess',
                                        'Clash Royale',
                                        'Hokm',
                                        'Clash of Clans',
                                        'Backgammon',
                                      ],
                                      selected: selected,
                                      onToggle: (option) => setState(() {
                                        if (!selected.remove(option)) {
                                          selected.add(option);
                                        }
                                      }),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsetsDirectional.all(
                                      16,
                                    ),
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: SkinTheme.of(context)
                                            .valuesFor(Brightness.dark)
                                            .surfaceContainerBase,
                                        borderRadius:
                                            BorderRadiusDirectional.circular(
                                              16,
                                            ),
                                      ),
                                      child: Column(
                                        children: [
                                          ProfilePreferenceRow(
                                            elementId: 'edit.leaderboard',
                                            kind: ProfilePreferenceKind
                                                .leaderboard,
                                            label: persian
                                                ? 'نمایش من در جدول رتبه‌بندی'
                                                : 'Show me on leaderboards',
                                            value: leaderboard,
                                            leadingIcon: const AssetAppIcon(
                                              AppIconId.leaderboard,
                                            ),
                                            onChanged: (value) => setState(() {
                                              leaderboard = value;
                                              leaderboardChanges++;
                                            }),
                                          ),
                                          ProfilePreferenceRow(
                                            elementId: 'edit.discoverable',
                                            kind: ProfilePreferenceKind
                                                .discoverability,
                                            label: persian
                                                ? 'دوستانم با نام کاربری پیدایم کنند'
                                                : 'Let friends find me by username',
                                            value: discoverable,
                                            onChanged: (value) => setState(() {
                                              discoverable = value;
                                              discoveryChanges++;
                                            }),
                                          ),
                                        ],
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
          if (!persian && scale == 1) {
            expect(
              tester
                  .getSize(
                    find.byKey(const ValueKey('edit.favourites.option.0')),
                  )
                  .height,
              36,
            );
            if (width == 402) {
              expect(
                tester.getSize(find.byType(ProfilePreferenceRow).first).height,
                60,
              );
            }
            expect(
              tester.getSize(
                find.byKey(const ValueKey('edit.leaderboard.switch.track')),
              ),
              const Size(48, 28),
            );
          }
          await captureProductEvidence(
            tester,
            find.byKey(const ValueKey('edit.selection.capture')),
            name,
            configuration: {
              'locale': persian ? 'fa' : 'en',
              'textScale': scale,
              'sourceFirstChipWidth': 89,
              'runtimeFirstChipWidth': tester
                  .getSize(
                    find.byKey(const ValueKey('edit.favourites.option.0')),
                  )
                  .width,
              'sourceNodes': ['23168:224781', '23168:224807', '23168:224808'],
              'incomplete': ['P03-SVG-02 discoverability original groups icon'],
              'scope': 'isolated selection parts; no complete Edit acceptance',
            },
          );
          await tester.tap(find.text('Chess'));
          await tester.pumpAndSettle();
          expect(selected, containsAll(['8 Ball Pool', 'Chess']));
          await tester.tap(find.byType(ProfilePreferenceRow).first);
          await tester.pumpAndSettle();
          expect(leaderboard, isFalse);
          expect(leaderboardChanges, 1);
          expect(discoverable, isTrue);
          await tester.tapAt(
            tester.getCenter(
              find.byKey(const ValueKey('edit.discoverable.switch.track')),
            ),
          );
          await tester.pumpAndSettle();
          expect(discoverable, isFalse);
          expect(discoveryChanges, 1);
          expect(leaderboardChanges, 1);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
