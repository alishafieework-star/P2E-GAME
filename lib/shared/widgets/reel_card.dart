import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/reel_card_tokens.dart';
import 'package:mygame_p2e/shared/widgets/cover_image.dart';
import 'package:p2e_design_system/design_system.dart';

/// Master Reel Card (`21032:122459`): a vertical clip card for event and game
/// reels. It has a poster, a bottom shade, a views pill, a two-line caption,
/// and the game icon with its name.
///
/// Presentational (L2, ADR-DS-02): games and home both use it. Text arrives
/// display-ready (D-049) and images come from the caller (D-184). The frame is
/// the fixed Master 140x248. At larger text scales the caption wraps to two
/// lines and then ellipsizes instead of growing the card.
class ReelCard extends StatelessWidget {
  const ReelCard({
    super.key,
    required this.elementId,
    required this.poster,
    this.gameIcon,
    required this.caption,
    required this.gameName,
    this.viewCount,
    this.onPressed,
    this.runtimeLocator,
  });

  final String elementId, caption, gameName;

  /// Null hides the view badge (a game card drawn as a reel).
  final String? viewCount;
  final ImageProvider poster;

  /// Null hides the icon (the server sends none for reels).
  final ImageProvider? gameIcon;
  final VoidCallback? onPressed;
  final UiRuntimeLocator? runtimeLocator;

  @override
  Widget build(BuildContext context) {
    final persian = Directionality.of(context) == TextDirection.rtl;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final ink = roles.color('On Surface/Emphasis');
    final support = roles.color('On Surface/Base');
    final black = roles.color('Alpha/Black');
    final family = BundledTypography.family(persian: persian);
    TextStyle text(double size, FontWeight weight, double line, Color color) =>
        BundledTypography.resolve(
          TextStyle(
            fontFamily: family,
            fontFamilyFallback: BundledTypography.fallbackFor(persian: persian),
            fontSize: size,
            fontWeight: weight,
            height: line / size,
            letterSpacing: ReelCardTokens.tracking(size, persian: persian),
            color: color,
            decoration: TextDecoration.none,
          ),
        );
    final card = SizedBox(
      width: ReelCardTokens.width,
      height: ReelCardTokens.height,
      child: ClipRRect(
        borderRadius: const BorderRadiusDirectional.all(
          Radius.circular(ReelCardTokens.radius),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image(
              image: resizedCover(context, poster, ReelCardTokens.width),
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) =>
                  ColoredBox(color: roles.color('Surface Container/Base')),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [ReelCardTokens.shadeStart, 1],
                  colors: [
                    black.withValues(alpha: 0),
                    black.withValues(alpha: ReelCardTokens.shadeOpacity),
                  ],
                ),
              ),
            ),
            if (viewCount case final views?)
              Align(
                alignment: AlignmentDirectional.topStart,
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(
                    ReelCardTokens.viewsInset,
                  ),
                  child: DecoratedBox(
                    key: const ValueKey('reel-card-views'),
                    decoration: BoxDecoration(
                      color: black.withValues(
                        alpha: ReelCardTokens.viewsOpacity,
                      ),
                      borderRadius: const BorderRadiusDirectional.all(
                        Radius.circular(ReelCardTokens.viewsRadius),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        ReelCardTokens.viewsPadStart,
                        ReelCardTokens.viewsPadVertical,
                        ReelCardTokens.viewsPadEnd,
                        ReelCardTokens.viewsPadVertical,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: ReelCardTokens.viewsGap,
                        children: [
                          AssetAppIcon(
                            AppIconId.playArrow,
                            style: AppIconStyle.fill,
                            size: ReelCardTokens.viewsIcon,
                            color: ink,
                            decorative: true,
                          ),
                          Text(
                            views,
                            style: text(
                              ReelCardTokens.viewsSize,
                              FontWeight.w600,
                              ReelCardTokens.viewsLine(persian: persian),
                              ink,
                            ),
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
                  ReelCardTokens.captionPadHorizontal,
                  0,
                  ReelCardTokens.captionPadHorizontal,
                  ReelCardTokens.captionPadBottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: ReelCardTokens.captionGap,
                  children: [
                    Text(
                      caption,
                      key: const ValueKey('reel-card-caption'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text(
                        ReelCardTokens.captionSize,
                        FontWeight.w600,
                        ReelCardTokens.captionLine(persian: persian),
                        ink,
                      ),
                    ),
                    Row(
                      spacing: ReelCardTokens.captionGap,
                      children: [
                        if (gameIcon case final icon?)
                          ClipRRect(
                            borderRadius: const BorderRadiusDirectional.all(
                              Radius.circular(ReelCardTokens.gameRadius),
                            ),
                            child: Image(
                              image: resizedCover(
                                context,
                                icon,
                                ReelCardTokens.gameIcon,
                              ),
                              width: ReelCardTokens.gameIcon,
                              height: ReelCardTokens.gameIcon,
                              fit: BoxFit.cover,
                              excludeFromSemantics: true,
                              errorBuilder: (_, _, _) => const SizedBox.square(
                                dimension: ReelCardTokens.gameIcon,
                              ),
                            ),
                          ),
                        Flexible(
                          child: Text(
                            gameName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text(
                              ReelCardTokens.gameSize,
                              FontWeight.w500,
                              ReelCardTokens.gameLine(persian: persian),
                              support,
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
    );
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'reel.card',
      structureRef: 'reel.card',
      fileKey: DesignSource.masterFileKey,
      variantId: persian ? '21032:122445' : '19864:45888',
      componentSetId: '21032:122459',
      rawSetName: 'Reel Card',
      rawVariantName: 'Language=${persian ? 'FA' : 'EN'}',
      variants: const {},
      resolved: const {},
      declared: const {},
      child: onPressed == null
          ? card
          : PressAction(
              onPressed: onPressed,
              style: const ButtonStyle(
                padding: WidgetStatePropertyAll(EdgeInsetsDirectional.zero),
                minimumSize: WidgetStatePropertyAll(Size.zero),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: card,
            ),
    );
  }
}
