import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

/// D-327 provisional composition for the owner-approved photo picker.
class ProfilePhotoSourceOptions extends StatelessWidget {
  const ProfilePhotoSourceOptions({
    super.key,
    required this.title,
    required this.libraryLabel,
    required this.cameraLabel,
    required this.onChoose,
    required this.onCapture,
  });

  final String title, libraryLabel, cameraLabel;
  final VoidCallback onChoose, onCapture;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AccountMenuTokens.sectionGap,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: SettingsProfileInstanceText.inviteSheetTitle(
              persian: Directionality.of(context) == TextDirection.rtl,
            ).copyWith(color: roles.onSurfaceEmphasis),
          ),
        ),
        for (final (id, label, icon, action) in [
          ('library', libraryLabel, AppIconId.image, onChoose),
          ('camera', cameraLabel, AppIconId.videoCameraBack, onCapture),
        ])
          AppButton(
            elementId: 'account.edit.photo-source.$id',
            family: AppButtonFamily.fill,
            type: AppButtonType.tonal,
            backgroundColor: roles.surfaceContainerHigh,
            foregroundColor: roles.onSurfaceEmphasis,
            label: label,
            icon: AssetAppIcon(icon, decorative: true),
            iconMode: ButtonIconMode.outline,
            onPressed: action,
          ),
      ],
    );
  }
}
