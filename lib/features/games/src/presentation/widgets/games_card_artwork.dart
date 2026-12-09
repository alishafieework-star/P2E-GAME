import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

class GamesCardArtwork extends StatelessWidget {
  const GamesCardArtwork({
    super.key,
    required this.image,
    required this.height,
    this.tagLabel,
    this.live = false,
    this.shade = false,
  });

  final ImageProvider image;
  final double height;
  final String? tagLabel;
  final bool live, shade;

  @override
  Widget build(BuildContext context) {
    final ink = const ThemedRole(
      dark: 'Alpha/White',
      light: 'Alpha/White',
    ).resolve(context);
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image(
            image: image,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.expand(),
          ),
          if (shade)
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const ThemedRole(
                      dark: 'Surface/Base',
                      light: 'Surface/Base',
                    ).resolve(context).withValues(alpha: 0),
                    const ThemedRole(
                          dark: 'Surface/Base',
                          light: 'Surface/Base',
                        )
                        .resolve(context)
                        .withValues(
                          alpha: GamesComponentMetrics.studioEventShade,
                        ),
                  ],
                ),
              ),
            ),
          if (tagLabel case final String label)
            PositionedDirectional(
              start: GamesComponentMetrics.eventTagInset,
              top: GamesComponentMetrics.eventTagInset,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: live
                      ? GamesComponentPaints.eventTag.resolve(context)
                      : GameDetailsRoles.page.resolve(context),
                  borderRadius: const BorderRadiusDirectional.all(
                    Radius.circular(GamesComponentMetrics.eventTagRadius),
                  ),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: GamesComponentMetrics.eventTagHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: GamesComponentMetrics.searchGap,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.center,
                      widthFactor: 1,
                      heightFactor: 1,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (live) ...[
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: ink,
                                shape: BoxShape.circle,
                              ),
                              child: const SizedBox.square(
                                dimension: GamesComponentMetrics.reelViewRadius,
                              ),
                            ),
                            const SizedBox(
                              width: GamesComponentMetrics.reelViewGap,
                            ),
                          ],
                          Text(
                            label,
                            style: GamesComponentText.reelView.copyWith(
                              color: ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
