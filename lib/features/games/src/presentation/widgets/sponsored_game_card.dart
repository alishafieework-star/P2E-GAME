import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'games_component_identity.dart';
import '../details/widgets/game_surface.dart';
import 'games_item_parts.dart';

class SponsoredGameCard extends StatelessWidget {
  const SponsoredGameCard({
    super.key,
    required this.elementId,
    required this.image,
    required this.title,
    required this.detail,
    required this.adLabel,
    this.onPressed,
    this.adIcon,
    this.detailContent,
    this.runtimeLocator,
  });

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final ImageProvider image;
  final String title, detail, adLabel;
  final VoidCallback? onPressed;
  final AppIcon? adIcon;
  final Widget? detailContent;

  @override
  Widget build(BuildContext context) {
    return gamesComponentIdentity(
      context,
      elementId: elementId,
      componentId: 'games.sponsored-game-card',
      sourceNode: '19288:24260',
      sourceName: 'Sponsored game card',
      locator: runtimeLocator,

      child: GamesItemAction(
        onPressed: onPressed,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(
            width: GamesComponentMetrics.sponsoredWidth,
            child: GameSurface(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(
                  GamesComponentMetrics.sponsoredPadding,
                ),
                child: Row(
                  children: [
                    GamesItemImage(
                      image: image,
                      extent: GamesComponentMetrics.sponsoredIcon,
                      radius: GamesComponentMetrics.newsImageRadius,
                    ),
                    const SizedBox(width: GameDetailsTokens.cardGap),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppBadge(
                            elementId: '$elementId.ad',
                            runtimeLocator: runtimeLocator?.slot('ad'),
                            label: adLabel,
                            size: BadgeSize.small,
                            iconMode: adIcon == null
                                ? BadgeIconMode.none
                                : BadgeIconMode.fill,
                            icon: adIcon,
                          ),
                          const SizedBox(
                            height: GamesComponentMetrics.sponsoredGroupGap,
                          ),
                          GamesItemText(
                            title: title,
                            detail: detail,
                            detailContent: detailContent,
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
      ),
    );
  }
}
