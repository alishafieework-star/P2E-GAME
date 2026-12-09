import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// The compact Plus plan. Same Figma name as the hero, different layout.
class ShopPlusPlan extends StatelessWidget {
  const ShopPlusPlan({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.title,
    required this.price,
    required this.selected,
    this.onSelected,
  });

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final String title;
  final String price;
  final bool selected;
  final VoidCallback? onSelected;

  @override
  Widget build(BuildContext context) {
    final card = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: ShopMetrics.plusPlanWidth,
        maxWidth: ShopMetrics.plusPlanWidth,
        minHeight: ShopMetrics.plusPlanMinHeight,
      ),
      child: DecoratedBox(
        decoration: shopSurface(
          context,
          radius: ShopMetrics.radiusMd,
          border: true,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.all(ShopMetrics.padSheet),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: shopText(context, ShopText.body)),
              Text(price, style: shopText(context, ShopText.caption)),
            ],
          ),
        ),
      ),
    );
    return ShopFrame(
      elementId: elementId,
      runtimeLocator: runtimeLocator,
      componentId: 'shop.plus-plan',
      rawSetName: 'Subscription Card',
      rawVariantName: 'plan',
      variantId: '106:30685',
      variants: {'selected': selected.toString()},
      declared: {'title': title, 'price': price},
      child: onSelected == null
          ? card
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onSelected,
              child: card,
            ),
    );
  }
}
