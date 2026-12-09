import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;

class ProfileEditAvatar extends StatelessWidget {
  const ProfileEditAvatar({
    super.key,
    required this.caption,
    required this.avatar,
    this.onChoose,
  });
  final String caption;
  final Widget avatar;
  final VoidCallback? onChoose;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
    return accountInstanceIdentity(
      context,
      elementId: 'account.edit.avatar-control',
      componentId: 'account.profile-edit-avatar',
      sourceNode: '23168:224761',
      rawName: 'Avatar Block',
      variants: {'enabled': (onChoose != null).toString()},
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          vertical: _M.identityPaddingBlock,
        ),
        child: Column(
          spacing: _M.identityGap,
          children: [
            Semantics(
              label: caption,
              button: true,
              enabled: onChoose != null,
              onTap: onChoose,
              child: ExcludeSemantics(
                child: PressAction(
                  onPressed: onChoose,
                  style: const ButtonStyle(
                    padding: WidgetStatePropertyAll(EdgeInsets.zero),
                    minimumSize: WidgetStatePropertyAll(Size.zero),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  pressedScale: ButtonMotion.rowPressedScale,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      avatar,
                      PositionedDirectional(
                        end: -_M.editAvatarOverhang,
                        bottom: -_M.editAvatarOverhang,
                        child: SizedBox.square(
                          key: const ValueKey(
                            'account.edit.avatar.source-badge',
                          ),
                          dimension: _M.editAvatarBadge,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: SettingsAccountInstanceColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: roles.surfaceBase,
                                width: _M.editAvatarBadgeStroke,
                                strokeAlign: BorderSide.strokeAlignOutside,
                              ),
                            ),
                            child: Center(
                              child: AssetAppIcon(
                                AppIconId.edit,
                                size: _M.editAvatarGlyph,
                                color: SettingsAccountInstanceColors.onPrimary,
                                decorative: true,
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
            ExcludeSemantics(
              child: Text(
                caption,
                textAlign: TextAlign.center,
                style: SettingsProfileInstanceText.gameMeta(
                  persian: Directionality.of(context) == TextDirection.rtl,
                ).copyWith(color: roles.onSurfaceMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
