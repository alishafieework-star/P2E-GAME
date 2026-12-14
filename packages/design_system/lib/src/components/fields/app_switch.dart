import '../../theme/app_locale_profile.dart';

import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../identity/element_identity.dart';
import '../../identity/generated/design_source.g.dart';
import '../../interaction/press_action.dart';
import '../../theme/skin_theme.dart';
import '../../tokens/generated/components/control_tokens.g.dart';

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
    final persian = AppLocaleProfile.of(context).usesArabicScript;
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
      fileKey: DesignSource.masterFileKey,
      variantId: _masterVariantId(on: on, enabled: enabled, persian: persian),
      componentSetId: '19875:27',
      rawSetName: 'Switch',
      rawVariantName:
          'State=${on ? 'On' : 'Off'}, Disabled=${enabled ? 'No' : 'Yes'}, '
          'Language=${persian ? 'FA' : 'EN'}',
      variants: {'state': state.name, 'disabled': '${!enabled}'},
      status: 'final',
      resolved: const {'status': 'final'},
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
                Size.square(SwitchTokens.target),
              ),
            ),
            child: Opacity(
              opacity: enabled ? 1 : SwitchTokens.disabledOpacity,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: on ? 1 : 0),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : SwitchTokens.change,
                curve: Curves.easeInOutCubic,
                builder: (context, fraction, check) => Container(
                  key: ValueKey('$elementId.track'),
                  width: SwitchTokens.width,
                  height: SwitchTokens.height,
                  padding: const EdgeInsetsDirectional.all(SwitchTokens.inset),
                  // Master Off frame: 1px Outline/Base ring drawn inside the
                  // 48x28 box without moving the knob (stroke not in layout).
                  foregroundDecoration: fraction < 1
                      ? BoxDecoration(
                          borderRadius: BorderRadiusDirectional.circular(
                            SwitchTokens.radius,
                          ),
                          border: Border.all(
                            color: colors
                                .color('Outline/Base')
                                .withValues(alpha: 1 - fraction),
                          ),
                        )
                      : null,
                  decoration: BoxDecoration(
                    color: Color.lerp(
                      colors.surfaceContainerHighest,
                      SwitchTokens.on.resolve(context),
                      fraction,
                    ),
                    borderRadius: BorderRadiusDirectional.circular(
                      SwitchTokens.radius,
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
                      width: SwitchTokens.knob,
                      height: SwitchTokens.knob,
                      decoration: BoxDecoration(
                        color: colors.color('Alpha/White'),
                        borderRadius: BorderRadiusDirectional.circular(
                          SwitchTokens.knobRadius,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: colors
                                .color('Alpha/Black')
                                .withValues(alpha: SwitchTokens.shadowOpacity),
                            offset: const Offset(0, SwitchTokens.shadowY),
                            blurRadius: SwitchTokens.shadowBlur,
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
                    size: SwitchTokens.check,
                    color: SwitchTokens.on.resolve(context),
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

/// Master Switch set 19875:27 node ids (State x Disabled x Language).
String _masterVariantId({
  required bool on,
  required bool enabled,
  required bool persian,
}) {
  const ids = {
    // (on, enabled, persian)
    (true, true, false): '19875:23',
    (false, true, false): '19875:26',
    (true, false, false): '19907:58376',
    (false, false, false): '19907:58379',
    (true, true, true): '21056:1636',
    (false, true, true): '21056:1639',
    (true, false, true): '21056:1641',
    (false, false, true): '21056:1644',
  };
  return ids[(on, enabled, persian)]!;
}
