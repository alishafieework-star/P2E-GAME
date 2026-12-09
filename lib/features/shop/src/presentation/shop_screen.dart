import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/navigation/push_once.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/widgets/collection_section.dart';
import 'package:mygame_p2e/shared/widgets/player_avatar.dart';
import 'package:mygame_p2e/shared/widgets/section_error.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_browse_page.dart';
import 'shop_catalog.dart';
import 'shop_pack_checkout.dart';
import 'shop_providers.dart';
import 'widgets/shop_identity.dart';
import 'widgets/shop_pack_card.dart';

import 'package:mygame_p2e/shared/widgets/price_tag_icon.dart';

import 'widgets/shop_physical_prize_card.dart';
import 'widgets/shop_promo_banner.dart';
import 'widgets/shop_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

ImageProvider _catalogArtwork(String url) => Uri.parse(url).hasScheme
    ? NetworkImage(url)
    : AssetImage('assets/images/shop/figma/${url.substring('shop/'.length)}');

/// Shop tab. Frame `106:25002` is the phone viewport; `106:25172` is the
/// same page scrolled out. The shell already owns the Navigator.
class ShopScreen extends ConsumerWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final top = MediaQuery.paddingOf(context).top;
    final surface = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness)
        .color('Surface/Base');
    final page = ShopFrame(
      elementId: 'shop.page',
      componentId: 'shop.page',
      rawSetName: 'Shop Page',
      rawVariantName: 'expand',
      variantId: '19200:25334',
      fileKey: shopRevisionFileKey,
      variants: const {'scroll': 'expand'},
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(top: top),
            child: const _ShopAppBar(),
          ),
          const Expanded(child: _ShopBody()),
        ],
      ),
    );
    final canvas = ColoredBox(color: surface, child: page);
    if (SizeClass.of(context) == SizeClass.compact) return canvas;
    return ColoredBox(
      color: surface,
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(width: AdaptiveTokens.contentMaxWidth, child: canvas),
      ),
    );
  }
}

class _ShopAppBar extends ConsumerWidget {
  const _ShopAppBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final balance = ref.watch(balanceProvider).asData?.value;
    final profile = ref.watch(profileProvider).asData?.value;
    final name = profile?.displayName.trim() ?? '';
    final avatar = profile?.avatar;
    final unknown = strings.homeValueUnknown;
    final points = balance == null
        ? unknown
        : formatCount(balance.points, languageCode: language);
    final coins = balance == null
        ? unknown
        : formatCount(balance.coins, languageCode: language);
    return AppBarContent(
      elementId: 'shop.app-bar',
      configuration: HomeAppBar(
        trailingArtwork: const SourceShopIcon(ShopSourceArtwork.history),
        avatar: AppBarAvatar(
          text: name.isEmpty ? unknown : name.characters.first.toUpperCase(),
          content: avatar?.mode == PlayerAvatarMode.character
              ? PlayerAvatar(
                  letter: name.isEmpty
                      ? 'A'
                      : name.characters.first.toUpperCase(),
                  theme: avatar!.theme,
                  character: avatar.character,
                  size: PlayerAvatarSize.compact,
                )
              : null,
        ),
        wallet: AppBarWallet(
          points: points,
          unit: strings.homePointsUnit,
          coins: coins,
          pointsSemanticLabel: strings.homePointsLabel(points),
          coinsSemanticLabel: strings.homeCoinsLabel(coins),
        ),
        profile: AppBarAction(
          label: strings.homeProfile,
          onPressed: () => pushOnce<void>(context, AppLocations.accountMenu),
        ),
        help: AppBarAction(
          label: strings.shopHistory,
          onPressed: () => openShopHistory(context),
        ),
        addCoins: AppBarAction(label: strings.homeAddCoins, onPressed: null),
      ),
    );
  }
}

class _ShopBody extends ConsumerWidget {
  const _ShopBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(shopCatalogProvider);
    final strings = AppLocalizations.of(context);
    return switch (catalog.status) {
      ShopPageStatus.loading => _Status(strings.shopLoading),
      ShopPageStatus.empty => _Status(strings.shopEmpty),
      ShopPageStatus.offline => _Failure(
        elementId: 'shop.offline',
        message: strings.shopOffline,
        retryLabel: strings.shopRetry,
        onRetry: () => ref.invalidate(shopCatalogLoadProvider),
      ),
      ShopPageStatus.error => _Failure(
        elementId: 'shop.error',
        message: strings.shopError,
        retryLabel: strings.shopRetry,
        onRetry: () => ref.invalidate(shopCatalogLoadProvider),
      ),
      ShopPageStatus.ready => _Ready(catalog: catalog),
    };
  }
}

