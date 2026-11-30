import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'account_instance_identity.dart';

/// Source tonal badge; the old AppBadge has different role bindings.
class AccountMenuBadge extends StatelessWidget {
  const AccountMenuBadge({
    super.key,
    required this.elementId,
    required this.label,
  });

  final String elementId;
  final String label;

  @override
  Widget build(BuildContext context) {
    assert(
      Theme.of(context).brightness == Brightness.dark,
      'New Settings Light awaits its source design (D-231).',
    );
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.menu-badge',
      sourceNode: '23168:224148',
      sourcePath: 'I23168:224148;20246:140052',
      rawName: 'Large Badge Base',
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: SettingsAccountInstanceMetrics.badgeMinimumHeight,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: SettingsAccountInstanceColors.primaryContainer,
            borderRadius: const BorderRadiusDirectional.all(
              Radius.circular(SettingsAccountInstanceMetrics.badgeRadius),
            ),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: SettingsAccountInstanceMetrics.badgePaddingInline,
              vertical: SettingsAccountInstanceMetrics.badgePaddingBlock,
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: SettingsAccountInstanceText.badge(
                persian: Directionality.of(context) == TextDirection.rtl,
              ).copyWith(color: SettingsAccountInstanceColors.primary),
            ),
          ),
        ),
      ),
    );
  }
}
