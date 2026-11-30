import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/cover_image.dart';

import 'games_component_identity.dart';
import 'games_item_parts.dart';

class ReelTile extends StatelessWidget {
  const ReelTile({
    super.key,
    required this.elementId,
    required this.poster,
    required this.gameIcon,
    required this.gameName,
    required this.caption,
    required this.viewCount,
    this.title = '',
    this.onPressed,
    this.runtimeLocator,
  });

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final ImageProvider poster, gameIcon;
  final String gameName, caption, viewCount, title;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final black = const ThemedRole(
      dark: 'Alpha/Black',
      light: 'Alpha/Black',
    ).resolve(context);
    final ink = const ThemedRole(
      dark: 'Alpha/White',
      light: 'Alpha/White',
    ).resolve(context);
    final viewBadge = DecoratedBox(
      decoration: BoxDecoration(
        color: black.withValues(alpha: GamesComponentMetrics.reelViewOpacity),
        borderRadius: const BorderRadiusDirectional.all(
          Radius.circular(GamesComponentMetrics.reelViewRadius),
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          GamesComponentMetrics.reelViewStartPadding,
          GamesComponentMetrics.reelViewVertical,
          GamesComponentMetrics.reelViewInset,
          GamesComponentMetrics.reelViewVertical,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AssetAppIcon(
              AppIconId.playArrow,
              size: GamesComponentMetrics.reelViewIcon,
              color: ink,
            ),
            const SizedBox(width: GamesComponentMetrics.reelViewGap),
            Flexible(
              child: Text(
                viewCount,
                style: GamesComponentText.reelView.copyWith(color: ink),
              ),
            ),
          ],
        ),
      ),
    );
    return gamesComponentIdentity(
      context,
      elementId: elementId,
      componentId: 'games.reel-tile',
      sourceNode: '19346:23884',
      sourceName: 'Reel tile',
      locator: runtimeLocator,
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: SizedBox(
          width: GamesComponentMetrics.reelTileWidth,
          // The source height is the minimum below. Let scaled/localized
          // content grow the non-positioned column instead of clipping it.
          child: ClipRRect(
            borderRadius: const BorderRadiusDirectional.all(
              Radius.circular(GameDetailsTokens.cardRadius),
            ),
            child: GamesItemAction(
              onPressed: onPressed,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image(
                      image: resizedCover(
                        context,
                        poster,
                        GamesComponentMetrics.reelTileWidth,
                      ),
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                      errorBuilder: (context, _, _) => ColoredBox(
                        color: GameDetailsRoles.card.resolve(context),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [
                            GamesComponentMetrics.reelShadeStart,
                            1,
                          ],
                          colors: [
                            black.withValues(alpha: 0),
                            black.withValues(
                              alpha: GamesComponentMetrics.reelShadeDepth,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: GamesComponentMetrics.reelTileHeight,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.all(
                            GamesComponentMetrics.reelViewInset,
                          ),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: viewBadge,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            GamesComponentMetrics.reelCaptionInset,
                            0,
                            GamesComponentMetrics.reelCaptionInset,
                            GamesComponentMetrics.reelCaptionInset,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (title.isNotEmpty)
                                Text(
                                  title,
                                  style: GameDetailsText.titleLarge.copyWith(
                                    color: ink,
                                  ),
                                ),
                              Text(
                                caption,
                                style: GamesComponentText.reelCaption.copyWith(
                                  color: ink,
                                ),
                              ),
                              const SizedBox(
                                height: GamesComponentMetrics.reelCaptionGap,
                              ),
                              Row(
                                children: [
                                  GamesItemImage(
                                    image: gameIcon,
                                    extent: GamesComponentMetrics.reelGameIcon,
                                    radius:
                                        GamesComponentMetrics.reelGameRadius,
                                  ),
                                  const SizedBox(
                                    width: GamesComponentMetrics.reelCaptionGap,
                                  ),
                                  Expanded(
                                    child: Text(
                                      gameName,
                                      style: GamesComponentText.reelGame
                                          .copyWith(color: ink),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
