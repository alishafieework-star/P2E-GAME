import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/shell/shop_mission_branch_motion.dart';

void main() {
  testWidgets(
    'Shop/Mission switching retains branch state and ignores outgoing input',
    (tester) async {
      var index = 0;
      late StateSetter rebuild;
      final children = [
        for (var i = 0; i < 5; i++) _Branch(key: ValueKey(i), index: i),
      ];
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(),
            child: StatefulBuilder(
              builder: (context, setState) {
                rebuild = setState;
                return ShopMissionBranchMotion(
                  index: index,
                  children: children,
                );
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('0:0'));
      await tester.pump();
      expect(find.text('0:1'), findsOneWidget);
      rebuild(() => index = 4);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('0:1'), findsOneWidget);
      final states = tester.widgetList<IgnorePointer>(
        find.byType(IgnorePointer),
      );
      expect(states.every((w) => w.ignoring), isTrue);
      // Interrupt the first transition with another owning branch.
      rebuild(() => index = 1);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('1:0'), findsOneWidget);
      expect(find.text('0:1'), findsNothing);
      rebuild(() => index = 0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('0:1'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    },
  );
}

class _Branch extends StatefulWidget {
  const _Branch({super.key, required this.index});
  final int index;
  @override
  State<_Branch> createState() => _BranchState();
}

class _BranchState extends State<_Branch> {
  var count = 0;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => setState(() => count++),
    child: Text('${widget.index}:$count'),
  );
}
