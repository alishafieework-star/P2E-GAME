import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'games_component_identity.dart';

enum GamesPageIntroPresentation { bookmarks, topCharts, downloads }

class GamesPageIntro extends StatelessWidget {
  const GamesPageIntro({
    super.key,
    required this.elementId,
    required this.presentation,
    required this.title,
    required this.description,
    this.runtimeLocator,
  });

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final GamesPageIntroPresentation presentation;
  final String title;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final sourceNode = switch (presentation) {
      GamesPageIntroPresentation.bookmarks => '19391:24241',
      GamesPageIntroPresentation.topCharts => '19347:23617',
      GamesPageIntroPresentation.downloads => '23115:71518',
    };
    final compactInset = presentation == GamesPageIntroPresentation.bookmarks;
    return gamesComponentIdentity(
      context,
      elementId: elementId,
      componentId: 'games.page-intro',
      sourceNode: sourceNode,
      sourceName: 'Page intro',
      locator: runtimeLocator,
      variants: {'presentation': presentation.name},
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: compactInset
              ? GamesComponentMetrics.introInset
              : GameDetailsTokens.cardPadding +
                    GamesComponentMetrics.introInset,
          vertical: presentation == GamesPageIntroPresentation.bookmarks
              ? 0
              : GamesComponentMetrics.introInset,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(
                title,
                style: GamesComponentText.introTitle.copyWith(
                  color: GameDetailsRoles.emphasis.resolve(context),
                ),
              ),
            ),
            if (description case final description?) ...[
              const SizedBox(height: GamesComponentMetrics.introGap),
              Text(
                description,
                style:
                    (presentation == GamesPageIntroPresentation.downloads
                            ? ShopText.titleMedium
                            : GamesComponentText.introBody)
                        .copyWith(
                          color: GameDetailsRoles.body.resolve(context),
                        ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
