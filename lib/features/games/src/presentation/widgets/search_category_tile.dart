import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import 'games_component_identity.dart';
import '../details/widgets/game_surface.dart';
import 'games_item_parts.dart';

enum SearchCategoryPalette { purple, cyan, emerald, pink }

class SearchCategoryTile extends StatelessWidget {
  const SearchCategoryTile({
    super.key,
    required this.elementId,
    required this.title,
    required this.countLabel,
    required this.icon,
    this.palette,
    this.onPressed,
    this.runtimeLocator,
  });

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final String title, countLabel;
  final AppIcon icon;
  final SearchCategoryPalette? palette;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tintName = switch (palette) {
      SearchCategoryPalette.purple => 'Purple',
      SearchCategoryPalette.cyan => 'Teal',
      SearchCategoryPalette.emerald => 'Emerald',
      SearchCategoryPalette.pink => 'Pink',
      null => null,
    };
    return gamesComponentIdentity(
      context,
      elementId: elementId,
      componentId: 'games.search-category-tile',
      sourceNode: '19228:25263',
      sourceName: 'Search category tile',
      locator: runtimeLocator,
      variants: {if (palette != null) 'palette': palette!.name},

      child: GamesItemAction(
        onPressed: onPressed,
        child: GameSurface(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(
              GamesComponentMetrics.categoryPadding,
            ),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: SizedBox.square(
                    dimension: GamesComponentMetrics.categoryIcon,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: switch (palette) {
                          null => null,
                          SearchCategoryPalette.cyan =>
                            GamesComponentPaints.searchCategoryCyan.resolve(
                              context,
                            ),
                          _ => ThemedRole(
                            dark: 'Countainer/$tintName',
                            light: 'Countainer/$tintName',
                          ).resolve(context),
                        },
                        borderRadius: const BorderRadiusDirectional.all(
                          Radius.circular(
                            GamesComponentMetrics.categoryIconRadius,
                          ),
                        ),
                      ),
                      child: Center(
                        child: tintName == null
                            ? icon
                            : IconTheme.merge(
                                data: IconThemeData(
                                  size: GamesComponentMetrics.searchIcon,
                                  color: ThemedRole(
                                    dark: 'Primary/$tintName',
                                    light: 'Primary/$tintName',
                                  ).resolve(context),
                                ),
                                child: icon.forControl(AppIconStyle.fill),
                              ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: GameDetailsTokens.cardGap),
                Expanded(
                  child: GamesItemText(title: title, detail: countLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
