import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';

import 'shop_browse_page.dart';
import 'shop_catalog.dart';
import 'shop_pack_checkout.dart';
import 'shop_providers.dart';
import 'widgets/shop_catalog_content.dart';
import 'widgets/shop_pack_card.dart';

import 'package:mygame_p2e/shared/widgets/price_tag_icon.dart';

import 'widgets/shop_source_artwork.dart';
import 'widgets/shop_internet_header.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Internet Packages. `106:29922` is the only category frame supplied.
class ShopInternetPackagesScreen extends ConsumerWidget {
  const ShopInternetPackagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    String count(int value) => formatCount(value, languageCode: language);
    final catalog = ref.watch(shopCatalogProvider);
    final offers = catalog.internet;
    return ShopBrowsePage(
      elementId: 'shop.internet.page',
      rawSetName: 'Shop Page - MCI Packages - Category',
      variantId: '106:29922',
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
            (catalog.status == ShopPageStatus.ready &&
                catalog.internet.isEmpty),
        failed: catalog.status == ShopPageStatus.error,
        offline: catalog.status == ShopPageStatus.offline,
        onRetry: () => ref.invalidate(shopCatalogLoadProvider),
        child: ListView(
          key: const ValueKey('shop.internet.page'),
          padding: EdgeInsetsDirectional.only(bottom: ShopMetrics.padSheet),
          children: [
            ShopInternetHeader(title: strings.shopInternetPackages),
            Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: ShopMetrics.padSheet,
              ),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: ShopMetrics.gapLg,
                runSpacing: ShopMetrics.gapLg,
                children: [
                  for (var index = 0; index < offers.length; index++)
                    _card(
                      context,
                      ref,
                      strings,
                      offers[index],
                      index,
                      count,
                      language,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations strings,
    ShopInternetOffer offer,
    int index,
    String Function(int value) count,
    String language,
  ) {
    final amount = offer.gigabytes == null
        ? strings.shopUnlimited
        : strings.shopGigabytes(count(offer.gigabytes!));
    final title = strings.shopDataTitle(amount, strings.shopInternet);
    Future<void> open() {
      return redeemShopPack(
        context: context,
        shop: ref.read(shopRepositoryProvider),
        strings: strings,
        language: language,
        sku: offer.sku,
        title: title,
        days: offer.days,
        points: offer.points,
        emphasis: amount,
        kind: strings.shopReceiptInternet,
      );
    }

    return ShopPackCard.data(
      pointsIcon: const PriceTagIcon(PriceTagIconType.points),
      elementId: 'shop.internet.pack-$index',
      dataText: ShopDataCardText(
        amount: amount,
        unit: strings.shopInternet,
        days: count(offer.days),
        durationUnit: strings.shopDurationUnit,
      ),
      icon: SourceShopIcon(switch (offer.technology) {
        ShopInternetTechnology.wifi => ShopSourceArtwork.dataWifi,
        ShopInternetTechnology.h => ShopSourceArtwork.internetH,
        ShopInternetTechnology.hPlus => ShopSourceArtwork.internetHPlus,
        ShopInternetTechnology.fourG => ShopSourceArtwork.internetFourG,
        ShopInternetTechnology.fourGPlus => ShopSourceArtwork.internetFourGPlus,
        ShopInternetTechnology.fiveG => ShopSourceArtwork.internetFiveG,
        ShopInternetTechnology.unlimited => ShopSourceArtwork.internetUnlimited,
      }),
      valueLabel: title,
      detailLabel: strings.shopDuration(count(offer.days)),
      pointsAmount: count(offer.points),
      pointsUnit: strings.homePointsUnit,
      previousPoints: count(ShopCatalog.packagesStruckPoints),
      priceCaption: strings.shopPackPrice,
      showCta: !offer.inProgress,
      ctaLabel: offer.inProgress ? null : strings.shopBuyPack,
      onCta: offer.inProgress ? null : open,
      inProgress: offer.inProgress,
      progress: offer.progress,
      progressLabel: offer.progress == null
          ? null
          : strings.shopProgressPercent(count((offer.progress! * 100).round())),
      onPressed: open,
    );
  }
}
