import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

enum ShopCategoryKind { calls, message, internet, combo }

/// Original two-line MCI category tile and its source count badge.
class ShopCategoryCard extends StatelessWidget {
  const ShopCategoryCard({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    this.kind = ShopCategoryKind.calls,
    this.icon,
    required this.title,
    this.subtitle,
    this.semanticLabel,
    this.badgeLabel,
    this.onPressed,
  });

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final ShopCategoryKind kind;
  final AppIcon? icon;
  final String title;
  final String? subtitle, semanticLabel;
  final String? badgeLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final card = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: ShopMetrics.categoryWidth,
        maxWidth: ShopMetrics.categoryWidth,
        minHeight: ShopMetrics.categoryHeight,
      ),
      child: DecoratedBox(
        decoration: shopSurface(context, radius: ShopMetrics.radiusMd),
        child: Padding(
          padding: EdgeInsetsDirectional.all(ShopMetrics.padMd),
          child: Row(
            children: [
              SizedBox(
                width: ShopMetrics.categoryIconSlot,
                height: ShopMetrics.categoryIconSlot,
                child: DecoratedBox(
                  decoration: shopSurface(
                    context,
                    radius: ShopMetrics.categoryIconRadius,
                    high: true,
                  ),
                  child: Center(
                    child: SizedBox.square(
                      dimension: ShopMetrics.categoryIconSize,
                      child: icon,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: ShopMetrics.padLg,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: ShopMetrics.gapSm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(title, style: shopText(context, ShopText.title)),
                          if (badgeLabel != null) _CategoryCount(badgeLabel!),
                        ],
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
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
    return ShopFrame(
      elementId: elementId,
      runtimeLocator: runtimeLocator,
      componentId: 'shop.category-card',
      rawSetName: 'Category Card',
      rawVariantName: kind.name,
      variantId: switch (kind) {
        ShopCategoryKind.calls => '106:29813',
        ShopCategoryKind.message => '106:29822',
        ShopCategoryKind.internet => '106:29835',
        ShopCategoryKind.combo => '106:29847',
      },
      variants: {'kind': kind.name, 'badge': (badgeLabel != null).toString()},
      declared: {'title': title},
      child: PressAction(
        onPressed: onPressed,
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
        child: semanticLabel == null
            ? card
            : Semantics(
                label: semanticLabel,
                child: ExcludeSemantics(child: card),
              ),
      ),
    );
  }
}

class _CategoryCount extends StatelessWidget {
  const _CategoryCount(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ShopPaints.categoryBadgeFill.resolve(context),
      borderRadius: BorderRadiusDirectional.all(
        Radius.circular(ShopMetrics.categoryBadgeRadius),
      ),
    ),
    child: ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: ShopMetrics.categoryBadgeWidth,
        minHeight: ShopMetrics.categoryBadgeHeight,
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: ShopMetrics.gapXs,
          end: ShopMetrics.gapXs,
          bottom: ShopMetrics.categoryBadgeLabelBottom,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            label,
            style: ShopText.categoryBadge.copyWith(
              color: ShopRoles.paper.resolve(context),
            ),
          ),
        ),
      ),
    ),
  );
}
