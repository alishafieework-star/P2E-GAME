import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import 'games_component_identity.dart';
import 'games_item_parts.dart';

class SearchSuggestionRow extends StatelessWidget {
  const SearchSuggestionRow({
    super.key,
    required this.elementId,
    required this.rank,
    required this.title,
    this.icon,
    this.image,
    this.onPressed,
    this.runtimeLocator,
  }) : assert(icon != null || image != null);

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final String rank, title;
  final AppIcon? icon;
  final ImageProvider? image;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return gamesComponentIdentity(
      context,
      elementId: elementId,
      componentId: 'games.search-suggestion-row',
      sourceNode: '19191:22421',
      sourceName: 'Top search row',
      locator: runtimeLocator,

      child: GamesItemAction(
        onPressed: onPressed,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: BorderDirectional(
              bottom: BorderSide(
                width: GamesComponentMetrics.suggestionDivider,
                color: GameDetailsRoles.reviewDivider.resolve(context),
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(
              GamesComponentMetrics.categoryPadding,
            ),
            child: Row(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: GamesComponentMetrics.suggestionRankWidth,
                  ),
                  child: Text(
                    rank,
                    textAlign: TextAlign.center,
                    style: GamesComponentText.rowTitle.copyWith(
                      color: GameDetailsRoles.emphasis.resolve(context),
                    ),
                  ),
                ),
                const SizedBox(width: GamesComponentMetrics.suggestionGap),
                if (image case final ImageProvider artwork)
                  GamesItemImage(
                    image: artwork,
                    extent: GamesComponentMetrics.suggestionIcon,
                  )
                else
                  ExcludeSemantics(
                    child: SizedBox.square(
                      dimension: GamesComponentMetrics.suggestionIcon,
                      child: Center(child: icon),
                    ),
                  ),
                const SizedBox(width: GamesComponentMetrics.suggestionGap),
                Expanded(child: GamesItemText(title: title)),
                const SizedBox(width: GameDetailsTokens.cardGap),
                const SizedBox.square(
                  dimension: GamesComponentMetrics.suggestionIcon,
                  child: Center(child: AssetAppIcon(AppIconId.chevronRight)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