class _Ready extends ConsumerWidget {
  const _Ready({required this.catalog});

  final ShopCatalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    String count(int value) => formatCount(value, languageCode: language);
    final sections = <ShopModule, Widget>{
      ShopModule.discount: _Promo(
        elementId: 'shop.promo.discount',
        kickerKey: _PromoCopy.discount,
        banners: catalog.banners
            .where((b) => b.placement == ShopBannerPlacement.discount)
            .toList(),
      ),
      ShopModule.coins: catalog.coins.isEmpty
          ? const SizedBox.shrink()
          : CollectionSection(
              elementId: 'shop.coins',
              header: AppSectionHeader(
                presentation: AppSectionHeaderPresentation.shop,
                elementId: 'shop.coins.header',
                title: strings.shopCoinPacks,
                actionLabel: strings.shopViewAll,
                actionChevron: false,
                onAction: () =>
                    GoRouter.maybeOf(context)?.push(AppLocations.shopCoins),
              ),
              content: AppShelf(
                elementId: 'shop.coins.shelf',
                spacing: AppShelfSpacing.tight,
                children: [
                  for (var i = 0; i < catalog.coins.length; i++)
                    ShopPackCard.coin(
                      presentation:
                          catalog.coinPresentation ==
                              ShopCoinPresentation.inline
                          ? ShopCoinCardPresentation.inline
                          : ShopCoinCardPresentation.stacked,
                      showCta:
                          catalog.coinPresentation ==
                          ShopCoinPresentation.inline,
                      ctaLabel: strings.shopBuyPack,
                      onCta: () => openShopBuy(context, i),
                      imageRetryLabel: strings.shopRetry,
                      elementId: 'shop.coins.pack-$i',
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
                      onPressed:
                          catalog.coinPresentation ==
                              ShopCoinPresentation.inline
                          ? null
                          : () => openShopBuy(context, i),
                    ),
                ],
              ),
            ),
      ShopModule.packages: catalog.data.isEmpty
          ? const SizedBox.shrink()
          : CollectionSection(
              elementId: 'shop.data',
              header: AppSectionHeader(
                presentation: AppSectionHeaderPresentation.shop,
                elementId: 'shop.data.header',
                title: strings.shopMciPackages,
                actionLabel: strings.shopViewAll,
                actionChevron: false,
                onAction: () =>
                    GoRouter.maybeOf(context)?.push(AppLocations.shopPackages),
              ),
              content: AppShelf(
                elementId: 'shop.data.shelf',
                spacing: AppShelfSpacing.tight,
                children: [
                  for (var i = 0; i < catalog.data.length; i++)
                    _dataCard(
                      context,
                      ref,
                      strings,
                      catalog.data[i],
                      i,
                      count,
                      language,
                    ),
                ],
              ),
            ),
      ShopModule.prizePromo: _Promo(
        elementId: 'shop.promo.prizes',
        kickerKey: _PromoCopy.prizes,
        banners: catalog.banners
            .where((b) => b.placement == ShopBannerPlacement.prizes)
            .toList(),
      ),
      ShopModule.prizes: catalog.prizes.isEmpty
          ? const SizedBox.shrink()
          : CollectionSection(
              elementId: 'shop.prizes',
              header: AppSectionHeader(
                presentation: AppSectionHeaderPresentation.shop,
                elementId: 'shop.prizes.header',
                title: strings.shopPhysicalPrizes,
                actionLabel: strings.shopViewAll,
                actionChevron: false,
                onAction: () =>
                    GoRouter.of(context).push(AppLocations.shopPrizes),
              ),
              content: AppShelf(
                elementId: 'shop.prizes.shelf',
                spacing: AppShelfSpacing.tight,
                children: [
                  for (var i = 0; i < catalog.prizes.length; i++)
                    ShopPhysicalPrizeCard(
                      imageRetryLabel: strings.shopRetry,
                      elementId: 'shop.prizes.card-$i',
                      onPressed: () => GoRouter.of(context)
                          .push(AppLocations.shopPrize(catalog.prizes[i].key)),
                      fileKey: shopRevisionFileKey,
                      sourceVariantId: catalog.prizes[i].id == ShopPrizeId.ps5
                          ? '19200:25452'
                          : '19200:25408',
                      imageFormat: catalog.prizes[i].id == ShopPrizeId.ps5
                          ? ShopPrizeImageFormat.portrait
                          : ShopPrizeImageFormat.square,
                      balanceAmount: count(
                        ref.watch(balanceProvider).asData?.value.points ?? 0,
                      ),
                      image: catalog.prizes[i].imageUrl == null
                          ? null
                          : _catalogArtwork(catalog.prizes[i].imageUrl!),
                      title: catalog.prizes[i].title,
                      details: catalog.prizes[i].details,
                      priceCaption: strings.shopPackPrice,
                      pointsAmount: count(catalog.prizes[i].points),
                      pointsUnit: strings.homePointsUnit,
                      cashAmount: count(catalog.prizes[i].cash),
                      cashUnit: strings.shopCashUnit,
                      kindLabel: strings.shopPhysicalPrize,
                      ctaLabel: strings.shopViewPack,
                      onCta: () => GoRouter.of(context)
                          .push(AppLocations.shopPrize(catalog.prizes[i].key)),
                    ),
                ],
              ),
            ),
      ShopModule.vouchers: catalog.vouchers.isEmpty
          ? const SizedBox.shrink()
          : CollectionSection(
              elementId: 'shop.vouchers',
              header: AppSectionHeader(
                presentation: AppSectionHeaderPresentation.shop,
                elementId: 'shop.vouchers.header',
                title: strings.shopVouchers,
                actionLabel: strings.shopViewAll,
                actionChevron: false,
                onAction: null,
              ),
              content: AppShelf(
                elementId: 'shop.vouchers.shelf',
                spacing: AppShelfSpacing.tight,
                children: [
                  for (final p in catalog.vouchers)
                    ShopPhysicalPrizeCard(
                      elementId: 'shop.voucher.${p.key}',
                      fileKey: shopRevisionFileKey,
                      sourceVariantId: '19200:27587',
                      imageIcon: const SourceShopIcon(
                        ShopSourceArtwork.voucher,
                      ),
                      pointsOnly: true,
                      title: p.title,
                      details: p.details,
                      balanceAmount:
                          ref.watch(balanceProvider).asData?.value.points ==
                              null
                          ? strings.homeValueUnknown
                          : count(
                              ref.watch(balanceProvider).asData!.value.points,
                            ),
                      pointsAmount: count(p.points),
                      pointsUnit: strings.homePointsUnit,
                      cashAmount: count(p.cash),
                      cashUnit: strings.shopCashUnit,
                      priceCaption: strings.shopPackPrice,
                      ctaLabel: strings.shopViewPack,
                    ),
                ],
              ),
            ),
    };
    return ListView(
      key: const ValueKey('shop.page'),
      padding: EdgeInsetsDirectional.only(bottom: ShopMetrics.padSheet),
      children: [
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            ShopMetrics.padSheet,
            ShopMetrics.padSheet,
            ShopMetrics.padSheet,
            ShopMetrics.storeHeaderBottom,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: ShopMetrics.storeHeaderHeight,
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: ShopMetrics.storeTitleInset,
              ),
              child: Align(
                heightFactor: 1,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  strings.shopTitle,
                  style: shopText(context, ShopText.page),
                ),
              ),
            ),
          ),
        ),
        for (final module in catalog.modules)
          if (sections[module] != null) sections[module]!,
      ],
    );
  }

  Widget _dataCard(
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
    return ShopPackCard.data(
      cashAmount: pack.cash == null ? null : count(pack.cash!),
      cashUnit: pack.cash == null ? null : strings.shopCashUnit,
      cashIcon: const PriceTagIcon(PriceTagIconType.rial),
      pointsIcon: const PriceTagIcon(PriceTagIconType.points),
      elementId: 'shop.data.pack-$index',
      priceCaption: strings.shopPackPrice,
      dataText: ShopDataCardText(
        amount: amount,
        unit: kind,
        days: count(pack.days),
        durationUnit: strings.shopDurationUnit,
      ),
      progressLabel: pack.progress == null
          ? null
          : strings.shopProgressPercent(count((pack.progress! * 100).round())),
      icon: pack.kind == ShopDataKind.internet
          ? const SourceShopIcon(ShopSourceArtwork.dataWifi)
          : const SourceShopIcon(ShopSourceArtwork.dataSms),
      valueLabel: title,
      detailLabel: strings.shopDuration(count(pack.days)),
      pointsAmount: count(pack.points),
      pointsUnit: strings.homePointsUnit,
      previousPoints: count(pack.previousPoints),
      claimable: pack.claimable,
      inProgress: pack.inProgress,
      progress: pack.progress,
      showCta: !pack.inProgress,
      ctaLabel: pack.inProgress ? null : strings.shopBuyPack,
      onCta: pack.inProgress
          ? null
          : () => redeemShopPack(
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
            ),
    );
  }
}

