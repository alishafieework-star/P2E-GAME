import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'account_instance_identity.dart';

class SettingsActions extends StatelessWidget {
  const SettingsActions({
    super.key,
    required this.deleteLabel,
    required this.logoutLabel,
    required this.onDelete,
    required this.onLogOut,
  });

  final String deleteLabel, logoutLabel;
  final VoidCallback? onDelete, onLogOut;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final enlarged = MediaQuery.textScalerOf(context).scale(1) > 1;
    final delete = AppButton(
      elementId: 'account.settings.delete',
      label: deleteLabel,
      type: AppButtonType.text,
      foregroundColor: roles.rose500,
      onPressed: onDelete,
    );
    return accountInstanceIdentity(
      context,
      elementId: 'account.settings.actions',
      componentId: 'account.settings-actions',
      sourceNode: '23168:227722',
      rawName: 'CTA Section',
      child: ButtonHitRegion(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(
            SettingsAccountInstanceMetrics.sheetActionPadding,
          ),
          child: Row(
            spacing: SettingsAccountInstanceMetrics.sheetActionGap,
            children: [
              if (enlarged) Flexible(child: delete) else delete,
              Expanded(
                flex: 2,
                child: AppButton(
                  elementId: 'account.settings.signout',
                  label: logoutLabel,
                  family: AppButtonFamily.fill,
                  backgroundColor: roles.rose500,
                  // D-250 / E-144: use the existing dark surface token as ink.
                  foregroundColor: roles.color('Surface/Base'),
                  onPressed: onLogOut,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
