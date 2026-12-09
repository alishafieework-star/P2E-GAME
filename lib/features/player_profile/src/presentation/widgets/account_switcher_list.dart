import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'account_menu_avatar.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';

class AccountSwitcherList extends StatelessWidget {
  const AccountSwitcherList({
    super.key,
    required this.elementId,
    required this.accounts,
    required this.addAccount,
  });
  final String elementId;
  final List<Widget> accounts;
  final Widget addAccount;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final rows = [...accounts, addAccount];
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.switch-list',
      sourceNode: '23168:224249',
      rawName: 'Accounts Card',
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: SettingsAccountInstanceMetrics.switchBodyPaddingInline,
          end: SettingsAccountInstanceMetrics.switchBodyPaddingInline,
          bottom: SettingsAccountInstanceMetrics.switchBodyPaddingBottom,
        ),
        child: ClipRRect(
          borderRadius: const BorderRadiusDirectional.all(
            Radius.circular(SettingsAccountInstanceMetrics.switchCardRadius),
          ),
          child: ColoredBox(
            color: roles.surfaceContainerHigh,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i != 0)
                    SizedBox(
                      height: SettingsAccountInstanceMetrics.dividerExtent,
                      child: ColoredBox(color: roles.surfaceContainerBase),
                    ),
                  rows[i],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AccountSwitcherRow extends StatelessWidget {
  const AccountSwitcherRow({
    super.key,
    required this.elementId,
    required this.name,
    required this.contact,
    required this.initial,
    required this.selected,
    required this.onPressed,
    this.image,
  });
  final String elementId, name, contact, initial;
  final bool selected;
  final ImageProvider<Object>? image;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.switch-row',
      sourceNode: '23168:224250',
      rawName: 'Account',
      variants: {'selected': selected.toString()},
      child: Semantics(
        selected: selected,
        child: PressAction(
          onPressed: onPressed,
          pressedScale: ButtonMotion.rowPressedScale,
          style: const ButtonStyle(
            padding: WidgetStatePropertyAll(EdgeInsets.zero),
            minimumSize: WidgetStatePropertyAll(Size.zero),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(
              SettingsAccountInstanceMetrics.switchRowPadding,
            ),
            child: Row(
              spacing: SettingsAccountInstanceMetrics.switchRowGap,
              children: [
                AccountMenuAvatar(
                  elementId: '$elementId.avatar',
                  initial: initial,
                  usage: AccountMenuAvatarUsage.accountSwitcher,
                  image: image,
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: SettingsAccountInstanceText.statValue(
                          persian: persian,
                        ).copyWith(color: roles.onSurfaceEmphasis),
                      ),
                      Text(
                        contact,
                        textDirection: TextDirection.ltr,
                        style: SettingsAccountInstanceText.statLabel(
                          persian: persian,
                        ).copyWith(color: roles.onSurfaceBase),
                      ),
                    ],
                  ),
                ),
                SizedBox.square(
                  dimension:
                      SettingsAccountInstanceMetrics.switchSelectedExtent,
                  child: selected
                      ? const AccountSourceArtwork(
                          SettingsAccountArtwork.selected,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AccountSwitcherAdd extends StatelessWidget {
  const AccountSwitcherAdd({
    super.key,
    required this.elementId,
    required this.label,
    required this.onPressed,
  });
  final String elementId, label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.switch-add',
      sourceNode: '23168:224259',
      rawName: 'Add another account',
      child: PressAction(
        onPressed: onPressed,
        pressedScale: ButtonMotion.rowPressedScale,
        style: const ButtonStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.zero),
          minimumSize: WidgetStatePropertyAll(Size.zero),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(
            SettingsAccountInstanceMetrics.switchRowPadding,
          ),
          child: Row(
            spacing: SettingsAccountInstanceMetrics.switchRowGap,
            children: [
              Container(
                width: SettingsAccountInstanceMetrics.switchAvatarExtent,
                height: SettingsAccountInstanceMetrics.switchAvatarExtent,
                decoration: BoxDecoration(
                  color: roles.surfaceContainerBase,
                  borderRadius: const BorderRadiusDirectional.all(
                    Radius.circular(
                      SettingsAccountInstanceMetrics.switchAddIconRadius,
                    ),
                  ),
                ),
                child: const Center(
                  child: AccountSourceArtwork(
                    SettingsAccountArtwork.addAccount,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  label,
                  style: SettingsAccountInstanceText.statValue(
                    persian: Directionality.of(context) == TextDirection.rtl,
                  ).copyWith(color: roles.onSurfaceEmphasis),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
