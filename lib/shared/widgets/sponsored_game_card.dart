import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/sponsored_game_card_tokens.dart';
import 'package:mygame_p2e/shared/widgets/cover_image.dart';
import 'package:p2e_design_system/design_system.dart';

/// Master Sponsored Game Card (`21033:135766`): a sponsored game ad tile with
/// an 80px image, a Small Badge, the title, and a meta line made of the
/// publisher, a dot and a rating pill.
///
/// Presentational (L2, ADR-DS-02): games and home both use it (D-402). Text
/// arrives display-ready (D-049) and images come from the caller (D-184). The
/// badge icon is optional, as Master's Small Badge `Icon` toggle is.
class SponsoredGameCard extends StatelessWidget {
  const SponsoredGameCard({
    super.key,
    required this.elementId,
    required this.image,
    required this.title,
    required this.publisher,
    required this.adLabel,
    this.rating,
    this.adIcon,
    this.onPressed,
    this.runtimeLocator,
  }) : assert(title != '' && adLabel != '');

  final String elementId, title, publisher, adLabel;
  final String? rating;
  final ImageProvider image;
  final AppIcon? adIcon;
  final VoidCallback? onPressed;
  final UiRuntimeLocator? runtimeLocator;

  @override
  Widget build(BuildContext context) {
    final persian = Directionality.of(context) == TextDirection.rtl;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final family = BundledTypography.family(persian: persian);
    TextStyle text(
      double size,
      FontWeight weight,
      double line,
      Color color, {
      bool tracked = true,
    }) => BundledTypography.resolve(
      TextStyle(
        fontFamily: family,
        fontFamilyFallback: BundledTypography.fallbackFor(persian: persian),
        fontSize: size,
        fontWeight: weight,
        height: line / size,
        letterSpacing: tracked
            ? SponsoredGameCardTokens.tracking(size, persian: persian)
            : 0,
        color: color,
        decoration: TextDecoration.none,
      ),
    );
    final emphasis = roles.color('On Surface/Emphasis');
    final base = roles.color('On Surface/Base');
    final meta = text(
      SponsoredGameCardTokens.metaSize,
      FontWeight.w400,
      SponsoredGameCardTokens.metaLine(persian: persian),
      base,
    );
    final card = SizedBox(
      width: SponsoredGameCardTokens.width,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: roles.color('Surface Container/Base'),
          borderRadius: const BorderRadiusDirectional.all(
            Radius.circular(SponsoredGameCardTokens.radius),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(
            SponsoredGameCardTokens.padding,
          ),
          child: Row(
            spacing: SponsoredGameCardTokens.gap,
            children: [
              ClipRRect(
                borderRadius: const BorderRadiusDirectional.all(
                  Radius.circular(SponsoredGameCardTokens.imageRadius),
                ),
                child: Image(
                  key: const ValueKey('sponsored-card-image'),
                  image: resizedCover(
                    context,
                    image,
                    SponsoredGameCardTokens.image,
                  ),
                  width: SponsoredGameCardTokens.image,
                  height: SponsoredGameCardTokens.image,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const SizedBox.square(
                    dimension: SponsoredGameCardTokens.image,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: SponsoredGameCardTokens.infoGap,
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
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text(
                        SponsoredGameCardTokens.titleSize,
                        FontWeight.w600,
                        SponsoredGameCardTokens.titleLine,
                        emphasis,
                      ),
                    ),
                    Row(
                      spacing: SponsoredGameCardTokens.infoGap,
                      children: [
                        Flexible(
                          child: Text(
                            publisher,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: meta,
                          ),
                        ),
                        if (rating case final String value) ...[
                          Text('·', style: meta),
                          DecoratedBox(
                            key: const ValueKey('sponsored-card-rate'),
                            decoration: BoxDecoration(
                              color: roles.color('Surface Container/Low'),
                              borderRadius: const BorderRadiusDirectional.all(
                                Radius.circular(
                                  SponsoredGameCardTokens.rateRadius,
                                ),
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsetsDirectional.symmetric(
                                horizontal:
                                    SponsoredGameCardTokens.ratePadHorizontal,
                                vertical:
                                    SponsoredGameCardTokens.ratePadVertical(
                                      persian: persian,
                                    ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    value,
                                    style: text(
                                      SponsoredGameCardTokens.ratingSize(
                                        persian: persian,
                                      ),
                                      FontWeight.w400,
                                      SponsoredGameCardTokens.ratingLine,
                                      emphasis,
                                      tracked: false,
                                    ),
                                  ),
                                  AssetAppIcon(
                                    AppIconId.star,
                                    style: AppIconStyle.fill,
                                    size: SponsoredGameCardTokens.star,
                                    color: HomePaints.ratingStarSimple.resolve(
                                      context,
                                    ),
                                    decorative: true,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'game.sponsored-card',
      structureRef: 'game.sponsored-card',
      fileKey: DesignSource.masterFileKey,
      variantId: persian ? '21033:135737' : '20229:129995',
      componentSetId: '21033:135766',
      rawSetName: 'Sponsored Game Card',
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
