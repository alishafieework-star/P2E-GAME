import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:p2e_design_system/design_system.dart';

/// Original cash artwork used in purchase prices and campaign receipts.
class CashCurrencyGlyph extends AppIcon {
  const CashCurrencyGlyph({super.key});

  @override
  String get iconId => 'shop.source.currencyCash';

  @override
  AppIcon withStyle(AppIconStyle style) => this;

  @override
  AppIcon forControl(AppIconStyle style) => this;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/images/shop/figma/cash.svg',
    excludeFromSemantics: true,
  );
}
