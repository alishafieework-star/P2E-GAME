import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/quest_visibility.dart';

void main() {
  testWidgets(
    'pauses outside viewport and resynchronizes after scroll and lifecycle',
    (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(800, 600)),
            child: SingleChildScrollView(
              controller: scroll,
              child: Column(
                children: [
                  const SizedBox(height: 700),
                  QuestVisibility(
                    child: SizedBox(
                      height: 100,
                      child: Builder(
                        builder: (context) => Text(
                          TickerMode.valuesOf(context).enabled
                              ? 'active'
                              : 'paused',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 700),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('paused'), findsOneWidget);
      scroll.jumpTo(650);
      await tester.pump();
      await tester.pump();
      expect(find.text('active'), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(find.text('paused'), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(find.text('active'), findsOneWidget);
      scroll.jumpTo(0);
      await tester.pump();
      await tester.pump();
      expect(find.text('paused'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
