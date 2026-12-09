import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

// D-406: Master Base Text Field Trailing Status, and the Tonal primary tone.
void main() {
  final roles = productSkin.valuesFor(Brightness.dark);

  Future<void> mount(WidgetTester tester, Widget child, {bool rtl = false}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: UiIdentityScope(
            routeName: 'test.status',
            child: Directionality(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              child: Center(child: child),
            ),
          ),
        ),
      );

  test('Master roles exist in the product skin', () {
    expect(roles.color('Green/500').toARGB32(), 0xff00c951);
    expect(roles.color('Palette/Primary').toARGB32(), 0xff00a6f4);
    expect(roles.color('Palette/Primary Container').toARGB32(), 0x1a00a6f4);
  });

  for (final rtl in [false, true]) {
    for (final tone in AppFieldStatusTone.values) {
      testWidgets('status ${tone.name} rtl=$rtl', (tester) async {
        await mount(
          tester,
          AppFieldStatus(
            elementId: 'test.status.badge',
            label: 'Not available',
            tone: tone,
          ),
          rtl: rtl,
        );
        final success = tone == AppFieldStatusTone.success;
        final ink = roles.color(success ? 'Green/500' : 'Rose/500');
        final box = tester.widget<DecoratedBox>(
          find.descendant(
            of: find.byType(AppFieldStatus),
            matching: find.byType(DecoratedBox),
          ),
        );
        final decoration = box.decoration as BoxDecoration;
        expect(decoration.color, ink.withValues(alpha: 0.1));
        expect(
          decoration.borderRadius,
          const BorderRadiusDirectional.all(Radius.circular(10)),
        );
        // 6 + 18 line + 6 vertical.
        expect(tester.getSize(find.byType(AppFieldStatus)).height, 30);
        final icon = tester.widget<AssetAppIcon>(find.byType(AssetAppIcon));
        expect(icon.id, success ? AppIconId.check : AppIconId.releaseAlert);
        expect(icon.size, 14);
        expect(icon.color, ink);
        final text = tester.widget<Text>(find.text('Not available'));
        expect(text.style!.color, ink);
        expect(text.style!.fontSize, 14);
        expect(text.style!.letterSpacing, rtl ? 0 : -0.56);
        // The icon is on the start side in both directions.
        final iconX = tester.getCenter(find.byType(AssetAppIcon)).dx;
        final textX = tester.getCenter(find.text('Not available')).dx;
        expect(rtl ? iconX > textX : iconX < textX, isTrue);
        final id = tester.widget<ElementIdentity>(find.byType(ElementIdentity));
        expect(id.componentSetId, '18562:5887');
        expect(id.variantId, switch ((success, rtl)) {
          (true, false) => '18563:6478',
          (false, false) => '18563:6508',
          (true, true) => '21056:776',
          (false, true) => '21056:801',
        });
        expect(
          tester.getSemantics(find.byType(AppFieldStatus)).label,
          'Not available',
        );
      });
    }
  }

  testWidgets('Tonal primary Button paints Palette/Primary roles', (
    tester,
  ) async {
    await mount(
      tester,
      SizedBox(
        width: 120,
        child: AppButton(
          elementId: 'test.status.idea',
          family: AppButtonFamily.fill,
          size: AppButtonSize.small,
          type: AppButtonType.tonal,
          tone: AppButtonTone.primary,
          label: 'ardeshir_r',
          onPressed: () {},
        ),
      ),
    );
    expect(tester.getSize(find.byType(AppButton)).height, 36);
    final label = tester.widget<Text>(find.text('ardeshir_r'));
    expect(label.style!.color, roles.color('Palette/Primary'));
    final fills = tester
        .widgetList<Ink>(find.byType(Ink))
        .map((ink) => (ink.decoration as BoxDecoration?)?.color);
    final materials = tester
        .widgetList<Material>(
          find.descendant(
            of: find.byType(AppButton),
            matching: find.byType(Material),
          ),
        )
        .map((m) => m.color);
    final decorated = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(AppButton),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((d) => (d.decoration as BoxDecoration?)?.color);
    expect([
      ...fills,
      ...materials,
      ...decorated,
    ], contains(roles.color('Palette/Primary Container')));
  });
}
