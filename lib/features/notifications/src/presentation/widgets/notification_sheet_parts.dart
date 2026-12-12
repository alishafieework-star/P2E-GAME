import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;

/// Sheet title on the shared invite-sheet text style.
class NotificationSheetTitle extends StatelessWidget {
  const NotificationSheetTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Semantics(
      header: true,
      child: Text(
        text,
        style: _T
            .inviteSheetTitle(
              persian: Directionality.of(context) == TextDirection.rtl,
            )
            .copyWith(color: roles.onSurfaceEmphasis),
      ),
    );
  }
}

/// Save (filled) over Cancel (text), as in the three Figma sheets.
class NotificationSheetActions extends StatelessWidget {
  const NotificationSheetActions({
    super.key,
    required this.idPrefix,
    required this.save,
    required this.cancel,
    required this.onSave,
    required this.onCancel,
    this.extra,
  });

  final String idPrefix, save, cancel;
  final VoidCallback? onSave;
  final VoidCallback onCancel;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _M.inviteSheetButtonGap,
      children: [
        AppButton(
          elementId: '$idPrefix.save',
          family: AppButtonFamily.fill,
          label: save,
          onPressed: onSave,
          backgroundColor: SettingsAccountInstanceColors.primary,
          foregroundColor: SettingsAccountInstanceColors.onPrimary,
        ),
        ?extra,
        AppButton(
          elementId: '$idPrefix.cancel',
          family: AppButtonFamily.fill,
          type: AppButtonType.text,
          label: cancel,
          onPressed: onCancel,
          foregroundColor: roles.onSurfaceEmphasis,
        ),
      ],
    );
  }
}
