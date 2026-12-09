import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

// FAM-01 / F-030: AppButtonTone.quiet replaces the free colour pair
// (Surface Container/High fill, On Surface/Emphasis label) that Shop screens
// passed. It must paint exactly what the free colours painted.
void main() {
  const locator = UiRuntimeLocator(routeName: 'test', routeInstanceId: 'r1');

  Future<ButtonStyle> pumpStyle(
    WidgetTester tester,
    Brightness brightness, {
    required bool enabled,
    AppButtonTone tone = AppButtonTone.source,
    Color? background,
    Color? foreground,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(brightness: brightness),
        home: Scaffold(
          body: AppButton(
            elementId: 'test.button.quiet',
            runtimeLocator: locator,
            label: 'Label',
            tone: tone,
            backgroundColor: background,
            foregroundColor: foreground,
            onPressed: enabled ? () {} : null,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return tester.widget<TextButton>(find.byType(TextButton)).style!;
  }

  for (final brightness in Brightness.values) {
    for (final enabled in [true, false]) {
      testWidgets('quiet equals the free colour pair (${brightness.name}, '
          '${enabled ? 'enabled' : 'disabled'})', (tester) async {
        final roles = productSkin.valuesFor(brightness);
        final states = enabled ? <WidgetState>{} : {WidgetState.disabled};
        final quiet = await pumpStyle(
          tester,
          brightness,
          enabled: enabled,
          tone: AppButtonTone.quiet,
        );
        final free = await pumpStyle(
          tester,
          brightness,
          enabled: enabled,
          background: roles.color('Surface Container/High'),
          foreground: roles.color('On Surface/Emphasis'),
        );
        expect(
          quiet.backgroundColor!.resolve(states),
          roles.color('Surface Container/High'),
        );
        expect(
          quiet.foregroundColor!.resolve(states),
          roles.color('On Surface/Emphasis'),
        );
        expect(
          quiet.backgroundColor!.resolve(states),
          free.backgroundColor!.resolve(states),
        );
        expect(
          quiet.foregroundColor!.resolve(states),
          free.foregroundColor!.resolve(states),
        );
        expect(
          quiet.overlayColor?.resolve({WidgetState.hovered}),
          free.overlayColor?.resolve({WidgetState.hovered}),
        );
      });
    }
  }
}
