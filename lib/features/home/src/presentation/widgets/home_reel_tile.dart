import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/cover_image.dart';

import 'home_story_tile.dart';

class HomeReelTile extends StatelessWidget {
  const HomeReelTile({
    super.key,
    required this.caption,
    required this.viewLabel,
    required this.gameName,
    required this.poster,
    required this.gameArtwork,
    required this.onPressed,
  });

  final String caption, viewLabel, gameName;
  final ImageProvider poster, gameArtwork;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final ink = roles.color('On Surface/Emphasis');
    final support = roles.color('On Surface/Base');
    final shade = roles.color('Alpha/Black');
    return PressAction(
      onPressed: onPressed,
      style: homeTightPress,
      child: SizedBox(
        width: HomeTokens.v2ReelWidth,
        height: HomeTokens.v2ReelHeight,
        child: ClipRRect(
          borderRadius: const BorderRadiusDirectional.all(
            Radius.circular(HomeTokens.expandRadius),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image(
                image: resizedCover(context, poster, HomeTokens.v2ReelWidth),
                fit: BoxFit.cover,
                semanticLabel: caption,
                errorBuilder: (_, _, _) => const SizedBox.expand(),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [HomeTokens.v2ReelShadeStart, 1],
                    colors: [
                      shade.withValues(alpha: 0),
                      shade.withValues(alpha: HomeTokens.v2ReelShadeOpacity),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.topStart,
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(
                    HomeTokens.v2ReelInset,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: HomePaints.overlayScrim.resolve(context),
                      borderRadius: const BorderRadiusDirectional.all(
                        Radius.circular(HomeTokens.v2ReelViewsRadius),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        HomeTokens.v2ReelViewsPadStart,
                        HomeTokens.v2ReelViewsPadV,
                        HomeTokens.v2ReelViewsPadEnd,
                        HomeTokens.v2ReelViewsPadV,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AssetAppIcon(
                            AppIconId.visibility,
                            style: AppIconStyle.fill,
                            size: HomeTokens.v2ReelIcon,
                            color: ink,
                          ),
                          const SizedBox(width: HomeTokens.v2ReelViewsGap),
                          Text(
                            viewLabel,
                            style: HomeText.countdownLabel.copyWith(color: ink),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: 0,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    HomeTokens.v2ReelCaptionPadH,
                    0,
                    HomeTokens.v2ReelCaptionPadH,
                    HomeTokens.v2ReelCaptionPadBottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        caption,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: HomeText.rewardAmount.copyWith(color: ink),
                      ),
                      const SizedBox(height: HomeTokens.v2ReelCaptionGap),
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadiusDirectional.all(
                              Radius.circular(HomeTokens.v2ReelGameRadius),
                            ),
                            child: Image(
                              image: resizedCover(
                                context,
                                gameArtwork,
                                HomeTokens.v2ReelGameIcon,
                              ),
                              width: HomeTokens.v2ReelGameIcon,
                              height: HomeTokens.v2ReelGameIcon,
                              fit: BoxFit.cover,
                              excludeFromSemantics: true,
                              errorBuilder: (_, _, _) => SizedBox.square(
                                dimension: HomeTokens.v2ReelGameIcon,
                              ),
                            ),
                          ),
                          const SizedBox(width: HomeTokens.v2ReelCaptionGap),
                          Flexible(
                            child: Text(
                              gameName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: HomeText.countdownLabel.copyWith(
                                color: support,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
