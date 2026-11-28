import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:p2e_design_system/design_system.dart';

enum ShopSourceArtwork {
  success,
  failure,
  cash,
  token,
  back,
  help,
  points,
  discount,
  crown,
  wallet,
  bank,
  bill,
  wifi,
  dataWifi,
  dataSms,
  internetH,
  internetHPlus,
  internetFourG,
  internetFourGPlus,
  internetFiveG,
  internetUnlimited,
  internetHeading,
  paymentNote,
  categoryCalls,
  categoryMessage,
  categoryInternet,
  categoryCombo,
  passClock,
  history,
  filter,
  statusSuccess,
  statusFailure,
  currencyToken,
  prizeIdentity,
  prizeAddress,
  prizeInventory,
  prizeVideoPlay,
  voucher,
}

/// Original Figma/HTML artwork; source paint is preserved.
/// This is feature artwork, not a fabricated AppIcon registry entry.
class SourceShopIcon extends AppIcon {
  const SourceShopIcon(this.artwork, {super.key});
  final ShopSourceArtwork artwork;
  @override
  String get iconId => 'shop.source.${artwork.name}';
  @override
  AppIcon withStyle(AppIconStyle style) => this;
  @override
  AppIcon forControl(AppIconStyle style) => this;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(switch (artwork) {
    ShopSourceArtwork.prizeIdentity =>
      'assets/images/shop/figma/prize_identity.svg',
    ShopSourceArtwork.prizeAddress =>
      'assets/images/shop/figma/prize_address.svg',
    ShopSourceArtwork.prizeInventory =>
      'assets/images/shop/figma/prize_inventory.svg',
    ShopSourceArtwork.prizeVideoPlay =>
      'assets/images/shop/figma/prize_video_play.svg',
    ShopSourceArtwork.voucher => 'assets/images/shop/figma/voucher.svg',
    ShopSourceArtwork.success ||
    ShopSourceArtwork.failure ||
    ShopSourceArtwork.cash ||
    ShopSourceArtwork.token => 'assets/images/shop/receipt_${artwork.name}.svg',
    ShopSourceArtwork.statusSuccess =>
      'assets/images/shop/figma/status_success.svg',
    ShopSourceArtwork.statusFailure =>
      'assets/images/shop/figma/status_failure.svg',
    ShopSourceArtwork.currencyToken => 'assets/images/shop/figma/token.svg',
    ShopSourceArtwork.dataWifi => 'assets/images/shop/figma/data_wifi.svg',
    ShopSourceArtwork.dataSms => 'assets/images/shop/figma/data_sms.svg',
    ShopSourceArtwork.internetH => 'assets/images/shop/figma/internet_h.svg',
    ShopSourceArtwork.internetHPlus =>
      'assets/images/shop/figma/internet_h_plus.svg',
    ShopSourceArtwork.internetFourG =>
      'assets/images/shop/figma/internet_4g.svg',
    ShopSourceArtwork.internetFourGPlus =>
      'assets/images/shop/figma/internet_4g_plus.svg',
    ShopSourceArtwork.internetFiveG =>
      'assets/images/shop/figma/internet_5g.svg',
    ShopSourceArtwork.internetUnlimited =>
      'assets/images/shop/figma/internet_unlimited.svg',
    ShopSourceArtwork.internetHeading =>
      'assets/images/shop/figma/internet_heading.svg',
    ShopSourceArtwork.paymentNote =>
      'assets/images/shop/figma/payment_note.svg',
    ShopSourceArtwork.categoryCalls =>
      'assets/images/shop/figma/category_calls.svg',
    ShopSourceArtwork.categoryMessage =>
      'assets/images/shop/figma/category_message.svg',
    ShopSourceArtwork.categoryInternet =>
      'assets/images/shop/figma/category_internet.svg',
    ShopSourceArtwork.categoryCombo =>
      'assets/images/shop/figma/category_combo.svg',
    ShopSourceArtwork.passClock => 'assets/images/shop/figma/pass_clock.svg',
    _ => 'assets/images/shop/figma/${artwork.name}.svg',
  }, excludeFromSemantics: true);
}

/// Original source raster. The consuming component owns its measured slot.
class ShopCoinArtwork extends AppIcon {
  const ShopCoinArtwork(this.coins, {super.key});
  final int coins;
  @override
  String get iconId => 'shop.coin.$coins';
  @override
  AppIcon withStyle(AppIconStyle style) => this;
  @override
  AppIcon forControl(AppIconStyle style) => this;
  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/shop/figma/coin_$coins.png',
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
}
