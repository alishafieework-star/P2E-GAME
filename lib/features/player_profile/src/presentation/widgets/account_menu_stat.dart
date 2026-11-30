import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'account_instance_identity.dart';

enum AccountMenuStatistic { points, coins, level }

/// One source stat tile. Values/labels and exact original artwork are supplied
/// by the caller; this widget owns neither balances nor number formatting.
class AccountMenuStat extends StatelessWidget {
  const AccountMenuStat({
    super.key,
    required this.elementId,
    required this.statistic,
    required this.value,
    required this.label,
    required this.icon,
  });

  final String elementId;
  final AccountMenuStatistic statistic;
  final String value;
  final String label;
  final AppIcon icon;

  @override
  Widget build(BuildContext context) {
    assert(
      Theme.of(context).brightness == Brightness.dark,
      'New Settings Light awaits its source design (D-231).',
    );
    final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final (plate, ink, source) = switch (statistic) {
      AccountMenuStatistic.points => (
        SettingsAccountInstanceColors.pointsContainer,
        SettingsAccountInstanceColors.pointsInk,
        '23168:224134',
      ),
      AccountMenuStatistic.coins => (
        SettingsAccountInstanceColors.coinsContainer,
        SettingsAccountInstanceColors.coinsInk,
        '23168:224135',
      ),
      AccountMenuStatistic.level => (
        SettingsAccountInstanceColors.avatarContainer,
        SettingsAccountInstanceColors.avatarInk,
        '23168:224136',
      ),
    };
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.menu-stat',
      sourceNode: source,
      rawName: 'Stat Tile',
      variants: {'statistic': statistic.name},
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: roles.surfaceContainerBase,
          borderRadius: const BorderRadiusDirectional.all(
            Radius.circular(SettingsAccountInstanceMetrics.statRadius),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: SettingsAccountInstanceMetrics.statPaddingBlock,
          ),
          child: MergeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: SizedBox.square(
                    dimension: SettingsAccountInstanceMetrics.statPlateExtent,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: plate,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: IconTheme.merge(
                          data: IconThemeData(
                            color: ink,
                            size: SettingsAccountInstanceMetrics.statIconExtent,
                          ),
                          child: icon.forControl(AppIconStyle.fill),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: SettingsAccountInstanceMetrics.statGap),
                Text(
                  value,
                  textAlign: TextAlign.center,
                  style: SettingsAccountInstanceText.statValue(persian: persian)
                      .copyWith(color: roles.onSurfaceEmphasis),
                ),
                const SizedBox(height: SettingsAccountInstanceMetrics.statGap),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: SettingsAccountInstanceText.statLabel(persian: persian)
                      .copyWith(color: roles.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
