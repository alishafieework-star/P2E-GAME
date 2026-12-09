import 'package:flutter/widgets.dart';

import 'shop_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// The measured Coin Packs header; subtitle grows beyond its source min height.
class ShopCoinPacksHeader extends StatelessWidget {
  const ShopCoinPacksHeader({
    super.key,
    required this.title,
    required this.body,
    this.kind = ShopCatalogHeaderKind.coins,
  });
  final String title, body;
  final ShopCatalogHeaderKind kind;
  @override
  Widget build(BuildContext context) => ShopCatalogHeaderFrame(
    kind: kind,
    title: title,
    subtitle: Text(
      body,
      style: shopText(context, ShopText.catalogSubtitle, muted: true),
    ),
  );
}

enum ShopCatalogHeaderKind { coins, mci, prizes }

/// Shared source header geometry; each page supplies its own subtitle anatomy.
class ShopCatalogHeaderFrame extends StatelessWidget {
  const ShopCatalogHeaderFrame({
    super.key,
    required this.kind,
    required this.title,
    required this.subtitle,
  });
  final ShopCatalogHeaderKind kind;
  final String title;
  final Widget subtitle;
  @override
  Widget build(BuildContext context) => ShopFrame(
    elementId: switch (kind) {
      ShopCatalogHeaderKind.coins => 'shop.coins.header',
      ShopCatalogHeaderKind.mci => 'shop.packages.header',
      ShopCatalogHeaderKind.prizes => 'shop.prizes.header',
    },
    componentId: 'shop.catalog-header',
    rawSetName: 'Header',
    rawVariantName: kind.name,
    fileKey: kind == ShopCatalogHeaderKind.prizes
        ? shopRevisionFileKey
        : shopFileKey,
    variantId: switch (kind) {
      ShopCatalogHeaderKind.coins => '106:27617',
      ShopCatalogHeaderKind.mci => '106:29793',
      ShopCatalogHeaderKind.prizes => '19177:19499',
    },
    variants: {'page': kind.name},
    declared: {'title': title},
    child: Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: ShopMetrics.catalogHeaderInset,
        vertical: ShopMetrics.padMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: shopText(context, ShopText.page)),
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: kind == ShopCatalogHeaderKind.coins
                  ? ShopMetrics.catalogSubtitleHeight
                  : ShopMetrics.mciSubtitleHeight,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: subtitle,
            ),
          ),
        ],
      ),
    ),
  );
}
