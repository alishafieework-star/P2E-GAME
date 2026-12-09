import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';

import 'package:mygame_p2e/shared/widgets/price_tag_icon.dart';

import 'shop_pack_divider.dart';

import 'shop_card_progress.dart';

import 'shop_artwork_image.dart';

import 'package:mygame_p2e/shared/tokens/shop_card_tokens.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

enum ShopPrizeImageFormat { square, portrait }

/// Physical prize card: Master Shop Card Type=Physical Prize `20122:87`
/// (D-420). The optional [kindLabel] is the Master "Prize" header label.
class ShopPhysicalPrizeCard extends StatelessWidget {
  const ShopPhysicalPrizeCard({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    this.image,
    this.imageRetryLabel,
    this.imageFormat = ShopPrizeImageFormat.square,
    this.balanceAmount,
    required this.title,
    required this.details,
    required this.pointsAmount,
    required this.pointsUnit,
    required this.cashAmount,
    required this.cashUnit,
    this.kindLabel,
    this.priceCaption,
    this.ctaLabel,
    this.onCta,
    this.onPressed,
    this.fileKey = shopFileKey,
    this.sourceVariantId,
    this.pointsOnly = false,
    this.imageIcon,
    this.showProgress = false,
    this.progress,
    this.progressLabel,
  }) : assert(!showProgress || progress != null),
       assert(ctaLabel == null || ctaLabel.length > 0);

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final ImageProvider? image;
  final ShopPrizeImageFormat imageFormat;
  final String? imageRetryLabel, balanceAmount;
  final String title;
  final String details;
  final String pointsAmount;
  final String pointsUnit;
  final String cashAmount;
  final String cashUnit;
  final String? kindLabel;
  final String? priceCaption;
  final String? ctaLabel;
  final VoidCallback? onCta, onPressed;
  final String fileKey;
  final String? sourceVariantId;
  final bool pointsOnly;
  final AppIcon? imageIcon;
  final bool showProgress;
  final double? progress;
  final String? progressLabel;

