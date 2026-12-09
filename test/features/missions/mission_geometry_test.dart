import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_category_tile.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_ready_card.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_task_carousel.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_receipt.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/widgets/quest_progress.dart'
    show QuestStepReward;

void main() {
  testWidgets('four-row source receipt is190px and values align to the end', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _host(
        const MissionReceipt(
          rows: [
            (label: 'Quest', value: 'Canyon Master'),
            (label: 'Steps', value: '5 / 5'),
            (label: 'Tokens', value: '+80 T'),
            (label: 'Completed', value: '17 Nov 2026 · 18:20'),
          ],
          reward: '300 pts',
          rewardLabel: 'Final reward',
        ),
      ),
    );
    await tester.pump();
    expect(tester.getSize(find.byType(MissionReceipt)), const Size(370, 190));
    expect(tester.getTopRight(find.text('5 / 5')).dx, closeTo(366, .1));
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'manual task carousel supports server count changes and taller cards',
    (tester) async {
      Widget carousel(int count) => _host(
        MissionTaskCarousel(
          elementId: 'missions.geometry.carousel',
          presentation: MissionTaskCarouselPresentation.ready,
          children: [
            for (var i = 0; i < count; i++)
              SizedBox(height: 320 + i * 10.0, child: Text('Quest $i')),
          ],
        ),
      );
      await tester.pumpWidget(carousel(5));
      await tester.pumpAndSettle();
      expect(
        tester.widget<AppPageIndicator>(find.byType(AppPageIndicator)).count,
        5,
      );
      await tester.fling(find.byType(PageView), const Offset(-700, 0), 1600);
      await tester.pumpAndSettle();
      expect(
        tester.widget<AppPageIndicator>(find.byType(AppPageIndicator)).index,
        greaterThan(0),
      );
      await tester.pumpWidget(carousel(1));
      await tester.pumpAndSettle();
      final dots = tester.widget<AppPageIndicator>(
        find.byType(AppPageIndicator),
      );
      expect(dots.count, 1);
      expect(dots.index, 0);
      expect(tester.getSize(find.byType(PageView)).height, 320);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('source category and ready-card dimensions at 402', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _host(
        const Column(
          children: [
            SizedBox(
              width: 179,
              child: MissionCategoryTile(
                elementId: 'missions.geometry.category',
                title: 'Games',
                detail: '12 missions • 2 quest',
                progress: .42,
                rewards: '+640 pts',
                tokens: '+120 T',
                badge: '4',
              ),
            ),
            MissionReadyQuestCard(
              elementId: 'missions.geometry.quest',
              icon: NetworkImage('https://example.test/icon.png'),
              gameName: 'Clash Royal',
              creator: 'Supercell',
              rewards: [
                QuestStepReward(amount: '+250', unit: 'pts'),
                QuestStepReward(amount: '+500', unit: 'pts'),
                QuestStepReward(amount: '1,000', unit: 'pts'),
              ],
              completed: 2,
              started: true,
              status: 'Completed 2 of 3',
              earned: '1,750',
              possible: '1,750',
              unit: 'pts',
              actionLabel: 'Claim Reward',
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(
      tester.getSize(find.byType(MissionCategoryTile)),
      const Size(179, 182),
    );
    // Mission source is312px; the list variant adds12px inter-card spacing.
    expect(tester.getSize(find.byType(MissionReadyQuestCard)).height, 324);
    expect(tester.takeException(), isNull);
  });

  for (final brightness in Brightness.values) {
    for (final rtl in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'category grows without clipping $brightness rtl=$rtl scale=$scale',
          (tester) async {
            await tester.binding.setSurfaceSize(const Size(320, 874));
            addTearDown(() => tester.binding.setSurfaceSize(null));
            await tester.pumpWidget(
              _host(
                const SizedBox(
                  width: 138,
                  child: MissionCategoryTile(
                    elementId: 'missions.geometry.status',
                    title: 'Surveys',
                    detail: '',
                    completed: '11',
                    total: '58',
                    outOf: 'out of',
                    rewards: '+235 pts',
                    tokens: '+30 T',
                    badge: '2',
                    progress: .19,
                  ),
                ),
                brightness: brightness,
                rtl: rtl,
                scale: scale,
              ),
            );
            await tester.pump();
            expect(tester.takeException(), isNull);
            expect(tester.getSize(find.byType(MissionCategoryTile)).width, 138);
            expect(
              tester.getSize(find.byType(MissionCategoryTile)).height,
              greaterThanOrEqualTo(188),
            );
          },
        );
      }
    }
  }
}

Widget _host(
  Widget child, {
  Brightness brightness = Brightness.dark,
  bool rtl = false,
  double scale = 1,
}) => MaterialApp(
  theme: AppThemeFactory.build(brightness: brightness, skin: productSkin),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(
      context,
    ).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true),
    child: child!,
  ),
  home: Directionality(
    textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
    child: UiIdentityScope(
      routeName: 'mission.geometry',
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsetsDirectional.all(MissionMetrics.pageInset),
          child: SingleChildScrollView(child: child),
        ),
      ),
    ),
  ),
);
