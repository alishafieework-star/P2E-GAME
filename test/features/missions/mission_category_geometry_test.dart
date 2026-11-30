import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_category_tile.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/mission_panel.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  testWidgets('wide category rewards align with the summary bottom', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(brightness: Brightness.dark),
        home: UiIdentityScope(
          routeName: 'test.category',
          child: Scaffold(
            body: SizedBox(
              width: 370,
              child: MissionCategoryTile(
                elementId: 'test.category',
                title: 'Platform',
                detail: '32 missions',
                progress: .25,
                rewards: '+330 pts',
                wide: true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.byType(MissionRewardRow)).dy,
      tester.getBottomLeft(find.text('32 missions')).dy,
    );
    expect(tester.takeException(), isNull);
  });
  for (final value in [0.0, .42, 1.0]) {
    testWidgets('category track spans its complete rail at $value', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemeFactory.build(brightness: Brightness.dark),
          home: UiIdentityScope(
            routeName: 'test.category',
            child: Scaffold(
              body: SizedBox(
                width: 179,
                child: MissionCategoryTile(
                  elementId: 'test.category',
                  title: 'Games',
                  detail: '12 missions',
                  progress: value,
                  rewards: '+640 pts',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final progress = find.byType(MissionProgressLine);
      expect(tester.getSize(progress).width, 155);
      final stack = find.descendant(of: progress, matching: find.byType(Stack));
      expect(tester.getSize(stack).width, 155);
      final fill = find.descendant(
        of: stack,
        matching: find.byType(FractionallySizedBox),
      );
      expect(tester.widget<FractionallySizedBox>(fill).widthFactor, value);
      expect(tester.takeException(), isNull);
    });
  }
}