enum _PromoCopy { discount, prizes }

class _Promo extends StatefulWidget {
  const _Promo({
    required this.elementId,
    required this.kickerKey,
    required this.banners,
  });

  final String elementId;
  final _PromoCopy kickerKey;
  final List<ShopBanner> banners;

  @override
  State<_Promo> createState() => _PromoState();
}

class _PromoState extends State<_Promo> {
  var _index = 0;

  @override
  void didUpdateWidget(_Promo oldWidget) {
    super.didUpdateWidget(oldWidget);
    _index = widget.banners.isEmpty
        ? 0
        : _index.clamp(0, widget.banners.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final discount = widget.kickerKey == _PromoCopy.discount;
    Widget banner([ShopBanner? source]) => ShopPromoBanner(
      imageRetryLabel: strings.shopRetry,
      accessibilityLabel: source?.accessibilityLabel,
      elementId: source == null
          ? widget.elementId
          : '${widget.elementId}.${source.id}',
      image: source == null ? null : _catalogArtwork(source.imageUrl),
      presentation: discount
          ? ShopPromoPresentation.discount
          : ShopPromoPresentation.prizes,
      variantId: discount ? '106:25183' : '106:25229',
      codeLabel: discount ? strings.shopPromoCodeLabel : null,
      code: discount ? strings.shopPromoCode : null,
      kicker: discount
          ? strings.shopPromoDiscountKicker
          : strings.shopPromoPrizeKicker,
      title: discount
          ? strings.shopPromoDiscountTitle
          : strings.shopPromoPrizeTitle,
      body: discount
          ? strings.shopPromoDiscountBody
          : strings.shopPromoPrizeBody,
      actionLabel: discount
          ? strings.shopPromoDiscountAction
          : strings.shopPromoPrizeAction,
      onPressed: switch (source?.destination) {
        ShopBannerDestination.coins => () => GoRouter.of(
          context,
        ).push(AppLocations.shopCoins),
        ShopBannerDestination.prizes => () => GoRouter.of(
          context,
        ).push(AppLocations.shopPrizes),
        ShopBannerDestination.packages => () => GoRouter.of(
          context,
        ).push(AppLocations.shopPackages),
        null => null,
      },
    );
    if (widget.banners.isEmpty) {
      return const SizedBox.shrink();
    }
    final index = _index.clamp(0, widget.banners.length - 1);
    return Padding(
      padding: EdgeInsetsDirectional.only(
        top: discount ? 0 : ShopMetrics.padSheet,
        bottom: ShopMetrics.padSheet,
      ),
      child: Column(
        children: [
          AppShelf(
            elementId: '${widget.elementId}.shelf',
            layout: AppShelfLayout.paged,
            pageIndex: index,
            onPageChanged: (value) => setState(() => _index = value),
            children: [for (final source in widget.banners) banner(source)],
          ),
          if (widget.banners.length > 1) ...[
            SizedBox(height: ShopMetrics.promoIndicatorGap),
            AppPageIndicator(
              elementId: '${widget.elementId}.pages',
              count: widget.banners.length,
              index: index,
            ),
          ],
        ],
      ),
    );
  }
}

class _Status extends StatelessWidget {
  const _Status(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsetsDirectional.all(ShopMetrics.padSheet),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: shopText(context, ShopText.body),
        ),
      ),
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({
    required this.elementId,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String elementId;
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SectionError(
        elementId: elementId,
        message: message,
        retryLabel: retryLabel,
        onRetry: onRetry,
      ),
    );
  }
}
