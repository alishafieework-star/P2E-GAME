import 'package:flutter/widgets.dart';

import 'shop_identity.dart';
import 'shop_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Section title from the Internet page, source node 106:29929.
class ShopInternetHeader extends StatelessWidget {
  const ShopInternetHeader({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.fromSTEB(
      ShopMetrics.padSheet + ShopMetrics.padMd,
      ShopMetrics.padSheet,
      ShopMetrics.padSheet + ShopMetrics.padMd,
      ShopMetrics.gapXl,
    ),
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: ShopMetrics.internetHeaderHeight),
      child: Row(
        children: [
          SizedBox.square(
            dimension: ShopMetrics.categoryIconSize,
            child: const SourceShopIcon(ShopSourceArtwork.internetHeading),
          ),
          SizedBox(width: ShopMetrics.gapSm),
          Expanded(
            child: Text(
              title,
              style: shopText(context, ShopText.internetHeading),
            ),
          ),
        ],
      ),
    ),
  );
}
