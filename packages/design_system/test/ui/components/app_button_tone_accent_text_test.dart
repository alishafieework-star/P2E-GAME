import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

// P6/auth: Text + accent keeps the transparent Text surface and inks the label
// with the Master accent (Palette/Primary), the same paint as Filled's fill.
void main() {
  const locator = UiRuntimeLocator(routeName: 'test', routeInstanceId: 'r1');

  Future<ButtonStyle> pumpStyle(WidgetTester tester, AppButtonTone tone) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: Scaffold(
          body: AppButton(
            elementId: 'test.button.accent-text',
            runtimeLocator: locator,
            label: 'Label',
            type: AppButtonType.text,
            tone: tone,
            onPressed: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return tester.widget<TextButton>(find.byType(TextButton)).style!;
  }

  testWidgets('text accent inks with accent and stays transparent', (
    tester,
  ) async {
    final source = await pumpStyle(tester, AppButtonTone.source);
    final accent = await pumpStyle(tester, AppButtonTone.accent);
    final none = <WidgetState>{};
    expect(
      accent.backgroundColor!.resolve(none),
      source.backgroundColor!.resolve(none),
    );
    expect(
      accent.foregroundColor!.resolve(none),
      isNot(source.foregroundColor!.resolve(none)),
    );
  });
}
