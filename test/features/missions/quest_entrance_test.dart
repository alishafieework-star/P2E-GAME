import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/quest_entrance.dart';

void main() {
  testWidgets('uses the HTML 100ms start plus 70ms stagger per card', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        Column(
          children: const [
            QuestEntrance(index: 0, child: Text('first')),
            QuestEntrance(index: 2, child: Text('third')),
          ],
        ),
      ),
    );
    List<double> opacity() => tester
        .widgetList<Opacity>(find.byType(Opacity))
        .map((o) => o.opacity)
        .toList();
    expect(opacity(), [0, 0]);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 50));
    expect(opacity()[0], greaterThan(0));
    expect(opacity()[1], 0);
    await tester.pump(const Duration(milliseconds: 90));
    await tester.pump(const Duration(milliseconds: 50));
    expect(opacity()[1], greaterThan(0));
    await tester.pump(const Duration(seconds: 1));
    expect(opacity(), [1, 1]);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('switching reduced motion off does not replay a visible card', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const QuestEntrance(child: Text('card')), reduced: true),
    );
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1);
    await tester.pumpWidget(_host(const QuestEntrance(child: Text('card'))));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1);
  });
}

Widget _host(Widget child, {bool reduced = false}) => Directionality(
  textDirection: TextDirection.ltr,
  child: MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: child,
  ),
);
