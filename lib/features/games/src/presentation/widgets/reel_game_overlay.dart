import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import 'games_component_identity.dart';
import 'games_item_parts.dart';

class ReelGameOverlay extends StatelessWidget {
  const ReelGameOverlay({
    super.key,
    required this.elementId,
    required this.gameIcon,
    required this.gameName,
    required this.creator,
    required this.caption,
    required this.actionLabel,
    this.onGameAction,
    this.runtimeLocator,
  });

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final ImageProvider gameIcon;
  final String gameName, creator, caption, actionLabel;
  final VoidCallback? onGameAction;

  @override
  Widget build(BuildContext context) {
    return gamesComponentIdentity(
      context,
      elementId: elementId,
      componentId: 'games.reel-game-overlay',
      sourceNode: '19347:23882',
      sourceName: 'Reel Info',
      locator: runtimeLocator,

      child: Padding(
        padding: const EdgeInsetsDirectional.all(GameDetailsTokens.cardPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                GamesItemImage(
                  image: gameIcon,
                  extent: GamesComponentMetrics.reelOverlayIcon,
                ),
                const SizedBox(width: GamesComponentMetrics.reelOverlayGap),
                Expanded(
                  child: GamesItemText(
                    title: gameName,
                    detail: creator,
                    titleStyle: GamesComponentText.reelOverlayName,
                    detailStyle: GamesComponentText.reelOverlayCreator,
                  ),
                ),
              ],
            ),
            const SizedBox(height: GamesComponentMetrics.reelOverlayGap),
            Text(
              caption,
              style: GamesComponentText.reelOverlayCaption.copyWith(
                color: GameDetailsRoles.emphasis.resolve(context),
              ),
            ),
            const SizedBox(height: GamesComponentMetrics.reelOverlayGap),
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: GamesComponentMetrics.reelCtaHeight,
              ),
              child: AppButton(
                elementId: '$elementId.game-action',
                runtimeLocator: runtimeLocator?.slot('game-action'),
                label: actionLabel,
                onPressed: onGameAction,
                family: AppButtonFamily.fill,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
