import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'settings_source_identity.dart';
import 'settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;

enum AddressCardUsage { saved, selected, unselected }

class AddressSavedCard extends StatelessWidget {
  const AddressSavedCard({
    super.key,
    required this.elementId,
    required this.title,
    required this.address,
    required this.detail,
    required this.editLabel,
    required this.icon,
    this.recipient,
    this.defaultLabel,
    this.onEdit,
    this.onSelect,
    this.usage = AddressCardUsage.saved,
  });
  final String elementId, title, address, detail, editLabel;
  final String? recipient, defaultLabel;
  final SettingsAccountArtwork icon;
  final VoidCallback? onEdit;
  final VoidCallback? onSelect;
  final AddressCardUsage usage;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final content = accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.address-card',
      sourceNode: usage == AddressCardUsage.saved
          ? '23168:227323'
          : usage == AddressCardUsage.selected
          ? '23168:218206'
          : '23168:218207',
      rawName: 'Address Card',
      variants: {
        'default': (defaultLabel != null).toString(),
        'usage': usage.name,
      },
      child: Container(
        decoration: BoxDecoration(
          color: roles.surfaceContainerHigh,
          borderRadius: BorderRadiusDirectional.circular(_M.bioInputRadius),
          border: usage == AddressCardUsage.selected
              ? Border.all(
                  color: SettingsAccountInstanceColors.primary,
                  width: _M.bioInputBorder,
                )
              : null,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(_M.sectionPadding),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _M.bioGap,
            children: [
              Container(
                width: _M.passwordOptionIconTile,
                height: _M.passwordOptionIconTile,
                decoration: BoxDecoration(
                  color: roles.surfaceContainerHighest,
                  borderRadius: BorderRadiusDirectional.circular(
                    _M.passwordOptionIconRadius,
                  ),
                ),
                alignment: AlignmentDirectional.center,
                child: AccountSourceArtwork(icon),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _M.gameContentGap,
                  children: [
                    Wrap(
                      spacing: _M.bioLabelGap,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          title,
                          style: _T
                              .gameTitle(persian: persian)
                              .copyWith(color: roles.onSurfaceEmphasis),
                        ),
                        if (defaultLabel case final label?)
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: roles.surfaceContainerBase,
                              borderRadius: BorderRadiusDirectional.circular(
                                SettingsAccountInstanceMetrics.badgeRadius,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: SettingsAccountInstanceMetrics
                                    .badgePaddingInline,
                                vertical: SettingsAccountInstanceMetrics
                                    .badgePaddingBlock,
                              ),
                              child: Text(
                                label,
                                style: _T
                                    .deliveryStatus(persian: persian)
                                    .copyWith(color: roles.onSurfaceEmphasis),
                              ),
                            ),
                          ),
                      ],
                    ),
                    Text(
                      address,
                      style: _T
                          .inviteSection(persian: persian)
                          .copyWith(color: roles.onSurfaceBase),
                    ),
                    Text(
                      detail,
                      style: _T
                          .mapDetail(persian: persian)
                          .copyWith(color: roles.onSurfaceVariant),
                    ),
                    if (recipient case final text?)
                      Text(
                        text,
                        style: _T
                            .mapDetail(persian: persian)
                            .copyWith(color: roles.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
              if (usage != AddressCardUsage.saved)
                AppRadioMark(
                  elementId: '$elementId.mark',
                  selected: usage == AddressCardUsage.selected,
                ),
              if (usage == AddressCardUsage.saved)
                Semantics(
                  label: editLabel,
                  button: true,
                  child: PressAction(
                    onPressed: onEdit,
                    style: ButtonStyle(
                      minimumSize: const WidgetStatePropertyAll(
                        Size.square(
                          SettingsAccountInstanceMetrics.switchExtent,
                        ),
                      ),
                      padding: const WidgetStatePropertyAll(
                        EdgeInsetsDirectional.zero,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      backgroundColor: WidgetStatePropertyAll(
                        roles.surfaceContainerHighest,
                      ),
                      shape: const WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadiusDirectional.all(
                            Radius.circular(_M.gameActionRadius),
                          ),
                        ),
                      ),
                    ),
                    child: const AccountSourceArtwork(
                      SettingsAccountArtwork.addressEdit,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (usage == AddressCardUsage.saved) return content;
    return Semantics(
      selected: usage == AddressCardUsage.selected,
      button: true,
      enabled: onSelect != null,
      label: selectionLabel(title, address),
      child: PressAction(
        onPressed: onSelect,
        style: const ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size.zero),
          padding: WidgetStatePropertyAll(EdgeInsetsDirectional.zero),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: content,
      ),
    );
  }
}

String selectionLabel(String title, String address) => '$title, $address';
