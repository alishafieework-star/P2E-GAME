import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Exact Figma image-fill transform; the original sprite PNG stays untouched.
class ShopInventoryCoinArtwork extends AppIcon {
  const ShopInventoryCoinArtwork({super.key});
  @override
  String get iconId => 'shop.source.inventory-coin';
  @override
  AppIcon withStyle(AppIconStyle style) => this;
  @override
  Widget build(BuildContext context) => ClipRect(
    child: LayoutBuilder(
      builder: (context, bounds) {
        final size = bounds.maxWidth;
        final width = size * ShopMetrics.inventoryCoinWidthFactor;
        final height = size * ShopMetrics.inventoryCoinHeightFactor;
        final dpr = MediaQuery.devicePixelRatioOf(context);
        return Stack(
          children: [
            Positioned(
              // PHYSICAL: fixed image-fill crop coordinates never mirror with text.
              left: size * ShopMetrics.inventoryCoinStartFactor,
              top: size * ShopMetrics.inventoryCoinTopFactor,
              width: width,
              height: height,
              child: Image.asset(
                'assets/images/shop/figma/inventory_coin_sheet.png',
                fit: BoxFit.fill,
                cacheWidth: (width * dpr).ceil(),
                cacheHeight: (height * dpr).ceil(),
                excludeFromSemantics: true,
              ),
            ),
          ],
        );
      },
    ),
  );
}
