import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'player_hub_widgets.dart';

import 'package:mygame_p2e/shared/tokens/generated/player_profile.g.dart';

class PlayerHubPillAction extends StatelessWidget {
  const PlayerHubPillAction({super.key, required this.label, this.onPressed});
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => PressAction(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      padding: EdgeInsets.zero,
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(
          color: SkinTheme.of(context)
              .valuesFor(Theme.of(context).brightness)
              .color('Outline/Base'),
          width: PlayerProfileMetrics.actionBorder,
        ),
        borderRadius: BorderRadiusDirectional.circular(
          PlayerProfileMetrics.actionRadius,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: PlayerProfileMetrics.actionHeight,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: PlayerProfileMetrics.cardPadding,
            vertical: PlayerProfileMetrics.achievementGap,
          ),
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: PlayerProfileText.action.copyWith(
                color: PlayerProfilePaints.action.resolve(context),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// HTML .ri:64px artwork, compact metadata and the separate Open control.
class PlayerHubInstalledGame extends StatelessWidget {
  const PlayerHubInstalledGame({
    super.key,
    required this.item,
    required this.openLabel,
    this.onOpen,
  });
  final PlayerHubTileData item;
  final String openLabel;
  final VoidCallback? onOpen;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final action = PlayerHubPillAction(label: openLabel, onPressed: onOpen);
    final enlarged = MediaQuery.textScalerOf(context).scale(1) > 1;
    final identity = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox.square(
          dimension: PlayerProfileMetrics.gameIcon,
          child: ClipRRect(
            borderRadius: BorderRadiusDirectional.circular(
              PlayerProfileMetrics.inset,
            ),
            child: item.icon == null
                ? null
                : Image.network(
                    item.icon.toString(),
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
          ),
        ),
        const SizedBox(width: PlayerProfileMetrics.statsPadding),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: PlayerProfileText.rank.copyWith(
                  color: roles.color('On Surface/Emphasis'),
                ),
              ),
              Text(
                item.subtitle,
                style: PlayerProfileText.caption.copyWith(
                  color: roles.color('On Surface/Base'),
                ),
              ),
              const SizedBox(height: PlayerProfileMetrics.badgeVertical),
              Wrap(
                spacing: PlayerProfileMetrics.achievementGap,
                runSpacing: PlayerProfileMetrics.achievementGap,
                children: [
                  if (item.value.isNotEmpty) _Stat(item.value, AppIconId.star),
                  if (item.caption.isNotEmpty)
                    _Stat(item.caption, AppIconId.download),
                ],
              ),
            ],
          ),
        ),
        if (!enlarged) ...[
          const SizedBox(width: PlayerProfileMetrics.statsPadding),
          action,
        ],
      ],
    );
    return enlarged
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              identity,
              const SizedBox(height: PlayerProfileMetrics.gap),
              action,
            ],
          )
        : identity;
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.text, this.icon);
  final String text;
  final AppIconId icon;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: roles.color('Surface Container/Base'),
        borderRadius: BorderRadiusDirectional.circular(
          PlayerProfileMetrics.smallGap,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: PlayerProfileMetrics.badgeHeight,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: PlayerProfileMetrics.smallGap,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AssetAppIcon(
                icon,
                size: PlayerProfileMetrics.reviewGlyph,
                color: roles.color('On Surface/Base'),
                decorative: true,
              ),
              const SizedBox(width: PlayerProfileMetrics.badgeTextLift),
              Text(
                text,
                style: PlayerProfileText.badge.copyWith(
                  color: roles.color('On Surface/Base'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
