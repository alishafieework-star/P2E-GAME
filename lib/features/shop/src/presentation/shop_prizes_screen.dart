import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_browse_page.dart';
import 'shop_catalog.dart';
import 'widgets/shop_catalog_content.dart';
import 'widgets/shop_catalog_grid.dart';
import 'widgets/shop_coin_packs_header.dart';
import 'widgets/shop_identity.dart';
import 'widgets/shop_physical_prize_card.dart';
import 'widgets/shop_prize_detail_content.dart';
import 'widgets/shop_sheet.dart';
import 'widgets/shop_physical_content.dart';
import 'widgets/shop_money_icon.dart';

ImageProvider? prizeArtwork(String? url) => url == null || url.isEmpty
    ? null
    : Uri.parse(url).hasScheme
    ? NetworkImage(url)
    : AssetImage('assets/images/shop/figma/${url.substring('shop/'.length)}');

class ShopPrizesScreen extends ConsumerWidget {
  const ShopPrizesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context),
        catalog = ref.watch(shopCatalogProvider);
    final language = Localizations.localeOf(context).languageCode;
    String count(int n) => formatCount(n, languageCode: language);
    final balance = ref.watch(balanceProvider).asData?.value.points;
    return ShopBrowsePage(
      elementId: 'shop.prizes.page',
      rawSetName: 'Shop Page - Physical Prizes',
      variantId: '19177:19442',
      fileKey: shopRevisionFileKey,
      child: _catalogState(
        context,
        ref,
        catalog,
        catalog.prizes.isEmpty,
        ListView(
          key: const ValueKey('shop.prizes.page'),
          padding: EdgeInsetsDirectional.only(bottom: ShopMetrics.padSheet),
          children: [
            ShopCoinPacksHeader(
              title: s.shopPhysicalPrizes,
              body: s.shopPrizesBody,
              kind: ShopCatalogHeaderKind.prizes,
            ),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                ShopMetrics.padSheet,
                ShopMetrics.padMd,
                ShopMetrics.padSheet,
                ShopMetrics.padSheet,
              ),
              child: ShopCatalogGrid(
                children: [
                  for (final p in catalog.prizes)
                    ShopPhysicalPrizeCard(
                      key: ValueKey('shop.prize.${p.key}'),
                      fileKey: shopRevisionFileKey,
                      sourceVariantId: '19177:19505',
                      onPressed: () =>
                          GoRouter.of(context)
                              .push(AppLocations.shopPrize(p.key)),
                      elementId: 'shop.prizes.grid.${p.key}',
                      image: prizeArtwork(p.imageUrl),
                      imageRetryLabel: s.shopRetry,
                      imageFormat: p.id == ShopPrizeId.ps5
                          ? ShopPrizeImageFormat.portrait
                          : ShopPrizeImageFormat.square,
                      title: p.title,
                      details: p.details,
                      balanceAmount: balance == null
                          ? s.homeValueUnknown
                          : count(balance),
                      pointsAmount: count(p.points),
                      pointsUnit: s.homePointsUnit,
                      cashAmount: count(p.cash),
                      cashUnit: s.shopCashUnit,
                      alternativeLabel: s.shopOr,
                      priceCaption: s.shopPackPrice,
                      ctaLabel: s.shopViewPack,
                      onCta: () =>
                          GoRouter.of(context)
                              .push(AppLocations.shopPrize(p.key)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ShopPrizeDetailsScreen extends ConsumerWidget {
  const ShopPrizeDetailsScreen({super.key, required this.id});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context),
        catalog = ref.watch(shopCatalogProvider);
    ShopPrize? prize;
    for (final p in catalog.prizes) {
      if (p.key == id) {
        prize = p;
        break;
      }
    }
    final p = prize;
    final language = Localizations.localeOf(context).languageCode;
    String count(int n) => formatCount(n, languageCode: language);
    final balance = ref.watch(balanceProvider).asData?.value.points;
    return ShopBrowsePage(
      elementId: 'shop.prize.details',
      rawSetName: 'Shop Page - Physical Prizes - Prize Details',
      variantId: '19177:19693',
      fileKey: shopRevisionFileKey,
      child: _catalogState(
        context,
        ref,
        catalog,
        p == null,
        p == null
            ? const SizedBox.shrink()
            : ShopPrizeDetailContent(
                title: p.title,
                subtitle: s.shopPrizeSubtitle(p.details, p.delivery),
                image: prizeArtwork(p.detailImageUrl ?? p.imageUrl),
                rows: [
                  (s.shopPrizeModel, s.shopPrizeModelValue(p.title, p.details)),
                  (s.shopPrizeDelivery, p.delivery),
                  (s.shopPrizeRequirements, p.requirements),
                  (s.shopPrizeIdentity, p.identityStatus),
                  (
                    s.shopPrizeBalance,
                    balance == null ? s.homeValueUnknown : count(balance),
                  ),
                ],
                rowUnits: balance == null ? const {} : {4: s.homePointsUnit},
                priceLabel: s.shopPrizePrice,
                points: count(p.points),
                pointsUnit: s.homePointsUnit,
                cash: count(p.cash),
                cashUnit: s.shopCashUnit,
                orLabel: s.shopOr,
                howLabel: s.shopPrizeHow,
                instructions: p.instructions,
                media: [
                  for (final m in p.media)
                    ShopPrizeMediaView(
                      video: m.kind == ShopPrizeMediaKind.video,
                      image: prizeArtwork(
                        m.kind == ShopPrizeMediaKind.image
                            ? m.url
                            : m.posterUrl,
                      ),
                    ),
                ],
                cashActionLabel: s.shopPrizeBuyCash,
                pointsActionLabel: p.canBuyWithPoints
                    ? s.shopRedeemPack
                    : s.shopPrizeInsufficient,
                retryLabel: s.shopRetry,
                onCash: () =>
                    GoRouter.of(context)
                        .push(AppLocations.shopPrizeRedeem(p.key, cash: true)),
                onPoints: () {
                  if (p.canBuyWithPoints) {
                    GoRouter.of(context)
                        .push(AppLocations.shopPrizeRedeem(p.key));
                    return;
                  }
                  ShopSheet.show(
                    context,
                    elementId: 'shop.prize.insufficient',
                    child: ShopFrame(
                      elementId: 'shop.prize.insufficient.content',
                      componentId: 'shop.prize.insufficient',
                      rawSetName: 'Not enough points',
                      rawVariantName: 'sheet',
                      variantId: '19177:20251',
                      variants: const {'state': 'insufficient'},
                      fileKey: shopRevisionFileKey,
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          ShopMetrics.padSheet,
                          ShopMetrics.padSheet,
                          ShopMetrics.padSheet,
                          ShopMetrics.gapXs,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: EdgeInsetsDirectional.symmetric(
                                horizontal: ShopMetrics.padMd,
                              ),
                              child: Text(
                                s.shopPhysicalNotEnough,
                                style: shopText(context, ShopText.sheet),
                              ),
                            ),
                            SizedBox(height: ShopMetrics.padSheet),
                            ShopPhysicalReceipt(
                              costLabel: s.shopPhysicalYouNeed,
                              cost: count(
                                (p.points - (balance ?? 0)).clamp(0, p.points),
                              ),
                              costUnit: s.homePointsUnit,
                              rowUnits: {
                                0: s.homePointsUnit,
                                1: s.homePointsUnit,
                              },
                              icon: const ShopMoneyIcon(ShopCurrency.points),
                              rows: [
                                (
                                  s.shopPhysicalYourBalance,
                                  balance == null
                                      ? s.homeValueUnknown
                                      : count(balance),
                                ),
                                (s.shopPhysicalPrizePrice, count(p.points)),
                              ],
                            ),
                            SizedBox(
                              height: ShopMetrics.padSheet + ShopMetrics.padMd,
                            ),
                            ShopPhysicalActions(
                              actions: [
                                AppButton(
                                  elementId: 'shop.prize.earn',
                                  label: s.shopPhysicalEarnPoints,
                                  family: AppButtonFamily.hug,
                                  backgroundColor: ShopRoles.surfaceHigh
                                      .resolve(context),
                                  foregroundColor: ShopRoles.emphasis.resolve(
                                    context,
                                  ),
                                  onPressed: () {
                                    Navigator.of(
                                      context,
                                      rootNavigator: true,
                                    ).pop();
                                    GoRouter.of(context)
                                        .go(AppLocations.missions);
                                  },
                                ),
                                AppButton(
                                  elementId: 'shop.prize.insufficient-cash',
                                  label: s.shopPrizeBuyCash,
                                  family: AppButtonFamily.fill,
                                  tone: AppButtonTone.accent,
                                  onPressed: () {
                                    Navigator.of(
                                      context,
                                      rootNavigator: true,
                                    ).pop();
                                    GoRouter.of(context).push(
                                      AppLocations.shopPrizeRedeem(
                                        p.key,
                                        cash: true,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

Widget _catalogState(
  BuildContext context,
  WidgetRef ref,
  ShopCatalog catalog,
  bool empty,
  Widget child,
) {
  final s = AppLocalizations.of(context);
  return ShopCatalogContent(
    loading: catalog.status == ShopPageStatus.loading,
    empty:
        catalog.status == ShopPageStatus.empty ||
        (catalog.status == ShopPageStatus.ready && empty),
    failed: catalog.status == ShopPageStatus.error,
    offline: catalog.status == ShopPageStatus.offline,
    statusLabel: switch (catalog.status) {
      ShopPageStatus.loading => s.shopLoading,
      ShopPageStatus.error => s.shopError,
      ShopPageStatus.offline => s.shopOffline,
      _ => s.shopEmpty,
    },
    retryLabel: s.shopRetry,
    onRetry: () => ref.invalidate(shopCatalogLoadProvider),
    child: child,
  );
}
