import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Icon plus the two lines under a coin-pack grid (D-163).
class ShopPaymentNote extends StatelessWidget {
  const ShopPaymentNote({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.title,
    required this.body,
    this.icon,
  });

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final AppIcon? icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return ShopFrame(
      elementId: elementId,
      runtimeLocator: runtimeLocator,
      componentId: 'shop.payment-note',
      rawSetName: 'Payment Methods Note',
      rawVariantName: 'note',
      variantId: '106:27629',
      variants: const {},
      declared: {'title': title},
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: ShopMetrics.blockWidth,
          minHeight: ShopMetrics.noteMinHeight,
        ),
        child: DecoratedBox(
          decoration: shopSurface(context, radius: ShopMetrics.radiusMd),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: ShopMetrics.iconSlot,
                height: ShopMetrics.noteIconFrameHeight,
                child: Center(
                  child: SizedBox.square(
                    dimension: ShopMetrics.noteIconSize,
                    child: icon,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    vertical: ShopMetrics.padLg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: ShopText.body.copyWith(
                          color: ShopRoles.variant.resolve(context),
                        ),
                      ),
                      Text(
                        body,
                        style: ShopText.body.copyWith(
                          color: ShopRoles.variant.resolve(context),
                        ),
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
