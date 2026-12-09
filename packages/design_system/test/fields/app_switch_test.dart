import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/src/tokens/generated/components/control_tokens.g.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  testWidgets(
    'Switch interpolates, reverses from the current position and honors Reduced Motion',
    (tester) async {
      var state = AppSwitchState.off;
      Widget host({required bool reduced}) => MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: UiIdentityScope(
            routeName: 'test.switch',
            child: Center(
              child: AppSwitch(
                elementId: 'test.switch.motion',
                label: 'Wi-Fi',
                state: state,
                onChanged: (next) => state = next,
              ),
            ),
          ),
        ),
      );
      final knob = find.byKey(const ValueKey('test.switch.motion.knob'));
      double knobPosition() => tester.getCenter(knob).dx;
      await tester.pumpWidget(host(reduced: false));
      final start = knobPosition();
      await tester.tap(find.byType(AppSwitch));
      await tester.pumpWidget(host(reduced: false));
      await tester.pump(const Duration(milliseconds: 110));
      final middle = knobPosition();
      expect(middle, greaterThan(start));
      expect(middle, lessThan(start + 20));
      await tester.tap(find.byType(AppSwitch));
      await tester.pumpWidget(host(reduced: false));
      expect(knobPosition(), closeTo(middle, .01));
      await tester.pumpAndSettle();
      expect(knobPosition(), start);
      await tester.tap(find.byType(AppSwitch));
      await tester.pumpWidget(host(reduced: true));
      expect(knobPosition(), start + 20);
    },
  );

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
                  SwitchTokens.on.resolve(tester.element(control)),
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

  // P4/FAM-06: Master Switch 19875:27 identity (State x Disabled x Language).
  for (final fa in [false, true]) {
    for (final on in [true, false]) {
      for (final enabled in [true, false]) {
        testWidgets(
          'Master identity on=$on enabled=$enabled ${fa ? "FA" : "EN"}',
          (tester) async {
            await tester.pumpWidget(
              MaterialApp(
                theme: AppThemeFactory.build(
                  brightness: Brightness.dark,
                  skin: productSkin,
                ),
                home: UiIdentityScope(
                  routeName: 'test.switch',
                  child: Localizations(
                    locale: Locale(fa ? 'fa' : 'en'),
                    delegates: const [DefaultWidgetsLocalizations.delegate],
                    child: Directionality(
                      textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
                      child: Center(
                        child: AppSwitch(
                          elementId: 'test.switch.master',
                          label: 'Wi-Fi',
                          state: on ? AppSwitchState.on : AppSwitchState.off,
                          onChanged: enabled ? (_) {} : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.pump();
            final id = tester.widget<ElementIdentity>(
              find.byType(ElementIdentity),
            );
            expect(id.fileKey, DesignSource.masterFileKey);
            expect(id.componentSetId, '19875:27');
            expect(
              id.rawVariantName,
              'State=${on ? 'On' : 'Off'}, Disabled=${enabled ? 'No' : 'Yes'}, '
              'Language=${fa ? 'FA' : 'EN'}',
            );
            expect(id.variantId, isNotEmpty);
            expect(
              tester.getSize(
                find.byKey(const ValueKey('test.switch.master.track')),
              ),
              const Size(48, 28),
            );
            expect(
              tester.getSize(
                find.byKey(const ValueKey('test.switch.master.knob')),
              ),
              const Size(24, 24),
            );
          },
        );
      }
    }
  }
}
