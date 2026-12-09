import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';

import 'shop_browse_page.dart';
import 'shop_catalog.dart';
import 'widgets/shop_catalog_content.dart';
import 'widgets/shop_pack_card.dart';

import 'package:mygame_p2e/shared/widgets/price_tag_icon.dart';

import 'widgets/shop_payment_note.dart';
import 'widgets/shop_coin_packs_header.dart';
import 'widgets/shop_source_artwork.dart';
import 'widgets/shop_identity.dart';
import 'widgets/shop_catalog_grid.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Coin Packs. `106:27580` is the phone viewport and `106:27611` is the
/// same page scrolled to the payment note.
class ShopCoinPacksScreen extends ConsumerWidget {
  const ShopCoinPacksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final catalog = ref.watch(shopCatalogProvider);
    String count(int value) => formatCount(value, languageCode: language);
    return ShopBrowsePage(
      elementId: 'shop.coins.page',
      rawSetName: 'Shop Page - Coin Packs',
      variantId: '19200:25535',
      fileKey: shopRevisionFileKey,
      child: ShopCatalogContent(
        statusLabel: switch (catalog.status) {
          ShopPageStatus.loading => strings.shopLoading,
          ShopPageStatus.error => strings.shopError,
          ShopPageStatus.offline => strings.shopOffline,
          _ => strings.shopEmpty,
        },
        retryLabel: strings.shopRetry,
        loading: catalog.status == ShopPageStatus.loading,
        empty:
            catalog.status == ShopPageStatus.empty ||
            (catalog.status == ShopPageStatus.ready && catalog.coins.isEmpty),
        failed: catalog.status == ShopPageStatus.error,
        offline: catalog.status == ShopPageStatus.offline,
        onRetry: () => ref.invalidate(shopCatalogLoadProvider),
        child: ListView(
          key: const ValueKey('shop.coins.page'),
          padding: EdgeInsetsDirectional.only(bottom: ShopMetrics.padSheet),
          children: [
            ShopCoinPacksHeader(
              title: strings.shopCoinPacks,
              body: strings.shopCoinPacksBody,
            ),
            Padding(
              padding: EdgeInsetsDirectional.all(ShopMetrics.padSheet),
              child: ShopCatalogGrid(
                children: [
                  for (var i = 0; i < catalog.coins.length; i++)
                    ShopPackCard.coin(
                      presentation:
                          catalog.coinPresentation ==
                              ShopCoinPresentation.inline
                          ? ShopCoinCardPresentation.inline
                          : ShopCoinCardPresentation.stacked,
                      imageRetryLabel: strings.shopRetry,
                      elementId: 'shop.coins.grid-$i',
                      image: catalog.coins[i].imageUrl != null
                          ? NetworkImage(catalog.coins[i].imageUrl!)
                          : AssetImage(
                              'assets/images/shop/figma/coin_${catalog.coins[i].coins}.png',
                            ),
                      pointsIcon: const PriceTagIcon(PriceTagIconType.points),
                      cashIcon: const PriceTagIcon(PriceTagIconType.rial),
                      coinText: ShopCoinCardText(
                        amount: count(catalog.coins[i].coins),
                        unit: strings.shopCoinCount('').trim(),
                        bonus: count(catalog.coins[i].bonus),
                        bonusUnit: strings.shopPackBonusUnit,
                        plus: strings.shopAdditionSign,
                        tokenAmount: formatGain(
                          catalog.coins[i].token,
                          languageCode: language,
                        ),
                        tokenUnit: strings.shopReceiptToken,
                      ),
                      valueCaption: strings.shopPackValue,
                      valueLabel: strings.shopCoinCount(
                        count(catalog.coins[i].coins),
                      ),
                      detailLabel: strings.shopBonus(
                        count(catalog.coins[i].bonus),
                      ),
                      tokenLabel: strings.shopToken(
                        count(catalog.coins[i].token),
                      ),
                      pointsAmount: count(catalog.coins[i].points),
                      pointsUnit: strings.homePointsUnit,
                      cashAmount: count(catalog.coins[i].cash),
                      cashUnit: strings.shopCashUnit,
                      priceCaption: strings.shopPackPrice,
                      showCta: true,
                      ctaLabel: strings.shopBuyPack,
                      onCta: () => openShopBuy(context, i),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: ShopMetrics.padSheet,
              ),
              child: ShopPaymentNote(
                elementId: 'shop.coins.note',
                icon: const SourceShopIcon(ShopSourceArtwork.paymentNote),
                title: strings.shopPayNoteTitle,
                body: strings.shopPayNoteBody,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
