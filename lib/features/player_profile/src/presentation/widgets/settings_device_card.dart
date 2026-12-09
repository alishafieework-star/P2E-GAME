import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _Metrics = SettingsProfileInstanceMetrics;

class SettingsDeviceCard extends StatelessWidget {
  const SettingsDeviceCard({
    super.key,
    required this.title,
    required this.detail,
    required this.scanLabel,
  });

  final String title, detail, scanLabel;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: 'account.devices.link',
      componentId: 'account.settings-device-card',
      sourceNode: '23168:228267',
      rawName: 'Link Device',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: roles.surfaceContainerBase,
          borderRadius: BorderRadiusDirectional.circular(
            _Metrics.inviteQrRadius,
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(_Metrics.inviteCardPadding),
          child: Column(
            spacing: _Metrics.bioGap,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: SettingsAccountInstanceColors.primaryContainer,
                  borderRadius: BorderRadiusDirectional.circular(
                    _Metrics.preferenceRadius,
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsetsDirectional.all(_Metrics.bioGap),
                  child: AccountSourceArtwork(
                    SettingsAccountArtwork.deviceLinkComputer,
                  ),
                ),
              ),
              Text(
                title,
                textAlign: TextAlign.center,
                style: SettingsProfileInstanceText.summaryLabel(
                  persian: persian,
                ).copyWith(color: roles.onSurfaceEmphasis),
              ),
              Text(
                detail,
                textAlign: TextAlign.center,
                style: SettingsProfileInstanceText.settingsDeviceLinkDetails(
                  persian: persian,
                ).copyWith(color: roles.color('On Surface/Muted')),
              ),
              AppButton(
                elementId: 'account.devices.link.scan',
                label: scanLabel,
                family: AppButtonFamily.fill,
                backgroundColor: SettingsAccountInstanceColors.primary,
                foregroundColor: SettingsAccountInstanceColors.onPrimary,
                onPressed: null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
