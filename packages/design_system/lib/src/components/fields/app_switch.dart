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
              child: Container(
                key: ValueKey('$elementId.track'),
                width: GamesComponentMetrics.switchWidth,
                height: GamesComponentMetrics.switchHeight,
                padding: const EdgeInsetsDirectional.all(
                  GamesComponentMetrics.switchInset,
                ),
                decoration: BoxDecoration(
                  color: on
                      ? GamesComponentPaints.switchOn.resolve(context)
                      : colors.color('Surface Container/Highest'),
                  borderRadius: BorderRadiusDirectional.circular(
                    GamesComponentMetrics.switchRadius,
                  ),
                ),
                child: Align(
                  alignment: on
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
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
                    child: on
                        ? Center(
                            child: AssetAppIcon(
                              AppIconId.check,
                              size: GamesComponentMetrics.switchCheck,
                              color: GamesComponentPaints.switchOn.resolve(
                                context,
                              ),
                              decorative: true,
                            ),
                          )
                        : null,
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
