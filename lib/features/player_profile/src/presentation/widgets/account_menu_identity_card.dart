import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'account_menu_avatar.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';

class AccountMenuIdentityCard extends StatelessWidget {
  const AccountMenuIdentityCard({
    super.key,
    required this.elementId,
    required this.name,
    required this.contact,
    required this.initial,
    required this.editLabel,
    required this.switchLabel,
    required this.onEdit,
    required this.onSwitch,
    this.image,
  });
  final String elementId, name, contact, initial, editLabel, switchLabel;
  final VoidCallback? onEdit, onSwitch;
  final ImageProvider<Object>? image;

  @override
  Widget build(BuildContext context) {
    assert(
      Theme.of(context).brightness == Brightness.dark,
      'D-231: Settings Light awaits design.',
    );
    final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
    final avatarText = SettingsAccountInstanceText.menuAvatar(persian: false);
    final extent = math.max(
      SettingsAccountInstanceMetrics.menuAvatarExtent,
      MediaQuery.textScalerOf(context).scale(avatarText.fontSize!) *
          avatarText.height!,
    );
    final overhangEnd =
        SettingsAccountInstanceMetrics.editBadgeStart +
        SettingsAccountInstanceMetrics.editBadgeExtent -
        SettingsAccountInstanceMetrics.menuAvatarExtent;
    final overhangBottom =
        SettingsAccountInstanceMetrics.editBadgeTop +
        SettingsAccountInstanceMetrics.editBadgeExtent -
        SettingsAccountInstanceMetrics.menuAvatarExtent;
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.menu-identity',
      sourceNode: '23168:224120',
      rawName: 'Account Card',
      child: ButtonHitRegion(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: roles.surfaceContainerBase,
            borderRadius: const BorderRadiusDirectional.all(
              Radius.circular(SettingsAccountInstanceMetrics.groupRadius),
            ),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(
              SettingsAccountInstanceMetrics.identityPadding,
            ),
            child: Row(
              spacing: SettingsAccountInstanceMetrics.identityGap,
              children: [
                SizedBox.square(
                  dimension: extent,
                  child: OverflowBox(
                    alignment: AlignmentDirectional.topStart,
                    minWidth: extent + overhangEnd,
                    maxWidth: extent + overhangEnd,
                    minHeight: extent + overhangBottom,
                    maxHeight: extent + overhangBottom,
                    child: ButtonHitTarget(
                      child: accountInstanceIdentity(
                        context,
                        elementId: '$elementId.edit',
                        componentId: 'account.menu-edit-control',
                        sourceNode: '23168:224124',
                        rawName: 'Edit Badge',
                        variants: {'enabled': (onEdit != null).toString()},
                        child: Semantics(
                          label: editLabel,
                          child: PressAction(
                            onPressed: onEdit,
                            style: const ButtonStyle(
                              padding: WidgetStatePropertyAll(EdgeInsets.zero),
                              minimumSize: WidgetStatePropertyAll(Size.zero),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                PositionedDirectional(
                                  start: 0,
                                  top: 0,
                                  width: extent,
                                  height: extent,
                                  child: AccountMenuAvatar(
                                    elementId: '$elementId.avatar',
                                    initial: initial,
                                    usage: AccountMenuAvatarUsage.identityCard,
                                    image: image,
                                  ),
                                ),
                                PositionedDirectional(
                                  end: 0,
                                  bottom: 0,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: roles.surfaceContainerHigh,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: roles.surfaceContainerBase,
                                        width: SettingsAccountInstanceMetrics
                                            .editBadgeBorder,
                                      ),
                                    ),
                                    child: const SizedBox.square(
                                      dimension: SettingsAccountInstanceMetrics
                                          .editBadgeExtent,
                                      child: Center(
                                        child: AccountSourceArtwork(
                                          SettingsAccountArtwork.edit,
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
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        textAlign: TextAlign.start,
                        style: SettingsAccountInstanceText.identityName(
                          persian: false,
                        ).copyWith(color: roles.onSurfaceEmphasis),
                      ),
                      Text(
                        contact,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.start,
                        style: SettingsAccountInstanceText.identityContact(
                          persian: false,
                        ).copyWith(color: roles.onSurfaceBase),
                      ),
                    ],
                  ),
                ),
                accountInstanceIdentity(
                  context,
                  elementId: '$elementId.switch',
                  componentId: 'account.menu-switch-control',
                  sourceNode: '23168:224131',
                  rawName: 'Switch Account Button',
                  child: ButtonHitTarget(
                    child: Semantics(
                      label: switchLabel,
                      child: PressAction(
                        onPressed: onSwitch,
                        style: const ButtonStyle(
                          padding: WidgetStatePropertyAll(EdgeInsets.zero),
                          minimumSize: WidgetStatePropertyAll(Size.zero),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: WidgetStatePropertyAll(CircleBorder()),
                        ),
                        child: SizedBox.square(
                          dimension:
                              SettingsAccountInstanceMetrics.switchExtent,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: roles.surfaceContainerHigh,
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: AccountSourceArtwork(
                                SettingsAccountArtwork.expand,
                              ),
                            ),
                          ),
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
    );
  }
}
