import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

// D-398: Master colours a Tonal badge by instance override (Mission Card
// "Ready" 20119:741 = Container/Emerald on On Container/Emerald).
void main() {
  Widget host(Widget child) => MaterialApp(
    theme: AppThemeFactory.build(
      brightness: Brightness.dark,
      skin: productSkin,
    ),
    home: UiIdentityScope(
      routeName: 'test.badge',
      child: Scaffold(body: Center(child: child)),
    ),
  );

  for (final (tone, fill, ink) in [
    (BadgeTone.emerald, 0xFFA1F2DC, 0xFF005143),
    (BadgeTone.cyan, 0xFFC0F0FF, 0xFF004A74),
    (BadgeTone.pink, 0xFFEEB0C6, 0xFF83244D),
    // D-421: Master Inventory Item 20366:802 status tones.
    (BadgeTone.primary, 0x1A00A6F4, 0xFF00A6F4),
    (BadgeTone.success, 0x1A00C951, 0xFF00C951),
    (BadgeTone.warning, 0x1AFE9A00, 0xFFFE9A00),
    (BadgeTone.error, 0x1AFF2056, 0xFFFF2056),
    (BadgeTone.neutral, 0xFF262626, 0xFF737373),
  ]) {
    testWidgets('tonal ${tone.name} uses the Master container pair', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          AppBadge(
            elementId: 'test.badge',
            label: 'Ready',
            size: BadgeSize.large,
            appearance: BadgeAppearance.tonal,
            tone: tone,
          ),
        ),
      );
      final surface = tester.widget<DecoratedBox>(
        find.byKey(const ValueKey('badge-surface')),
      );
      expect((surface.decoration as BoxDecoration).color!.toARGB32(), fill);
      final text = tester.widget<Text>(find.text('Ready'));
      expect(text.style!.color!.toARGB32(), ink);
    });
  }

  testWidgets('source tone keeps the Badge System paint', (tester) async {
    await tester.pumpWidget(
      host(
        const AppBadge(
          elementId: 'test.badge',
          label: 'Ready',
          appearance: BadgeAppearance.tonal,
        ),
      ),
    );
    final surface = tester.widget<DecoratedBox>(
      find.byKey(const ValueKey('badge-surface')),
    );
    expect(
      (surface.decoration as BoxDecoration).color!.toARGB32(),
      isNot(0xFFA1F2DC),
    );
  });

  test('tone outside Tonal asserts', () {
    expect(
      () => AppBadge(
        elementId: 'test.badge',
        label: 'Ready',
        tone: BadgeTone.cyan,
      ),
      throwsAssertionError,
    );
  });
}
