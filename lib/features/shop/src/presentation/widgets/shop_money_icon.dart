import 'package:flutter/widgets.dart';
import 'package:mygame_p2e/shared/widgets/cash_currency_glyph.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_source_artwork.dart';

enum ShopCurrency { points, cash, coins, token }

enum ShopMoneyPresentation { price, reward }

/// Source currency artwork includes its colored plate, not just a white glyph.
class ShopMoneyIcon extends AppIcon {
  const ShopMoneyIcon(
    this.currency, {
    super.key,
    this.presentation = ShopMoneyPresentation.price,
  }) : assert(
         presentation != ShopMoneyPresentation.reward ||
             currency == ShopCurrency.token,
       );
  final ShopCurrency currency;
  final ShopMoneyPresentation presentation;
  @override
  String get iconId => 'shop.currency.${currency.name}';
  @override
  AppIcon withStyle(AppIconStyle style) => this;
  @override
  AppIcon forControl(AppIconStyle style) => this;
  @override
  Widget build(BuildContext context) {
    final plate = switch (currency) {
      ShopCurrency.points => ShopPaints.badgePink,
      ShopCurrency.token => ShopPaints.badgeCyan,
      _ => ShopPaints.badgeMint,
    };
    final art = switch (currency) {
      ShopCurrency.cash => const CashCurrencyGlyph(),
      ShopCurrency.token => const SourceShopIcon(
        ShopSourceArtwork.currencyToken,
      ),
      ShopCurrency.points => const SourceShopIcon(ShopSourceArtwork.points),
      ShopCurrency.coins => AssetAppIcon(
        AppIconId.pokerChip,
        color: ShopPaints.badgeMintInk.resolve(context),
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: plate.resolve(context),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: FractionallySizedBox(
          widthFactor:
              (presentation == ShopMoneyPresentation.reward
                  ? ShopMetrics.coinRewardGlyph
                  : ShopMetrics.coinPriceGlyph) /
              ShopMetrics.notch,
          heightFactor:
              (presentation == ShopMoneyPresentation.reward
                  ? ShopMetrics.coinRewardGlyph
                  : ShopMetrics.coinPriceGlyph) /
              ShopMetrics.notch,
          child: art,
        ),
      ),
    );
  }
}
