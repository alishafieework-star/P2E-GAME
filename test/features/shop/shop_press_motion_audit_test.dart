import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  for (final reduced in [false, true]) {
    testWidgets('Buy Pack press feedback with reduced motion $reduced', (
      tester,
    ) async {
      var calls = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
            child: child!,
          ),
          home: UiIdentityScope(
            routeName: 'audit.shop.press',
            child: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 116,
                  child: AppButton(
                    elementId: 'audit.shop.press.button',
                    label: 'Buy Pack',
                    family: AppButtonFamily.fill,
                    size: AppButtonSize.small,
                    tone: AppButtonTone.gradient,
                    onPressed: () => calls++,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Buy Pack')),
      );
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pump(const Duration(milliseconds: 160));
      double scale() => tester
          .widget<Transform>(
            find.byKey(const ValueKey('app-button-press-transform')),
          )
          .transform
          .entry(0, 0);
      expect(scale(), closeTo(reduced ? 1 : .97, .0001));
      expect(calls, 0);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(scale(), 1);
      expect(calls, 1);
    });
  }
}
