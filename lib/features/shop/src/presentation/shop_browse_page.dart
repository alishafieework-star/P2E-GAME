import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:p2e_design_system/design_system.dart';

import 'widgets/shop_identity.dart';
import 'widgets/shop_source_artwork.dart';

/// Pushed shop page. The header reuses the home App Bar: back sits in the
/// avatar slot, and the original History artwork opens History.
class ShopBrowsePage extends ConsumerWidget {
  const ShopBrowsePage({
    super.key,
    required this.elementId,
    required this.rawSetName,
    required this.variantId,
    required this.child,
    this.fileKey = shopFileKey,
  });

  final String elementId;
  final String rawSetName;
  final String variantId;
  final String fileKey;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final balance = ref.watch(balanceProvider).asData?.value;
    final unknown = strings.homeValueUnknown;
    final points = balance == null
        ? unknown
        : formatCount(balance.points, languageCode: language);
    final coins = balance == null
        ? unknown
        : formatCount(balance.coins, languageCode: language);
    final ink = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness)
        .color('On Surface/Base');
    final top = MediaQuery.paddingOf(context).top;
    final surface = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness)
        .color('Surface/Base');
    final page = ShopFrame(
      elementId: elementId,
      componentId: elementId,
      rawSetName: rawSetName,
      rawVariantName: 'expand',
      variantId: variantId,
      fileKey: fileKey,
      variants: const {'scroll': 'expand'},
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(top: top),
            child: PageBarMotion(
              child: AppBarContent(
                elementId: '$elementId.app-bar',
                configuration: HomeAppBar(
                  leadingArtwork: const SourceShopIcon(ShopSourceArtwork.back),
                  trailingArtwork: const SourceShopIcon(
                    ShopSourceArtwork.history,
                  ),
                  avatar: AppBarAvatar(
                    content: AssetAppIcon(
                      AppIconId.arrowLeft,
                      color: ink,
                      decorative: true,
                    ),
                  ),
                  wallet: AppBarWallet(
                    points: points,
                    unit: strings.homePointsUnit,
                    coins: coins,
                    pointsSemanticLabel: strings.homePointsLabel(points),
                    coinsSemanticLabel: strings.homeCoinsLabel(coins),
                  ),
                  profile: AppBarAction(
                    label: strings.shellBack,
                    onPressed: () => GoRouter.maybeOf(context)?.pop(),
                  ),
                  help: AppBarAction(
                    label: strings.shopHistory,
                    onPressed: () => openShopHistory(context),
                  ),
                  addCoins: AppBarAction(
                    label: strings.homeAddCoins,
                    onPressed: null,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: SafeArea(top: false, child: PageBodyMotion(child: child)),
          ),
        ],
      ),
    );
    final canvas = Material(
      color: surface,
      type: PageMotionScope.maybeOf(context) == null
          ? MaterialType.canvas
          : MaterialType.transparency,
      child: SizeClass.of(context) == SizeClass.compact
          ? page
          : Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: AdaptiveTokens.contentMaxWidth,
                child: page,
              ),
            ),
    );
    return canvas;
  }
}

/// Opens History once. A second press on the History page stays put.
void openShopHistory(BuildContext context) {
  final router = GoRouter.maybeOf(context);
  if (router == null || router.state.uri.path == AppLocations.shopHistory) {
    return;
  }
  router.push(AppLocations.shopHistory);
}

void openShopBuy(BuildContext context, int index) {
  GoRouter.maybeOf(context)?.push(AppLocations.shopBuy(index));
}

/// Opens the supplied Internet category. Other category designs are deferred
/// by D-176 and must not redirect here.
void openShopInternet(BuildContext context) {
  final router = GoRouter.maybeOf(context);
  if (router == null || router.state.uri.path == AppLocations.shopInternet) {
    return;
  }
  router.push(AppLocations.shopInternet);
}
