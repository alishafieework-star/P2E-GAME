import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';
import 'shop_artwork_image.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

enum ShopPromoPresentation { discount, prizes }

/// Original background artwork plus live, accessible source text and action.
class ShopPromoBanner extends StatelessWidget {
  const ShopPromoBanner({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.kicker,
    required this.title,
    required this.body,
    required this.actionLabel,
    this.variantId = '106:25183',
    this.image,
    this.imageRetryLabel,
    this.onPressed,
    this.codeLabel,
    this.code,
    this.accessibilityLabel,
    this.presentation = ShopPromoPresentation.discount,
  });
  final String elementId, kicker, title, body, actionLabel;
  final UiRuntimeLocator? runtimeLocator;
  final String? variantId, imageRetryLabel, codeLabel, code, accessibilityLabel;
  final ImageProvider? image;
  final VoidCallback? onPressed;
  final ShopPromoPresentation presentation;

  @override
  Widget build(BuildContext context) {
    final prizes = presentation == ShopPromoPresentation.prizes;
    final ink = ShopPaints.promoInk.resolve(context);
    final radius = BorderRadiusDirectional.all(
      Radius.circular(ShopMetrics.radiusLg),
    );
    final content = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        ShopMetrics.padSheet,
        prizes
            ? ShopMetrics.promoPrizeTop - ShopMetrics.promoPrizeOverlap
            : ShopMetrics.padSheet,
        ShopMetrics.padSheet,
        prizes
            ? ShopMetrics.padSheet - ShopMetrics.promoPrizeOverlap
            : ShopMetrics.padSheet,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            label: accessibilityLabel?.isNotEmpty == true
                ? accessibilityLabel
                : null,
            excludeSemantics: accessibilityLabel?.isNotEmpty == true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(kicker, style: ShopText.promoKicker.copyWith(color: ink)),
                if (prizes) ...[
                  Stack(
                    children: [
                      Text(
                        title,
                        style: ShopText.promoPrizeTitle.copyWith(
                          color: ShopPaints.promoPink.resolve(context),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          top:
                              MediaQuery.textScalerOf(
                                    context,
                                  ).scale(ShopText.promoPrizeTitle.fontSize!) *
                                  ShopText.promoPrizeTitle.height! -
                              ShopMetrics.promoPrizeOverlap,
                        ),
                        child: Text(
                          body,
                          style: ShopText.promoPrizeBody.copyWith(color: ink),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  Text(title, style: ShopText.promoTitle.copyWith(color: ink)),
                  SizedBox(height: ShopMetrics.promoBodyGap),
                  Wrap(
                    spacing: ShopMetrics.gapXs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        codeLabel ?? body,
                        style: shopText(context, ShopText.body),
                      ),
                      if (code != null)
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: ShopPaints.promoCode.resolve(context),
                            borderRadius: BorderRadiusDirectional.all(
                              Radius.circular(ShopMetrics.promoCodeRadius),
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsetsDirectional.symmetric(
                              horizontal: ShopMetrics.gapXs,
                            ),
                            child: Text(
                              code!,
                              style: shopText(context, ShopText.promoCode),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: ShopMetrics.promoBodyGap),
          Padding(
            padding: EdgeInsetsDirectional.symmetric(
              vertical: ShopMetrics.padMd,
            ),
            child: PressAction(
              onPressed: onPressed,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadiusDirectional.all(
                    Radius.circular(ShopMetrics.promoActionRadius),
                  ),
                ),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: ink,
                  borderRadius: BorderRadiusDirectional.all(
                    Radius.circular(ShopMetrics.promoActionRadius),
                  ),
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: ShopMetrics.promoActionHeight,
                  ),
                  child: Padding(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: ShopMetrics.padXl,
                    ),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: Text(
                        actionLabel,
                        style: shopText(context, ShopText.bodyStrong),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return ShopFrame(
      elementId: elementId,
      runtimeLocator: runtimeLocator,
      componentId: 'shop.promo-banner',
      rawSetName: 'Game Compact Card',
      rawVariantName: presentation.name,
      variantId: variantId,
      variants: {
        'image': (image != null).toString(),
        'presentation': presentation.name,
      },
      declared: {'title': title},
      child: Semantics(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: ShopMetrics.bannerHeight),
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              children: [
                Positioned.fill(
                  child: image == null
                      ? ColoredBox(
                          color: ShopRoles.surfaceHigh.resolve(context),
                        )
                      : ShopArtworkImage(
                          image: image!,
                          retryLabel: imageRetryLabel,
                          fit: prizes ? BoxFit.cover : BoxFit.fill,
                          alignment: prizes
                              ? Alignment.center
                              : Alignment.bottomCenter,
                        ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: ShopMetrics.bannerHeight,
                  ),
                  child: content,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
