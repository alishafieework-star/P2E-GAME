import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/widgets/quest_progress.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_reward_button.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';

void main() {
  testWidgets('gift source slot keeps the complete CTA surface width', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(brightness: Brightness.dark),
        home: UiIdentityScope(
          routeName: 'test.ready',
          child: Scaffold(
            body: Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(
                width: 338,
                child: MissionRewardButton(
                  elementId: 'test.ready.claim',
                  label: 'Claim Reward',
                  adornment: MissionRewardButtonAdornment.gift,
                  onPressed: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final fill = find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).gradient != null,
    );
    expect(tester.getSize(fill), const Size(338, 36));
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'Mission fills once and schedules no recurring animation afterward',
    (tester) async {
      final boundary = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemeFactory.build(brightness: Brightness.dark),
          home: UiIdentityScope(
            routeName: 'test.ready',
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(
                width: 306,
                child: RepaintBoundary(
                  key: boundary,
                  child: QuestProgress(
                    elementId: 'test.ready.track',
                    presentation: QuestProgressPresentation.mission,
                    rewards: [
                      QuestStepReward(amount: '+250', unit: 'pts'),
                      QuestStepReward(amount: '+500', unit: 'pts'),
                      QuestStepReward(amount: '1,000', unit: 'pts'),
                    ],
                    completed: 3,
                    started: true,
                    semanticLabel: 'Completed 2 of 3',
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 8),
      );
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(tester.takeException(), isNull);
      final expected = HomePaints.progressSegmentDone.resolve(
        tester.element(find.byType(QuestProgress)),
      );
      await tester.runAsync(() async {
        final image = await tester
            .renderObject<RenderRepaintBoundary>(find.byKey(boundary))
            .toImage(pixelRatio: 1);
        final bytes = await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        for (var y = 44; y < 52; y++) {
          for (var x = 40; x < 60; x++) {
            final i = (y * image.width + x) * 4;
            final actual = Color.fromARGB(
              bytes!.getUint8(i + 3),
              bytes.getUint8(i),
              bytes.getUint8(i + 1),
              bytes.getUint8(i + 2),
            );
            expect(
              actual,
              expected,
              reason: 'Mission rail must be solid at $x,$y',
            );
          }
        }
        image.dispose();
      });
    },
  );
  for (final presentation in QuestProgressPresentation.values) {
    for (final direction in TextDirection.values) {
      testWidgets('Ready track distribution $presentation $direction', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppThemeFactory.build(brightness: Brightness.dark),
            home: UiIdentityScope(
              routeName: 'test.ready',
              child: MediaQuery(
                data: const MediaQueryData(disableAnimations: true),
                child: Directionality(
                  textDirection: direction,
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: SizedBox(
                      width: 306,
                      child: QuestProgress(
                        elementId: 'test.ready.track',
                        presentation: presentation,
                        rewards: const [
                          QuestStepReward(amount: '+250', unit: 'pts'),
                          QuestStepReward(amount: '+500', unit: 'pts'),
                          QuestStepReward(amount: '1,000', unit: 'pts'),
                        ],
                        completed: 3,
                        started: true,
                        semanticLabel: 'Completed 2 of 3',
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final track = find.byType(QuestProgress);
        final origin = tester.getTopLeft(track).dx;
        final icons = find.descendant(
          of: track,
          matching: find.byType(AssetAppIcon),
        );
        expect(icons, findsNWidgets(4));
        final expected = presentation == QuestProgressPresentation.mission
            ? [14.0, 14 + 28 + 194 / 3, 14 + 56 + 388 / 3, 292.0]
            : [14.0, 92.0, 170.0, 292.0];
        for (var i = 0; i < 4; i++) {
          final x = tester.getCenter(icons.at(i)).dx - origin;
          expect(
            direction == TextDirection.ltr ? x : 306 - x,
            closeTo(expected[i], .001),
          );
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
