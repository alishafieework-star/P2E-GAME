import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:p2e_design_system/src/tokens/progress_brand.dart';

// P6/shop: Master Button=Gradient (Small/Medium Filled): Gradient/Brand fill,
// white label, painted left to right in LTR and RTL.
void main() {
  const locator = UiRuntimeLocator(routeName: 'test', routeInstanceId: 'r1');

  Future<void> pump(
    WidgetTester tester, {
    required AppButtonSize size,
    required bool enabled,
    TextDirection direction = TextDirection.ltr,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: Directionality(
          textDirection: direction,
          child: Scaffold(
            body: AppButton(
              elementId: 'test.button.gradient',
              runtimeLocator: locator,
              label: 'Label',
              size: size,
              tone: AppButtonTone.gradient,
              onPressed: enabled ? () {} : null,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  LinearGradient? gradient(WidgetTester tester) {
    for (final box in tester.widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(TextButton),
        matching: find.byType(DecoratedBox),
      ),
    )) {
      final d = box.decoration;
      if (d is BoxDecoration && d.gradient is LinearGradient) {
        return d.gradient! as LinearGradient;
      }
    }
    return null;
  }

  for (final size in [AppButtonSize.small, AppButtonSize.medium]) {
    for (final dir in TextDirection.values) {
      testWidgets(
        'gradient paints Brand left to right (${size.name}, ${dir.name})',
        (tester) async {
          await pump(tester, size: size, enabled: true, direction: dir);
          final g = gradient(tester)!;
          expect(g.colors, ProgressBrandTokens.gradientColors);
          expect(g.begin, Alignment.centerLeft);
          expect(g.end, Alignment.centerRight);
          final style = tester
              .widget<TextButton>(find.byType(TextButton))
              .style!;
          expect(style.backgroundColor!.resolve({})!.a, 0);
        },
      );
    }
  }

  testWidgets('disabled gradient button falls back to the disabled look', (
    tester,
  ) async {
    await pump(tester, size: AppButtonSize.small, enabled: false);
    expect(gradient(tester), isNull);
  });

  test('gradient is rejected for Large and non-Filled buttons', () {
    expect(
      () => AppButton(
        elementId: 'x',
        label: 'x',
        size: AppButtonSize.large,
        tone: AppButtonTone.gradient,
        onPressed: () {},
      ),
      throwsAssertionError,
    );
    expect(
      () => AppButton(
        elementId: 'x',
        label: 'x',
        type: AppButtonType.tonal,
        tone: AppButtonTone.gradient,
        onPressed: () {},
      ),
      throwsAssertionError,
    );
  });
}
