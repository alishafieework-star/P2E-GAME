import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

// FAM-05 / CR-02: Master Divider 20246:140050 (1px, Outline/Variant, fill width).
void main() {
  for (final brightness in Brightness.values) {
    testWidgets('1px line in Outline/Variant (${brightness.name})', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemeFactory.build(
            brightness: brightness,
            skin: productSkin,
          ),
          home: const UiIdentityScope(
            routeName: 'test.divider',
            child: Scaffold(
              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: SizedBox(
                  width: 370,
                  child: AppDivider(elementId: 'test.divider'),
                ),
              ),
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('divider-line'))),
        const Size(370, 1),
      );
      final expected = productSkin
          .valuesFor(brightness)
          .color('Outline/Variant');
      final box = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byKey(const ValueKey('divider-line')),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(box.color.toARGB32(), expected.toARGB32());
      if (brightness == Brightness.dark) {
        expect(expected.toARGB32(), 0xFF262626);
      }
      final identity = tester.widget<ElementIdentity>(
        find.byType(ElementIdentity),
      );
      expect(identity.fileKey, DesignSource.masterFileKey);
      expect(identity.variantId, '20246:140050');
      expect(identity.status, 'final');
    });
  }

  testWidgets('is decorative: no semantics node', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(brightness: Brightness.dark),
        home: const UiIdentityScope(
          routeName: 'test.divider',
          child: Scaffold(body: AppDivider(elementId: 'test.divider')),
        ),
      ),
    );
    expect(
      find
          .descendant(
            of: find.byType(AppDivider),
            matching: find.byType(Semantics),
          )
          .evaluate()
          .where((e) => (e.widget as Semantics).properties.label != null),
      isEmpty,
    );
    handle.dispose();
  });
}
