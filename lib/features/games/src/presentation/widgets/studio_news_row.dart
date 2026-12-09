import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import 'games_component_identity.dart';
import 'games_item_parts.dart';

enum StudioNewsTagTone { update, event, patch }

class StudioNewsRow extends StatelessWidget {
  const StudioNewsRow({
    super.key,
    required this.elementId,
    required this.thumbnail,
    required this.title,
    required this.timeLabel,
    this.tag,
    this.tagTone = StudioNewsTagTone.update,
    this.onPressed,
    this.runtimeLocator,
  });

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final ImageProvider thumbnail;
  final String title, timeLabel;
  final String? tag;
  final StudioNewsTagTone tagTone;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tagTone) {
      StudioNewsTagTone.update => (
        GamesComponentPaints.newsTag,
        GamesComponentPaints.newsTagInk,
      ),
      StudioNewsTagTone.event => (
        GamesComponentPaints.newsTagEvent,
        GamesComponentPaints.newsTagEventInk,
      ),
      StudioNewsTagTone.patch => (
        GamesComponentPaints.newsTagPatch,
        GamesComponentPaints.newsTagPatchInk,
      ),
    };
    return gamesComponentIdentity(
      context,
      elementId: elementId,
      componentId: 'games.studio-news-row',
      sourceNode: '19397:24416',
      sourceName: 'Studio news row',
      locator: runtimeLocator,

      child: GamesItemAction(
        onPressed: onPressed,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: GamesComponentMetrics.newsCardInset,
          ),
          child: Row(
            children: [
              GamesItemImage(
                image: thumbnail,
                extent: GamesComponentMetrics.newsImage,
                radius: GamesComponentMetrics.newsImageRadius,
              ),
              const SizedBox(width: GameDetailsTokens.cardGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: GamesComponentMetrics.newsMetaGap,
                      children: [
                        if (tag case final String label)
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: background.resolve(context),
                              borderRadius: const BorderRadiusDirectional.all(
                                Radius.circular(
                                  GamesComponentMetrics.newsTagInset,
                                ),
                              ),
                            ),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: GamesComponentMetrics.newsTagHeight,
                              ),
                              child: Padding(
                                padding: const EdgeInsetsDirectional.symmetric(
                                  horizontal:
                                      GamesComponentMetrics.newsTagInset,
                                ),
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  widthFactor: 1,
                                  heightFactor: 1,
                                  child: Text(
                                    label,
                                    style: GamesComponentText.newsTag.copyWith(
                                      color: foreground.resolve(context),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Text(
                          timeLabel,
                          style: GamesComponentText.newsTime.copyWith(
                            color: GameDetailsRoles.variant.resolve(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: GamesComponentMetrics.newsGap),
                    GamesItemText(
                      title: title,
                      titleStyle: GamesComponentText.newsTitle,
                    ),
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
