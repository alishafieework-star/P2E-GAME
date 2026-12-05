import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'account_instance_identity.dart';

enum ProfilePreferenceKind { leaderboard, discoverability }

class ProfilePreferenceRow extends StatelessWidget {
  const ProfilePreferenceRow({
    super.key,
    required this.elementId,
    required this.kind,
    required this.label,
    required this.value,
    required this.onChanged,
    this.leadingIcon,
  });

  final String elementId, label;
  final ProfilePreferenceKind kind;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final AppIcon? leadingIcon;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    void toggle() => onChanged?.call(!value);
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.profile-preference',
      sourceNode: switch (kind) {
        ProfilePreferenceKind.leaderboard => '23168:224807',
        ProfilePreferenceKind.discoverability => '23168:224808',
      },
      rawName: 'Settings Row',
      variants: {
        'kind': kind.name,
        'hasOriginalArtwork': (leadingIcon != null).toString(),
        'enabled': (onChanged != null).toString(),
      },
      child: Semantics(
        label: label,
        toggled: value,
        enabled: onChanged != null,
        onTap: onChanged == null ? null : toggle,
        child: ExcludeSemantics(
          child: PressAction(
            onPressed: onChanged == null ? null : toggle,
            pressedScale: ButtonMotion.rowPressedScale,
            style: const ButtonStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.zero),
              minimumSize: WidgetStatePropertyAll(Size.zero),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Stack(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight:
                        SettingsProfileInstanceMetrics.preferenceMinimumHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: SettingsProfileInstanceMetrics
                          .preferencePaddingInline,
                      vertical:
                          SettingsProfileInstanceMetrics.preferencePaddingBlock,
                    ),
                    child: Row(
                      spacing: SettingsProfileInstanceMetrics.preferenceGap,
                      children: [
                        SizedBox.square(
                          dimension:
                              SettingsProfileInstanceMetrics.preferenceIcon,
                          child: leadingIcon == null
                              ? null
                              : IconTheme.merge(
                                  data: IconThemeData(
                                    size: SettingsProfileInstanceMetrics
                                        .preferenceIcon,
                                    color: roles.onSurfaceBase,
                                  ),
                                  child: leadingIcon!.forControl(
                                    AppIconStyle.fill,
                                  ),
                                ),
                        ),
                        Expanded(
                          child: Text(
                            label,
                            style: SettingsProfileInstanceText.preferenceLabel(
                              persian: persian,
                            ).copyWith(color: roles.onSurfaceBase),
                          ),
                        ),
                        const SizedBox(
                          width: SettingsProfileInstanceMetrics
                              .preferenceSwitchWidth,
                        ),
                      ],
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 0,
                  bottom: 0,
                  end: SettingsProfileInstanceMetrics.preferencePaddingInline,
                  child: Center(
                    child: IgnorePointer(
                      child: ExcludeFocus(
                        child: AppSwitch(
                          elementId: '$elementId.switch',
                          label: label,
                          state: value ? AppSwitchState.on : AppSwitchState.off,
                          onChanged: onChanged == null
                              ? null
                              : (next) => onChanged!(next == AppSwitchState.on),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
