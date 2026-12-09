import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:mygame_p2e/shared/widgets/price_tag.dart';
import 'package:p2e_design_system/design_system.dart';

import '../details/widgets/game_surface.dart';
import 'games_card_artwork.dart';
import 'games_component_identity.dart';

class ComingSoonCard extends StatelessWidget {
  const ComingSoonCard({
    super.key,
    required this.elementId,
    required this.artwork,
    required this.title,
    required this.dateLabel,

    required this.rewardAmount,
    required this.rewardUnit,
    required this.actionLabel,
    this.tagLabel,
    this.rewardDetail,
    this.onAction,
    this.runtimeLocator,
  });

  final String elementId,
      title,
      dateLabel,
      rewardAmount,
      rewardUnit,
      actionLabel;
  final String? tagLabel, rewardDetail;
  final ImageProvider artwork;

  final VoidCallback? onAction;
  final UiRuntimeLocator? runtimeLocator;

  @override
  Widget build(BuildContext context) {
    final locator = UiIdentityScope.resolve(context, override: runtimeLocator);
    final meta = GamesComponentText.comingSoonMeta.copyWith(
      color: GameDetailsRoles.variant.resolve(context),
    );
    final reward = PriceTag(
      elementId: '$elementId.reward',
      runtimeLocator: locator?.slot('reward'),
      size: PriceTagSize.small,
      style: PriceTagStyle.overlay,
      amount: rewardAmount,
      unit: rewardUnit,
    );
    final action = AppButton(
      elementId: '$elementId.action',
      runtimeLocator: locator?.slot('action'),
      label: actionLabel,
      family: AppButtonFamily.fill,
      size: AppButtonSize.large,
      tone: AppButtonTone.accent,
      onPressed: onAction,
    );
    return gamesComponentIdentity(
      context,
      elementId: elementId,
      componentId: 'games.coming-soon-card',
      sourceNode: '19397:24451',
      sourceName: 'Coming soon card',
      locator: locator,
      child: ClipRRect(
        borderRadius: const BorderRadiusDirectional.all(
          Radius.circular(GamesComponentMetrics.eventRadius),
        ),
        child: GameSurface(
          radius: GamesComponentMetrics.eventRadius,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GamesCardArtwork(
                image: artwork,
                height: GamesComponentMetrics.comingSoonMediaHeight,
                tagLabel: tagLabel,
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  GamesComponentMetrics.comingSoonInset,
                  GamesComponentMetrics.comingSoonTop,
                  GamesComponentMetrics.comingSoonInset,
                  GamesComponentMetrics.comingSoonInset,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  spacing: GamesComponentMetrics.comingSoonGap,
                  children: [
                    Text(
                      title,
                      style: GamesComponentText.comingSoonTitle.copyWith(
                        color: GameDetailsRoles.emphasis.resolve(context),
                      ),
                    ),
                    Text(dateLabel, style: meta),
                    Wrap(
                      spacing: GamesComponentMetrics.comingSoonGap,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        reward,
                        if (rewardDetail case final String detail)
                          Text(detail, style: meta),
                      ],
                    ),
                    action,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
