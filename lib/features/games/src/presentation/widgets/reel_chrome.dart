import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import 'games_component_identity.dart';

const _black = ThemedRole(dark: 'Alpha/Black', light: 'Alpha/Black');
const _white = ThemedRole(dark: 'Alpha/White', light: 'Alpha/White');

class ReelHeader extends StatelessWidget {
  const ReelHeader({
    super.key,
    required this.title,
    required this.backLabel,
    required this.onBack,
  });

  final String title;
  final String backLabel;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final ink = _white.resolve(context);
    const backOffset =
        GameDetailsTokens.cardPadding -
        (kMinInteractiveDimension - GamesComponentMetrics.reelBackSize) / 2;
    return gamesComponentIdentity(
      context,
      elementId: 'games.reel.header',
      componentId: 'games.reel-header',
      sourceNode: '19347:23854',
      sourceName: 'Reel Header',
      child: SizedBox(
        height: GamesComponentMetrics.reelHeaderHeight,
        child: Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: GameDetailsTokens.cardPadding,
              ),
              child: Row(
                spacing: GamesComponentMetrics.reelHeaderGap,
                children: [
                  const SizedBox(width: GamesComponentMetrics.reelBackSize),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textScaler: MediaQuery.textScalerOf(context)
                            .clamp(maxScaleFactor: chromeTextScaleCap),
                        style: GamesComponentText.reelHeaderTitle.copyWith(
                          color: ink,
                        ),
                      ),
                    ),
                  ),
                  AssetAppIcon(
                    AppIconId.moreVertical,
                    style: AppIconStyle.fill,
                    size: GamesComponentMetrics.reelRailIcon,
                    color: ink,
                    decorative: true,
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              start: backOffset,
              child: PressAction(
                key: const ValueKey('games.reel.back.hit'),
                style: TextButton.styleFrom(
                  minimumSize: const Size.square(kMinInteractiveDimension),
                  padding: EdgeInsetsDirectional.zero,
                ),
                onPressed: onBack,
                child: Semantics(
                  label: backLabel,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: _black
                          .resolve(context)
                          .withValues(
                            alpha: GamesComponentMetrics.reelBackOpacity,
                          ),
                      borderRadius: const BorderRadiusDirectional.all(
                        Radius.circular(GamesComponentMetrics.reelBackRadius),
                      ),
                    ),
                    child: SizedBox.square(
                      dimension: GamesComponentMetrics.reelBackSize,
                      child: Center(
                        child: AssetAppIcon(
                          AppIconId.arrowLeft,
                          style: AppIconStyle.fill,
                          size: GamesComponentMetrics.reelBackIcon,
                          color: ink,
                          decorative: true,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReelShades extends StatelessWidget {
  const ReelShades({super.key});

  @override
  Widget build(BuildContext context) {
    final black = _black.resolve(context);
    final clear = black.withValues(alpha: 0);
    return IgnorePointer(
      child: Stack(
        children: [
          Align(
            alignment: AlignmentDirectional.topCenter,
            child: _shade(
              GamesComponentMetrics.reelTopShadeHeight,
              black.withValues(
                alpha: GamesComponentMetrics.reelTopShadeOpacity,
              ),
              clear,
            ),
          ),
          Align(
            alignment: AlignmentDirectional.bottomCenter,
            child: _shade(
              GamesComponentMetrics.reelBottomShadeHeight,
              clear,
              black.withValues(
                alpha: GamesComponentMetrics.reelBottomShadeOpacity,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shade(double height, Color start, Color end) => SizedBox(
    width: double.infinity,
    height: height,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [start, end],
        ),
      ),
    ),
  );
}
