import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_menu_item.g.dart';

enum AccountMenuActionKind { manageAccount, plus }

class AccountMenuAction extends StatelessWidget {
  const AccountMenuAction({
    super.key,
    required this.elementId,
    required this.kind,
    required this.label,
    required this.onPressed,
  });
  final String elementId;
  final AccountMenuActionKind kind;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    assert(
      Theme.of(context).brightness == Brightness.dark,
      'D-231: Settings Light awaits design.',
    );
    final manage = kind == AccountMenuActionKind.manageAccount;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.menu-action',
      sourceNode: manage ? '23168:224137' : '23168:224141',
      rawName: manage ? 'Manage your My Game account' : 'Get My Game Plus',
      variants: {'kind': kind.name, 'enabled': (onPressed != null).toString()},
      child: PressAction(
        onPressed: onPressed,
        pressedScale: ButtonMotion.rowPressedScale,
        style: const ButtonStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.zero),
          minimumSize: WidgetStatePropertyAll(Size.zero),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: roles.surfaceContainerBase,
            borderRadius: const BorderRadiusDirectional.all(
              Radius.circular(SettingsAccountInstanceMetrics.groupRadius),
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: SettingsMenuItemMetrics.minimumHeight,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: SettingsMenuItemMetrics.paddingInline,
                vertical: SettingsMenuItemMetrics.paddingBlock,
              ),
              child: Row(
                spacing: SettingsMenuItemMetrics.gap,
                children: [
                  SizedBox(
                    width: manage
                        ? SettingsAccountInstanceMetrics.actionManageIconWidth
                        : SettingsMenuItemMetrics.iconExtent,
                    height: SettingsAccountInstanceMetrics.actionIconHeight,
                    child: Center(
                      child: AccountSourceArtwork(
                        manage
                            ? SettingsAccountArtwork.brand
                            : SettingsAccountArtwork.plus,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      label,
                      textAlign: TextAlign.start,
                      style: SettingsMenuItemText.label(
                        persian:
                            Directionality.of(context) == TextDirection.rtl,
                      ).copyWith(color: roles.onSurfaceEmphasis),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
