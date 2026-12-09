import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import 'games_component_identity.dart';
import 'games_item_parts.dart';

class StudioSearchResultRow extends StatelessWidget {
  const StudioSearchResultRow({
    super.key,
    required this.elementId,
    required this.logo,
    required this.name,
    required this.summary,
    this.verificationMark,
    this.onPressed,
    this.runtimeLocator,
  });

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final ImageProvider logo;
  final String name, summary;
  final AppIcon? verificationMark;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return gamesComponentIdentity(
      context,
      elementId: elementId,
      componentId: 'games.studio-search-result-row',
      sourceNode: '19218:24909',
      sourceName: 'Studio search result',
      locator: runtimeLocator,

      child: GamesItemAction(
        onPressed: onPressed,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            GameDetailsTokens.cardPadding,
            GameDetailsTokens.cardPadding,
            GameDetailsTokens.cardPadding,
            0,
          ),
          child: Row(
            children: [
              GamesItemImage(
                image: logo,
                extent: GameDetailsTokens.studioLogo,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: GameDetailsTokens.cardGap),
              Expanded(
                child: GamesItemText(
                  title: name,
                  detail: summary,
                  mark: verificationMark,
                  titleStyle: GamesComponentText.studioTitle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
