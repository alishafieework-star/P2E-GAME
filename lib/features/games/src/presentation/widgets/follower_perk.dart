import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'games_component_identity.dart';
import 'games_item_parts.dart';

enum FollowerPerkState { locked, active }

class FollowerPerk extends StatelessWidget {
  const FollowerPerk({
    super.key,
    required this.elementId,
    required this.state,
    required this.title,
    required this.description,
    required this.icon,
    this.followLabel,
    this.onFollow,
    this.runtimeLocator,
  });

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final FollowerPerkState state;
  final String title, description;
  final AppIcon icon;
  final String? followLabel;
  final VoidCallback? onFollow;

  @override
  Widget build(BuildContext context) {
    final locked = state == FollowerPerkState.locked;
    return gamesComponentIdentity(
      context,
      elementId: elementId,
      componentId: 'games.follower-perk',
      sourceNode: locked ? '19397:24399' : '19400:24478',
      sourceName: 'Follower perk',
      locator: runtimeLocator,
      variants: {'state': state.name},
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: const BorderRadiusDirectional.all(
            Radius.circular(GameDetailsTokens.cardRadius),
          ),
          color: GameDetailsRoles.card.resolve(context),
          border: Border.all(
            color: locked
                ? GameDetailsRoles.reviewDivider.resolve(context)
                : GamesComponentPaints.perkActive.resolve(context),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: GameDetailsTokens.cardPadding,
            vertical: GamesComponentMetrics.perkVerticalPadding,
          ),
          child: Row(
            children: [
              ExcludeSemantics(
                child: SizedBox.square(
                  dimension: GamesComponentMetrics.perkIcon,
                  child: Center(child: icon),
                ),
              ),
              const SizedBox(width: GameDetailsTokens.cardGap),
              Expanded(
                child: GamesItemText(
                  title: title,
                  detail: description,
                  titleStyle: GamesComponentText.perkTitle,
                  detailStyle: GamesComponentText.perkBody,
                ),
              ),
              if (locked && followLabel != null)
                AppButton(
                  elementId: '$elementId.follow',
                  runtimeLocator: runtimeLocator?.slot('follow'),
                  label: followLabel!,
                  onPressed: onFollow,
                  size: AppButtonSize.small,
                  type: AppButtonType.tonal,
                )
              else if (!locked)
                const SizedBox.square(
                  dimension: GamesComponentMetrics.perkStatus,
                  child: Center(child: AssetAppIcon(AppIconId.check)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
