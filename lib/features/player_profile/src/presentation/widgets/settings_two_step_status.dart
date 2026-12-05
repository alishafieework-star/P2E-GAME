import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'account_instance_identity.dart';
import 'account_source_artwork.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _Text = SettingsProfileInstanceText;

class SettingsTwoStepStatus extends StatelessWidget {
  const SettingsTwoStepStatus({
    super.key,
    required this.enabled,
    required this.title,
    this.detail,
  });

  final bool enabled;
  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: 'account.two-step.status',
      componentId: 'account.settings-two-step-status',
      sourceNode: '23168:228395',
      rawName: 'Status',
      variants: {'enabled': enabled.toString()},
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: roles.surfaceContainerBase,
          borderRadius: BorderRadiusDirectional.circular(_M.inviteQrRadius),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(_M.sectionPadding),
          child: Row(
            spacing: _M.preferenceGap,
            children: [
              if (enabled)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: SettingsProfileInstanceColors.twoStepStatusContainer,
                    borderRadius: BorderRadiusDirectional.circular(_M.bioGap),
                  ),
                  child: const Padding(
                    padding: EdgeInsetsDirectional.all(_M.inviteStatsGap),
                    child: AccountSourceArtwork(
                      SettingsAccountArtwork.twoStepOn,
                    ),
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: _M.statGap,
                  children: [
                    Text(
                      title,
                      style: _Text.summaryLabel(persian: persian)
                          .copyWith(color: roles.onSurfaceEmphasis),
                    ),
                    if (detail case final detail?)
                      Text(
                        detail,
                        style: _Text.inviteNote(persian: persian)
                            .copyWith(color: roles.color('On Surface/Muted')),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
