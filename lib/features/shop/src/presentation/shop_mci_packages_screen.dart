import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/widgets/collection_section.dart';

import 'shop_browse_page.dart';
import 'shop_catalog.dart';
import 'shop_pack_checkout.dart';
import 'shop_providers.dart';
import 'widgets/shop_category_card.dart';
import 'widgets/shop_catalog_content.dart';
import 'widgets/shop_pack_card.dart';

import 'package:mygame_p2e/shared/widgets/price_tag_icon.dart';

import 'widgets/shop_points_inventory.dart';
import 'widgets/shop_rewards_pass_card.dart';
import 'widgets/shop_source_artwork.dart';
import 'widgets/shop_mci_header.dart';
import 'widgets/shop_mci_categories.dart';
import 'widgets/shop_inventory_coin_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// MCI Packages. `106:29652` is the phone viewport and `106:29787` is the
/// same page scrolled through the rewards pass.
class ShopMciPackagesScreen extends ConsumerWidget {
  const ShopMciPackagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final catalog = ref.watch(shopCatalogProvider);
    final balance = ref.watch(balanceProvider).asData?.value;
    final unknown = strings.homeValueUnknown;
    String count(int value) => formatCount(value, languageCode: language);
    final points = balance == null
        ? unknown
        : formatCount(balance.points, languageCode: language);
    final ready = [
      for (var i = 0; i < catalog.data.length; i++)
        if (catalog.data[i].claimable) i,
    ];
    return ShopBrowsePage(
      elementId: 'shop.packages.page',
      rawSetName: 'Shop Page - MCI Packages',
      variantId: '106:29787',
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
            (catalog.status == ShopPageStatus.ready && catalog.data.isEmpty),
        failed: catalog.status == ShopPageStatus.error,
        offline: catalog.status == ShopPageStatus.offline,
        onRetry: () => ref.invalidate(shopCatalogLoadProvider),
        child: ListView(
          key: const ValueKey('shop.packages.page'),
          padding: EdgeInsetsDirectional.zero,
          children: [
            ShopMciHeader(
              title: strings.shopMciPackages,
              lead: strings.shopMciLineLead,
              phone: strings.shopMciLinePhone(strings.shopMciLineValue),
              suffix: strings.shopMciLineEnd,
              lineSemanticLabel: strings.shopMciLine(strings.shopMciLineValue),
            ),
            ShopMciCategories(
              inventory: ShopPointsInventory(
                elementId: 'shop.packages.points',
                icon: const ShopInventoryCoinArtwork(),
                label: strings.shopYourPoints,
                amount: strings.shopPointsLine(points, strings.homePointsUnit),
                amountText: points,
                unitText: strings.homePointsUnit,
                actionLabel: strings.shopEarnMore,
              ),
              categories: [
                ShopCategoryCard(
                  elementId: 'shop.packages.calls',
                  kind: ShopCategoryKind.calls,
                  icon: const SourceShopIcon(ShopSourceArtwork.categoryCalls),
                  title: strings.shopCategoryCalls,
                  subtitle: strings.shopCategoryPacks,
                  semanticLabel: strings.shopCallsPacks,
                ),
                ShopCategoryCard(
                  elementId: 'shop.packages.sms',
                  kind: ShopCategoryKind.message,
                  icon: const SourceShopIcon(ShopSourceArtwork.categoryMessage),
                  title: strings.shopCategoryMessage,
                  subtitle: strings.shopCategoryPacks,
                  semanticLabel: strings.shopMessagePacks,
                  badgeLabel: count(4),
                ),
                ShopCategoryCard(
                  elementId: 'shop.packages.internet',
                  kind: ShopCategoryKind.internet,
                  icon: const SourceShopIcon(
                    ShopSourceArtwork.categoryInternet,
                  ),
                  title: strings.shopInternet,
                  subtitle: strings.shopCategoryPacks,
                  semanticLabel: strings.shopInternetPacks,
                  badgeLabel: count(1),
                  onPressed: () => openShopInternet(context),
                ),
                ShopCategoryCard(
                  elementId: 'shop.packages.combo',
                  kind: ShopCategoryKind.combo,
                  icon: const SourceShopIcon(ShopSourceArtwork.categoryCombo),
                  title: strings.shopCategoryCombo,
                  subtitle: strings.shopCategoryPacks,
                  semanticLabel: strings.shopComboPacks,
                ),
              ],
            ),
            CollectionSection(
              elementId: 'shop.packages.ready',
              header: AppSectionHeader(
                presentation: AppSectionHeaderPresentation.shop,
                elementId: 'shop.packages.ready.header',
                title: strings.shopReadyToBuy,
                actionLabel: strings.shopViewAll,
                actionChevron: false,
                onAction: () => openShopInternet(context),
              ),
              content: AppShelf(
                elementId: 'shop.packages.ready.shelf',
                spacing: AppShelfSpacing.tight,
                children: [
                  for (final index in ready)
                    _readyCard(
                      context,
                      ref,
                      strings,
                      catalog.data[index],
                      index,
                      count,
                      language,
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.all(ShopMetrics.padSheet),
              child: ShopRewardsPassCard(
                elementId: 'shop.packages.rewards',
                title: strings.shopRewardsTitle,
                body: strings.shopRewardsBody,
                seasonLabel: strings.shopRewardsSeason,
                daysLeft: strings.shopRewardsDays(count(24)),
                daysText: ShopRewardTextParts(
                  amount: count(24),
                  unit: strings.shopRewardsDaysUnit,
                ),
                clockIcon: const SourceShopIcon(ShopSourceArtwork.passClock),
                pointsIcon: const SourceShopIcon(ShopSourceArtwork.points),
                pointsLabel: strings.shopPointsLine(
                  points,
                  strings.homePointsUnit,
                ),
                pointsText: ShopRewardTextParts(
                  amount: points,
                  unit: strings.homePointsUnit,
                ),
                nextRewardLabel: strings.shopRewardsNext,
                nextRewardAmount: strings.shopPointsLine(
                  count(5000),
                  strings.homePointsUnit,
                ),
                nextRewardText: ShopRewardTextParts(
                  amount: count(5000),
                  unit: strings.homePointsUnit,
                ),
                completedSteps: 4,
                totalSteps: 7,
                ctaLabel: strings.shopRewardsUnlock,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _readyCard(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations strings,
    ShopDataPack pack,
    int index,
    String Function(int value) count,
    String language,
  ) {
    final kind = pack.kind == ShopDataKind.internet
        ? strings.shopInternet
        : strings.shopSms;
    final amount = pack.kind == ShopDataKind.internet
        ? strings.shopGigabytes(count(pack.amount))
        : count(pack.amount);
    final title = strings.shopDataTitle(amount, kind);
    Future<void> open() {
      return redeemShopPack(
        context: context,
        shop: ref.read(shopRepositoryProvider),
        strings: strings,
        language: language,
        sku: pack.sku,
        title: title,
        days: pack.days,
        points: pack.points,
        emphasis: amount,
        kind: pack.kind == ShopDataKind.internet
            ? strings.shopReceiptInternet
            : strings.shopSms,
      );
    }

    return ShopPackCard.data(
      pointsIcon: const PriceTagIcon(PriceTagIconType.points),
      elementId: 'shop.packages.pack-$index',
      dataText: ShopDataCardText(
        amount: amount,
        unit: kind,
        days: count(pack.days),
        durationUnit: strings.shopDurationUnit,
      ),
      icon: pack.kind == ShopDataKind.internet
          ? const SourceShopIcon(ShopSourceArtwork.dataWifi)
          : const SourceShopIcon(ShopSourceArtwork.dataSms),
      valueLabel: title,
      detailLabel: strings.shopDuration(count(pack.days)),
      pointsAmount: count(pack.points),
      pointsUnit: strings.homePointsUnit,
      previousPoints: count(ShopCatalog.packagesStruckPoints),
      priceCaption: strings.shopPackPrice,
      showCta: true,
      claimable: true,
      ctaLabel: strings.shopBuyPack,
      onCta: open,
      onPressed: open,
    );
  }
}
