import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// The points balance strip on the MCI packages page (D-163).
class ShopPointsInventory extends StatelessWidget {
  const ShopPointsInventory({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.icon,
    required this.label,
    required this.amount,
    this.amountText,
    this.unitText,
    required this.actionLabel,
    this.onAction,
  }) : assert((amountText == null) == (unitText == null));

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final AppIcon icon;
  final String label;
  final String amount;
  final String? amountText, unitText;
  final String actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return ShopFrame(
      elementId: elementId,
      runtimeLocator: runtimeLocator,
      componentId: 'shop.points-inventory',
      rawSetName: 'Points Inventory',
      rawVariantName: 'strip',
      variantId: '106:29799',
      variants: const {},
      declared: {'amount': amount},
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: ShopMetrics.blockWidth,
          minHeight: ShopMetrics.inventoryMinHeight,
        ),
        child: DecoratedBox(
          decoration: shopSurface(context, radius: ShopMetrics.radiusXl),
          child: Padding(
            padding: EdgeInsetsDirectional.all(ShopMetrics.padLg),
            child: Row(
              children: [
                SizedBox(
                  width: ShopMetrics.iconSlot,
                  height: ShopMetrics.iconSlot,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: ShopRoles.purplePlate.resolve(context),
                      borderRadius: BorderRadiusDirectional.all(
                        Radius.circular(ShopMetrics.radiusSm),
                      ),
                    ),
                    child: Center(
                      child: SizedBox.square(
                        dimension: ShopMetrics.inventoryCoinSize,
                        child: icon,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: ShopMetrics.gapXl),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: ShopText.inventoryCaption.copyWith(
                          color: ShopRoles.onSurfaceMuted.resolve(context),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: ShopMetrics.inventoryAmountHeight,
                        ),
                        child: Align(
                          heightFactor: 1,
                          alignment: AlignmentDirectional.centerStart,
                          child: Semantics(
                            label: amount,
                            child: ExcludeSemantics(
                              child: amountText == null
                                  ? Text(
                                      amount,
                                      style: shopText(
                                        context,
                                        ShopText.inventoryNumber,
                                      ),
                                    )
                                  : Wrap(
                                      spacing: ShopMetrics.gapXs,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          amountText!,
                                          style: shopText(
                                            context,
                                            ShopText.inventoryNumber,
                                          ),
                                        ),
                                        Text(
                                          unitText!,
                                          style: ShopText.inventoryUnit
                                              .copyWith(
                                                color: ShopRoles.variant
                                                    .resolve(context),
                                              ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                PressAction(
                  onPressed: onAction,
                  style: TextButton.styleFrom(
                    backgroundColor: ShopRoles.canvas.resolve(context),
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: ShopMetrics.padXl,
                    ),
                    minimumSize: Size(0, ShopMetrics.inventoryActionHeight),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusDirectional.all(
                        Radius.circular(ShopMetrics.inventoryActionRadius),
                      ),
                    ),
                  ),
                  child: Text(
                    actionLabel,
                    style: shopText(context, ShopText.bodyStrong),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
