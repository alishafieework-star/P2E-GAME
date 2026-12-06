import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../identity/element_identity.dart';
import '../../interaction/press_action.dart';
import '../../theme/skin_theme.dart';
import '../../tokens/generated/games_components.g.dart';

enum AppSwitchState { off, on }

/// Source-backed On geometry; Off/Light paints remain provisional (D-215).
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.elementId,
    required this.label,
    required this.state,
    required this.onChanged,
    this.runtimeLocator,
    this.focusNode,
  });

  final String elementId, label;
  final AppSwitchState state;
  final ValueChanged<AppSwitchState>? onChanged;
  final UiRuntimeLocator? runtimeLocator;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final on = state == AppSwitchState.on;
    final enabled = onChanged != null;
    final colors = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness);
    void toggle() =>
        onChanged?.call(on ? AppSwitchState.off : AppSwitchState.on);
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'control.switch',
      structureRef: 'control.switch',
      fileKey: 'fIJ70UuEUkL93YMFsNeket',
      variantId: '23115:71541',
      componentSetId: null,
      rawSetName: 'Switch',
      rawVariantName:
          'State=${on ? 'On' : 'Off'}, Disabled=${enabled ? 'No' : 'Yes'}',
      variants: {'state': state.name, 'disabled': '${!enabled}'},
      resolved: const {'status': 'provisional'},
      declared: {'enabled': enabled, 'toggled': on},
      child: Semantics(
        label: label,
        toggled: on,
        enabled: enabled,
        onTap: enabled ? toggle : null,
        child: ExcludeSemantics(
          child: PressAction(
            onPressed: enabled ? toggle : null,
            focusNode: focusNode,
            style: const ButtonStyle(
              padding: WidgetStatePropertyAll(EdgeInsetsDirectional.zero),
              minimumSize: WidgetStatePropertyAll(
                Size.square(GamesComponentMetrics.switchTarget),
              ),
            ),
            child: Opacity(
              opacity: enabled
                  ? 1
                  : GamesComponentMetrics.switchDisabledOpacity,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: on ? 1 : 0),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : GamesComponentMotion.switchChange,
                curve: Curves.easeInOutCubic,
                builder: (context, fraction, check) => Container(
                  key: ValueKey('$elementId.track'),
                  width: GamesComponentMetrics.switchWidth,
                  height: GamesComponentMetrics.switchHeight,
                  padding: const EdgeInsetsDirectional.all(
                    GamesComponentMetrics.switchInset,
                  ),
                  decoration: BoxDecoration(
                    color: Color.lerp(
                      colors.surfaceContainerHighest,
                      GamesComponentPaints.switchOn.resolve(context),
                      fraction,
                    ),
                    borderRadius: BorderRadiusDirectional.circular(
                      GamesComponentMetrics.switchRadius,
                    ),
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.lerp(
                      AlignmentDirectional.centerStart,
                      AlignmentDirectional.centerEnd,
                      fraction,
                    )!,
                    child: Container(
                      key: ValueKey('$elementId.knob'),
                      width: GamesComponentMetrics.switchKnob,
                      height: GamesComponentMetrics.switchKnob,
                      decoration: BoxDecoration(
                        color: colors.color('Alpha/White'),
                        borderRadius: BorderRadiusDirectional.circular(
                          GamesComponentMetrics.switchKnobRadius,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: colors
                                .color('Alpha/Black')
                                .withValues(
                                  alpha:
                                      GamesComponentMetrics.switchShadowOpacity,
                                ),
                            offset: const Offset(
                              0,
                              GamesComponentMetrics.switchShadowY,
                            ),
                            blurRadius: GamesComponentMetrics.switchShadowBlur,
                          ),
                        ],
                      ),
                      child: fraction > 0
                          ? Opacity(opacity: fraction, child: check)
                          : null,
                    ),
                  ),
                ),
                child: Center(
                  child: AssetAppIcon(
                    AppIconId.check,
                    size: GamesComponentMetrics.switchCheck,
                    color: GamesComponentPaints.switchOn.resolve(context),
                    decorative: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
