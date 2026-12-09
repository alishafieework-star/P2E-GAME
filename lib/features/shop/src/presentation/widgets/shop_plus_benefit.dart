import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// One Plus benefit row. The glyph comes from the icon registry (D-163).
class ShopPlusBenefit extends StatelessWidget {
  const ShopPlusBenefit({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.icon,
    required this.title,
    required this.body,
  });

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final AppIcon icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return ShopFrame(
      elementId: elementId,
      runtimeLocator: runtimeLocator,
      componentId: 'shop.plus-benefit',
      rawSetName: 'Plus Benefit',
      rawVariantName: 'row',
      variantId: null,
      variants: const {},
      declared: {'title': title},
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: ShopMetrics.blockWidth),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: ShopMetrics.benefitIconSlot,
              height: ShopMetrics.benefitIconSlot,
              child: icon,
            ),
            SizedBox(width: ShopMetrics.gapMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: shopText(context, ShopText.body)),
                  Text(
                    body,
                    style: shopText(context, ShopText.caption, muted: true),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
