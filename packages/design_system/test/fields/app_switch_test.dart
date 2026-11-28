import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      testWidgets(
        'Switch geometry, semantics and keyboard $brightness $direction',
        (tester) async {
          final semantics = tester.ensureSemantics();
          final focus = FocusNode();
          addTearDown(focus.dispose);
          for (final scale in [1.0, 2.0]) {
            for (final enabled in [true, false]) {
              var state = AppSwitchState.off;
              await tester.pumpWidget(
                MaterialApp(
                  theme: AppThemeFactory.build(
                    brightness: brightness,
                    skin: productSkin,
                  ),
                  home: Directionality(
                    textDirection: direction,
                    child: MediaQuery(
                      data: MediaQueryData(
                        textScaler: TextScaler.linear(scale),
                      ),
                      child: UiIdentityScope(
                        routeName: 'test.switch',
                        child: Scaffold(
                          body: StatefulBuilder(
                            builder: (context, setState) => Center(
                              child: AppSwitch(
                                elementId: 'test.switch.control',
                                label: 'Wi-Fi',
                                state: state,
                                focusNode: focus,
                                onChanged: enabled
                                    ? (next) => setState(() => state = next)
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              final control = find.byType(AppSwitch);
              final track = find.byKey(
                const ValueKey('test.switch.control.track'),
              );
              final knob = find.byKey(
                const ValueKey('test.switch.control.knob'),
              );
              expect(tester.getSize(track), const Size(48, 28));
              expect(tester.getSize(knob), const Size(24, 24));
              expect(tester.getSize(control).height, greaterThanOrEqualTo(48));
              final offPosition = tester.getRect(knob).center.dx;
              await tester.tap(control);
              await tester.pumpAndSettle();
              expect(state, enabled ? AppSwitchState.on : AppSwitchState.off);
              if (enabled) {
                final check = tester.widget<AssetAppIcon>(
                  find.byWidgetPredicate(
                    (widget) =>
                        widget is AssetAppIcon && widget.id == AppIconId.check,
                  ),
                );
                expect(
                  check.color,
                  GamesComponentPaints.switchOn.resolve(
                    tester.element(control),
                  ),
                );
                final onPosition = tester.getRect(knob).center.dx;
                expect(
                  onPosition - offPosition,
                  direction == TextDirection.ltr ? 20 : -20,
                );
                focus.requestFocus();
                await tester.pump();
                await tester.sendKeyEvent(LogicalKeyboardKey.enter);
                await tester.pumpAndSettle();
                expect(state, AppSwitchState.off);
              }
              expect(
                tester.getSemantics(find.bySemanticsLabel('Wi-Fi')),
                matchesSemantics(
                  label: 'Wi-Fi',
                  hasToggledState: true,
                  isToggled: false,
                  hasEnabledState: true,
                  isEnabled: enabled,
                  hasTapAction: enabled,
                ),
              );
              expect(tester.takeException(), isNull);
            }
          }
          semantics.dispose();
        },
      );
    }
  }
}
