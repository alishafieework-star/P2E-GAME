import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

// D-405: the Master Radio Button mark alone, for rows that own selection.
void main() {
  Future<void> mount(
    WidgetTester tester, {
    required bool selected,
    bool enabled = true,
    bool rtl = false,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      home: UiIdentityScope(
        routeName: 'test.radio',
        child: Directionality(
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          child: Center(
            child: AppRadioMark(
              elementId: 'test.radio.mark',
              selected: selected,
              enabled: enabled,
            ),
          ),
        ),
      ),
    ),
  );

  for (final rtl in [false, true]) {
    for (final selected in [false, true]) {
      testWidgets('mark selected=$selected rtl=$rtl', (tester) async {
        await mount(tester, selected: selected, rtl: rtl);
        final mark = find.byKey(const ValueKey('radio-master-mark'));
        expect(tester.getSize(mark), const Size(24, 24));
        final fade = tester.widget<AnimatedOpacity>(
          find.descendant(of: mark, matching: find.byType(AnimatedOpacity)),
        );
        expect(fade.opacity, selected ? 1 : 0);
        final id = tester.widget<ElementIdentity>(find.byType(ElementIdentity));
        expect(id.componentSetId, '16481:4815');
        expect(
          id.variantId,
          rtl
              ? (selected ? '21056:1171' : '21056:1149')
              : (selected ? '16481:4995' : '16481:4816'),
        );
        expect(
          find.descendant(
            of: find.byType(AppRadioMark),
            matching: find.byType(Semantics),
          ),
          findsNothing,
        );
      });
    }
  }

  testWidgets(
    'selected mark follows the Master Radio 19875:20 render (D-445)',
    (tester) async {
      await mount(tester, selected: true);
      final roles = productSkin.valuesFor(Brightness.dark);
      final mark = find.byKey(const ValueKey('radio-master-mark'));
      final boxes = tester
          .widgetList<DecoratedBox>(
            find.descendant(of: mark, matching: find.byType(DecoratedBox)),
          )
          .map((d) => d.decoration as BoxDecoration)
          .toList();
      final ring = boxes.singleWhere(
        (d) => d.color == roles.color('Surface Container/High'),
      );
      expect(ring.borderRadius, BorderRadiusDirectional.circular(8));
      final dot = boxes.singleWhere(
        (d) => d.color == roles.color('On Surface/Emphasis'),
      );
      expect(dot.borderRadius, BorderRadiusDirectional.circular(5));
      final dotFinder = find.descendant(
        of: mark,
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              (w.decoration as BoxDecoration).color ==
                  roles.color('On Surface/Emphasis'),
        ),
      );
      expect(tester.getSize(dotFinder), const Size(14, 14));
      expect(
        tester.getTopLeft(dotFinder) - tester.getTopLeft(mark),
        const Offset(5, 5),
      );
    },
  );

  testWidgets('disabled mark renders at 40%', (tester) async {
    await mount(tester, selected: true, enabled: false);
    final opacity = tester.widget<Opacity>(
      find.ancestor(
        of: find.byKey(const ValueKey('radio-master-mark')),
        matching: find.byType(Opacity),
      ),
    );
    expect(opacity.opacity, 0.4);
  });
}
