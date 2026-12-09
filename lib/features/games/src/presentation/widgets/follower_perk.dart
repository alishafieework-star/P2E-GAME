import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import 'games_component_identity.dart';
import 'games_item_parts.dart';

enum FollowerPerkState { locked, active }

class StudioPerkLockIcon extends AppIcon {
  const StudioPerkLockIcon({super.key});

  @override
  String get iconId => 'source.games-studio-perk-lock';

  @override
  AppIcon withStyle(AppIconStyle style) => this;

  @override
  AppIcon forControl(AppIconStyle style) => this;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/images/games/studio_perk_lock.svg',
    excludeFromSemantics: true,
  );
}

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
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: locked
                        ? const ThemedRole(
                            dark: 'Surface Container/High',
                            light: 'Surface Container/High',
                          ).resolve(context)
                        : GamesComponentPaints.perkPlate.resolve(context),
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(
                    dimension: GamesComponentMetrics.perkIcon,
                    child: Center(
                      child: SizedBox.square(
                        dimension: GamesComponentMetrics.perkIcon / 2,
                        child: icon,
                      ),
                    ),
                  ),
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
                  tone: AppButtonTone.accent,
                )
              else if (!locked)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: GamesComponentPaints.perkStatus
                        .resolve(context)
                        .withValues(
                          alpha: GamesComponentMetrics.perkStatusOpacity,
                        ),
                    borderRadius: const BorderRadius.all(
                      Radius.circular(GamesComponentMetrics.perkPillRadius),
                    ),
                  ),
                  child: const SizedBox(
                    width: GamesComponentMetrics.perkPillWidth,
                    height: GamesComponentMetrics.perkPillHeight,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
