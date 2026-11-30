import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

Widget control(String id, VoidCallback? action) => ButtonHitTarget(
  child: PressAction(
    onPressed: action,
    style: const ButtonStyle(
      padding: WidgetStatePropertyAll(EdgeInsets.zero),
      minimumSize: WidgetStatePropertyAll(Size.zero),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: SizedBox(key: ValueKey(id), width: 32, height: 32),
  ),
);

Widget host(Widget child) => MaterialApp(
  theme: AppThemeFactory.build(brightness: Brightness.dark, skin: productSkin),
  home: Scaffold(
    body: Align(
      alignment: AlignmentDirectional.topStart,
      child: SizedBox(
        width: 140,
        height: 80,
        child: ButtonHitRegion(
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets(
    'visible overflow remains clickable while an actual clip stays authoritative',
    (tester) async {
      for (final clipped in [false, true]) {
        var calls = 0;
        final overflow = OverflowBox(
          alignment: AlignmentDirectional.topStart,
          minWidth: 36,
          maxWidth: 36,
          minHeight: 32,
          maxHeight: 32,
          child: ButtonHitTarget(
            child: PressAction(
              onPressed: () => calls++,
              style: const ButtonStyle(
                padding: WidgetStatePropertyAll(EdgeInsets.zero),
                minimumSize: WidgetStatePropertyAll(Size.zero),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const SizedBox(
                key: ValueKey('overflow.visual'),
                width: 36,
                height: 32,
              ),
            ),
          ),
        );
        await tester.pumpWidget(
          host(
            Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(
                width: 32,
                height: 32,
                child: clipped ? ClipRect(child: overflow) : overflow,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final visual = tester.getRect(
          find.byKey(const ValueKey('overflow.visual')),
        );
        await tester.tapAt(visual.centerRight - const Offset(2, 0));
        await tester.pumpAndSettle();
        expect(calls, clipped ? 0 : 1);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'shared envelope delegates outside32px paint without shifting it',
    (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        host(
          Align(
            alignment: AlignmentDirectional.topStart,
            child: control('small.visual', () => calls++),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final rect = tester.getRect(find.byKey(const ValueKey('small.visual')));
      expect(rect.size, const Size.square(32));
      for (final point in [
        rect.centerLeft - const Offset(7, 0),
        rect.centerRight + const Offset(7, 0),
        rect.topCenter - const Offset(0, 7),
        rect.bottomCenter + const Offset(0, 7),
      ]) {
        await tester.tapAt(point);
        await tester.pumpAndSettle();
      }
      expect(calls, 4);
      expect(tester.getRect(find.byKey(const ValueKey('small.visual'))), rect);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'overlapping envelopes choose the closest visual native control',
    (tester) async {
      var first = 0;
      var second = 0;
      await tester.pumpWidget(
        host(
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              control('first.visual', () => first++),
              const SizedBox(width: 4),
              control('second.visual', () => second++),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final rect = tester.getRect(find.byKey(const ValueKey('first.visual')));
      await tester.tapAt(rect.centerRight + const Offset(1, 0));
      await tester.pumpAndSettle();
      expect((first, second), (1, 0));
      await tester.tapAt(rect.centerRight + const Offset(3, 0));
      await tester.pumpAndSettle();
      expect((first, second), (1, 1));
      expect(tester.takeException(), isNull);
    },
  );
}
