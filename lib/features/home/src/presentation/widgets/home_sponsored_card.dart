import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/cover_image.dart';

class HomeSponsoredCard extends StatelessWidget {
  const HomeSponsoredCard({
    super.key,
    required this.elementId,
    required this.title,
    required this.publisher,
    required this.ratingLabel,
    required this.sponsoredLabel,
    required this.artwork,
  });

  final String elementId, title, publisher, ratingLabel, sponsoredLabel;
  final ImageProvider artwork;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final name = roles.color('On Surface/Emphasis');
    final support = roles.color('On Surface/Base');
    return DecoratedBox(
      decoration: BoxDecoration(
        color: roles.color('Surface Container/Base'),
        borderRadius: const BorderRadiusDirectional.all(
          Radius.circular(HomeTokens.expandRadius),
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: HomeTokens.v2SponsoredWidth,
          maxWidth: HomeTokens.v2SponsoredWidth,
          minHeight: HomeTokens.v2SponsoredHeight,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(HomeTokens.v2SponsoredPad),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: const BorderRadiusDirectional.all(
                  Radius.circular(HomeTokens.v2SponsoredImageRadius),
                ),
                child: SizedBox.square(
                  dimension: HomeTokens.v2SponsoredImage,
                  child: Image(
                    image: resizedCover(
                      context,
                      artwork,
                      HomeTokens.v2SponsoredImage,
                    ),
                    fit: BoxFit.cover,
                    semanticLabel: title,
                    errorBuilder: (_, _, _) => const SizedBox.expand(),
                  ),
                ),
              ),
              const SizedBox(width: HomeTokens.v2SponsoredInnerGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppBadge(
                      elementId: '$elementId.badge',
                      label: sponsoredLabel,
                      size: BadgeSize.small,
                      iconMode: BadgeIconMode.fill,
                      icon: const AssetAppIcon(AppIconId.verified),
                    ),
                    const SizedBox(height: HomeTokens.v2SponsoredInfoGap),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HomeText.countdownDigit.copyWith(color: name),
                    ),
                    const SizedBox(height: HomeTokens.v2SponsoredInfoGap),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            publisher,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: HomeText.rewardUnit.copyWith(color: support),
                          ),
                        ),
                        const SizedBox(width: HomeTokens.v2SponsoredInfoGap),
                        Text(
                          '·',
                          style: HomeText.rewardUnit.copyWith(color: support),
                        ),
                        const SizedBox(width: HomeTokens.v2SponsoredInfoGap),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: roles.color('Surface Container/Low'),
                            borderRadius: const BorderRadiusDirectional.all(
                              Radius.circular(HomeTokens.ratingRadius),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: HomeTokens.ratingPadHorizontal,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  ratingLabel,
                                  style: HomeText.questStatusNumber.copyWith(
                                    color: name,
                                  ),
                                ),
                                AssetAppIcon(
                                  AppIconId.star,
                                  style: AppIconStyle.fill,
                                  size: HomeTokens.v2SponsoredStar,
                                  color: HomePaints.ratingStarSimple.resolve(
                                    context,
                                  ),
                                ),
                              ],
                            ),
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
      ),
    );
  }
}
