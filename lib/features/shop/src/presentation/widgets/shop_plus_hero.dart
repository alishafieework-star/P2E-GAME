import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// The tall Plus banner. The compact plan card is a separate widget (D-163).
class ShopPlusHero extends StatelessWidget {
  const ShopPlusHero({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.kicker,
    required this.title,
    required this.body,
  });

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final String kicker;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return ShopFrame(
      elementId: elementId,
      runtimeLocator: runtimeLocator,
      componentId: 'shop.plus-hero',
      rawSetName: 'Subscription Card',
      rawVariantName: 'hero',
      variantId: '106:30629',
      variants: const {'layout': 'hero'},
      declared: {'title': title},
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: ShopMetrics.blockWidth,
          minHeight: ShopMetrics.plusHeroMinHeight,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                ShopPaints.plusHeroStart.resolve(context),
                ShopPaints.plusHeroMiddle.resolve(context),
                ShopPaints.plusHeroEnd.resolve(context),
              ],
            ),
            borderRadius: BorderRadiusDirectional.all(
              Radius.circular(ShopMetrics.radiusLg),
            ),
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.all(ShopMetrics.padSheet),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(kicker, style: shopText(context, ShopText.caption)),
                SizedBox(height: ShopMetrics.gapSm),
                Text(title, style: shopText(context, ShopText.title)),
                SizedBox(height: ShopMetrics.gapSm),
                Text(body, style: shopText(context, ShopText.body)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
