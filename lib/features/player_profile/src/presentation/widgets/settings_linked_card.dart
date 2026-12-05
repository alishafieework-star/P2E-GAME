import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'account_instance_identity.dart';
import 'settings_group.dart';

typedef _M = SettingsProfileInstanceMetrics;

/// Layer2 source instance. Callers supply server display strings and actions.
class SettingsLinkedCard extends StatelessWidget {
  const SettingsLinkedCard({
    super.key,
    required this.id,
    required this.name,
    required this.accountLabel,
    required this.connectedLabel,
    required this.disconnectLabel,
    required this.icon,
    this.onDisconnect,
  });
  final String id, name, accountLabel, connectedLabel, disconnectLabel;
  final AppIcon icon;
  final VoidCallback? onDisconnect;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final adaptive = MediaQuery.textScalerOf(context).scale(1) > 1;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _M.inviteLabelInset,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: _M.inviteStatsGap,
          runSpacing: _M.inviteLabelInset,
          children: [
            Text(
              name,
              style: SettingsProfileInstanceText.gameTitle(persian: persian)
                  .copyWith(color: roles.onSurfaceEmphasis),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: SettingsProfileInstanceColors.linkedConnectedContainer,
                borderRadius: BorderRadiusDirectional.circular(
                  _M.linkedBadgeRadius,
                ),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: _M.linkedBadgeInline,
                  vertical: _M.linkedBadgeBlock,
                ),
                child: Text(
                  connectedLabel,
                  style:
                      SettingsProfileInstanceText.gameStatus(
                        persian: persian,
                      ).copyWith(
                        color: SettingsProfileInstanceColors.linkedConnected,
                      ),
                ),
              ),
            ),
          ],
        ),
        Text(
          accountLabel,
          style: SettingsProfileInstanceText.bioOptional(persian: persian)
              .copyWith(color: roles.onSurfaceVariant),
        ),
      ],
    );
    final action = PressAction(
      key: ValueKey('account.linked.$id.disconnect'),
      onPressed: onDisconnect,
      style: const ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size.zero),
        padding: WidgetStatePropertyAll(EdgeInsets.zero),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: roles.surfaceContainerLow,
          border: Border.all(
            color: roles.outlineVariant,
            width: _M.linkedActionStroke,
          ),
          borderRadius: BorderRadiusDirectional.circular(_M.backBarRadius),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _M.linkedActionMinimum),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: _M.bioGap,
              vertical: _M.inviteLabelInset,
            ),
            child: Center(
              child: Text(
                disconnectLabel,
                style: SettingsProfileInstanceText.bioLabel(persian: persian)
                    .copyWith(color: roles.rose500),
              ),
            ),
          ),
        ),
      ),
    );
    final leading = DecoratedBox(
      decoration: BoxDecoration(
        color: roles.surfaceContainerHigh,
        borderRadius: BorderRadiusDirectional.circular(_M.bioGap),
      ),
      child: SizedBox.square(
        dimension: _M.linkedTile,
        child: Center(child: icon),
      ),
    );
    return accountInstanceIdentity(
      context,
      elementId: 'account.linked.$id',
      componentId: 'account.linked-service-card',
      sourceNode: '23168:226231',
      rawName: 'Linked Account',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: roles.surfaceContainerBase,
          borderRadius: BorderRadiusDirectional.circular(_M.preferenceRadius),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(_M.bioGap),
          child: adaptive
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _M.bioGap,
                  children: [
                    Row(
                      spacing: _M.bioGap,
                      children: [
                        leading,
                        Expanded(child: content),
                      ],
                    ),
                    action,
                  ],
                )
              : Row(
                  spacing: _M.bioGap,
                  children: [
                    leading,
                    Expanded(child: content),
                    action,
                  ],
                ),
        ),
      ),
    );
  }
}

class LinkedServiceChoice extends StatelessWidget {
  const LinkedServiceChoice({
    super.key,
    required this.id,
    required this.name,
    required this.detail,
    required this.selected,
    this.onPressed,
  });
  final String id, name, detail;
  final bool selected;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      checked: selected,
      inMutuallyExclusiveGroup: true,
      enabled: onPressed != null,
      child: PressAction(
        key: ValueKey('account.linked.choice.$id'),
        onPressed: onPressed,
        style: const ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size.zero),
          padding: WidgetStatePropertyAll(EdgeInsets.zero),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: _M.preferencePaddingInline,
            vertical: _M.preferencePaddingBlock,
          ),
          child: Row(
            spacing: _M.preferenceGap,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _M.statGap,
                  children: [
                    Text(
                      name,
                      style: SettingsProfileInstanceText.summaryLabel(
                        persian: persian,
                      ).copyWith(color: roles.onSurfaceBase),
                    ),
                    Text(
                      detail,
                      style: SettingsProfileInstanceText.linkedChoiceDetail(
                        persian: persian,
                      ).copyWith(color: roles.onSurfaceMuted),
                    ),
                  ],
                ),
              ),
              // Original source Radio geometry is reused from the local registry.
              SettingsChoiceMark(selected: selected),
            ],
          ),
        ),
      ),
    );
  }
}
