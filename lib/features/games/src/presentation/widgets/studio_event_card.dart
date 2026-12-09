import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:mygame_p2e/shared/widgets/price_tag.dart';
import 'package:p2e_design_system/design_system.dart';

import '../details/widgets/game_surface.dart';
import 'games_card_artwork.dart';
import 'games_component_identity.dart';
import 'games_item_parts.dart';

class StudioEventCard extends StatelessWidget {
  const StudioEventCard({
    super.key,
    required this.elementId,
    required this.artwork,
    required this.title,
    required this.countdown,
    required this.gameIcon,
    required this.gameName,
    required this.rewardAmount,
    required this.rewardUnit,
    required this.actionLabel,
    this.tagLabel,
    this.titleNote,
    this.live = false,
    this.onAction,
    this.runtimeLocator,
  });

  final String elementId,
      title,
      countdown,
      rewardAmount,
      rewardUnit,
      actionLabel;
  final String? tagLabel, titleNote;
  final bool live;
  final ImageProvider artwork;
  final ImageProvider gameIcon;
  final String gameName;
  final VoidCallback? onAction;
  final UiRuntimeLocator? runtimeLocator;

  @override
  Widget build(BuildContext context) {
    final locator = UiIdentityScope.resolve(context, override: runtimeLocator);
    final meta = GamesComponentText.eventMeta.copyWith(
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
      size: AppButtonSize.small,
      backgroundColor: const ThemedRole(
        dark: 'Surface Container/High',
        light: 'Surface Container/High',
      ).resolve(context),
      foregroundColor: const ThemedRole(
        dark: 'Alpha/White',
        light: 'Alpha/White',
      ).resolve(context),
      onPressed: onAction,
    );
    final scaledText =
        MediaQuery.textScalerOf(context).scale(meta.fontSize!) > meta.fontSize!;
    return gamesComponentIdentity(
      context,
      elementId: elementId,
      componentId: 'games.studio-event-card',
      sourceNode: '19397:24327',
      sourceName: 'Studio event card',
      locator: locator,
      child: SizedBox(
        width: GamesComponentMetrics.eventWidth,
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
                  height: GamesComponentMetrics.eventMediaHeight,
                  tagLabel: tagLabel,
                  live: live,
                  shade: true,
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    GamesComponentMetrics.eventInset,
                    GamesComponentMetrics.eventBodyTop,
                    GamesComponentMetrics.eventInset,
                    GamesComponentMetrics.eventBodyBottom,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    spacing: GamesComponentMetrics.eventContentGap,
                    children: [
                      Row(
                        children: [
                          GamesItemImage(
                            image: gameIcon,
                            extent: GamesComponentMetrics.reelGameIcon,
                            radius: GamesComponentMetrics.reelGameRadius,
                          ),
                          const SizedBox(
                            width: GamesComponentMetrics.eventContentGap,
                          ),
                          Expanded(child: Text(gameName, style: meta)),
                        ],
                      ),
                      Text.rich(
                        TextSpan(
                          text: title,
                          children: [
                            if (titleNote case final String note)
                              TextSpan(text: ' · $note', style: meta),
                          ],
                        ),
                        style: GamesComponentText.eventTitle.copyWith(
                          color: GameDetailsRoles.emphasis.resolve(context),
                        ),
                      ),
                      if (scaledText)
                        Wrap(
                          spacing: GamesComponentMetrics.searchGap,
                          runSpacing: GamesComponentMetrics.eventContentGap,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            reward,
                            Text(countdown, style: meta),
                            action,
                          ],
                        )
                      else
                        Row(
                          children: [
                            reward,
                            const SizedBox(
                              width: GamesComponentMetrics.searchGap,
                            ),
                            Expanded(child: Text(countdown, style: meta)),
                            const SizedBox(
                              width: GamesComponentMetrics.searchGap,
                            ),
                            action,
                          ],
                        ),
                    ],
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
