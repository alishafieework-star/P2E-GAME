import 'package:flutter/widgets.dart';

import 'shop_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

class ShopMciCategories extends StatelessWidget {
  const ShopMciCategories({
    super.key,
    required this.inventory,
    required this.categories,
  });
  final Widget inventory;
  final List<Widget> categories;
  @override
  Widget build(BuildContext context) => ShopFrame(
    elementId: 'shop.packages.categories',
    componentId: 'shop.mci-categories',
    rawSetName: 'Packages Categories',
    rawVariantName: 'mci',
    variantId: '106:29798',
    variants: const {},
    declared: const {},
    child: Padding(
      padding: EdgeInsetsDirectional.all(ShopMetrics.padSheet),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          inventory,
          SizedBox(height: ShopMetrics.gapLg),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: ShopMetrics.gapLg,
            runSpacing: ShopMetrics.gapLg,
            children: categories,
          ),
        ],
      ),
    ),
  );
}