  @override
  Widget build(BuildContext context) {
    return ShopFrame(
      elementId: elementId,
      runtimeLocator: runtimeLocator,
      componentId: pointsOnly ? 'shop.voucher-card' : 'shop.physical-prize',
      rawSetName: 'Physical Prize',
      rawVariantName: 'card',
      fileKey: fileKey,
      variantId:
          sourceVariantId ??
          (imageFormat == ShopPrizeImageFormat.portrait
              ? '106:25290'
              : '106:25246'),
      variants: {
        'progress': showProgress.toString(),
        'pointsOnly': pointsOnly.toString(),
        'imageFormat': imageFormat.name,
      },
      declared: {'title': title},
      child: _PrizePress(
        onPressed: onPressed,
        child: SizedBox(
          width: ShopMetrics.physicalCardWidth,
          child: DecoratedBox(
            decoration: shopSurface(context, radius: ShopMetrics.radiusMd),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.all(
                    ShopMetrics.prizeImageInset,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadiusDirectional.all(
                      Radius.circular(ShopMetrics.prizeImageRadius),
                    ),
                    child: ColoredBox(
                      color: ShopRoles.surfaceHigh.resolve(context),
                      child: SizedBox(
                        height: ShopMetrics.prizeImageHeight,
                        child: Center(
                          child: SizedBox(
                            width: imageFormat == ShopPrizeImageFormat.portrait
                                ? ShopMetrics.prizePortraitImageWidth
                                : ShopMetrics.prizeImageHeight,
                            height: ShopMetrics.prizeImageHeight,
                            child: imageIcon != null
                                ? Center(
                                    child: SizedBox.square(
                                      dimension: ShopMetrics.dataIconSize,
                                      child: imageIcon,
                                    ),
                                  )
                                : image == null
                                ? null
                                : ShopArtworkImage(
                                    image: image!,
                                    retryLabel: imageRetryLabel,
                                    fit: BoxFit.fill,
                                    alignment: Alignment.bottomCenter,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: ShopMetrics.gapMd),
                Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: ShopMetrics.prizeInfoInset,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: ShopMetrics.prizeTextInset,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (kindLabel != null) ...[
                              Text(
                                kindLabel!,
                                style: ShopText.packCaption.copyWith(
                                  color: ShopRoles.onSurfaceMuted.resolve(
                                    context,
                                  ),
                                ),
                              ),
                              SizedBox(height: ShopCardTokens.headerGap),
                            ],
                            Text(
                              title,
                              style: shopText(context, ShopText.bodyStrong),
                            ),
                            SizedBox(height: ShopCardTokens.headerGap),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: ShopMetrics.prizeDetailHeight,
                              ),
                              child: Text(
                                details,
                                style: ShopText.packRewardNumber.copyWith(
                                  color: ShopRoles.onSurfaceMuted.resolve(
                                    context,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: ShopMetrics.gapXl),
                      const ShopPackDivider(),
                      SizedBox(height: ShopMetrics.gapXl),
                      Padding(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: ShopMetrics.prizeTextInset,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (priceCaption != null)
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: ShopMetrics.prizeCaptionRow,
                                ),
                                child: Text(
                                  priceCaption!,
                                  style: ShopText.packCaption.copyWith(
                                    color: ShopRoles.onSurfaceMuted.resolve(
                                      context,
                                    ),
                                  ),
                                ),
                              ),
                            _price(
                              context,
                              PriceTagIconType.points,
                              pointsAmount,
                              pointsUnit,
                              balance: balanceAmount,
                            ),
                            if (!pointsOnly)
                              _price(context, null, cashAmount, cashUnit),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: ShopMetrics.gapMd),
                if (ctaLabel != null)
                  Padding(
                    padding: EdgeInsetsDirectional.all(
                      ShopMetrics.prizeImageInset,
                    ),
                    child: AppButton(
                      elementId: 'shop.prize.cta',
                      label: ctaLabel!,
                      family: AppButtonFamily.fill,
                      size: AppButtonSize.small,
                      tone: AppButtonTone.gradient,
                      onPressed: onCta,
                    ),
                  ),
                if (showProgress)
                  Padding(
                    padding: EdgeInsetsDirectional.all(
                      ShopMetrics.prizeImageInset,
                    ),
                    child: ShopCardProgress(
                      value: progress!,
                      label: progressLabel,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _price(
    BuildContext context,
    PriceTagIconType? currency,
    String amount,
    String unit, {
    String? balance,
  }) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: ShopMetrics.prizePriceRow),
    child: Row(
      children: [
        // Master: the cash row has no icon (D-420).
        if (currency != null) ...[
          SizedBox.square(
            dimension: ShopMetrics.prizePriceIcon,
            child: PriceTagIcon(currency),
          ),
          SizedBox(width: ShopMetrics.gapXs),
        ],
        Flexible(
          child: Text.rich(
            TextSpan(
              children: [
                if (balance != null) ...[
                  TextSpan(
                    text: balance,
                    style: shopText(context, ShopText.numberMedium),
                  ),
                  TextSpan(
                    text: ' / ',
                    style: ShopText.bodyRegular.copyWith(
                      color: ShopRoles.variant.resolve(context),
                    ),
                  ),
                ],
                TextSpan(
                  text: amount,
                  style: ShopText.numberMedium.copyWith(
                    color: balance == null
                        ? ShopRoles.emphasis.resolve(context)
                        : ShopRoles.onSurface.resolve(context),
                  ),
                ),
                TextSpan(
                  text: ' $unit',
                  style: ShopText.bodyRegular.copyWith(
                    color: ShopRoles.variant.resolve(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _PrizePress extends StatelessWidget {
  const _PrizePress({required this.child, this.onPressed});
  final Widget child;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => onPressed == null
      ? child
      : PressAction(
          onPressed: onPressed,
          pressedScale: ButtonMotion.rowPressedScale,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadiusDirectional.all(
                Radius.circular(ShopMetrics.radiusMd),
              ),
            ),
          ),
          child: child,
        );
}
