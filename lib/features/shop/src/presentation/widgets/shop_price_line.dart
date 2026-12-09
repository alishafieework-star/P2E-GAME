import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// How a shop price is read. Not a public widget (D-163).
enum ShopPriceArrangement { points, stacked, alternative, reduced }

/// Points, an optional cash amount, and the wireframe "or" or struck-through line.
class ShopPriceLine extends StatelessWidget {
  const ShopPriceLine({
    super.key,
    required this.arrangement,
    required this.pointsAmount,
    required this.pointsUnit,
    this.cashAmount,
    this.cashUnit,
    this.alternativeLabel,
    this.previousPoints,
    this.icon,
    this.separator,
  }) : assert(
         arrangement != ShopPriceArrangement.stacked || cashAmount != null,
       ),
       assert(
         arrangement != ShopPriceArrangement.alternative ||
             (cashAmount != null && alternativeLabel != null),
       ),
       assert(
         arrangement != ShopPriceArrangement.reduced || previousPoints != null,
       );

  final ShopPriceArrangement arrangement;
  final String pointsAmount;
  final String pointsUnit;
  final String? cashAmount;
  final String? cashUnit;
  final String? alternativeLabel;
  final String? previousPoints;
  final AppIcon? icon;
  final String? separator;

  @override
  Widget build(BuildContext context) {
    final points = _amount(context, pointsAmount, pointsUnit);
    return switch (arrangement) {
      ShopPriceArrangement.points => points,
      ShopPriceArrangement.stacked => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          points,
          SizedBox(height: ShopMetrics.gapXs),
          _amount(context, cashAmount!, cashUnit, muted: true),
        ],
      ),
      ShopPriceArrangement.alternative => Wrap(
        spacing: ShopMetrics.gapSm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          points,
          Text(
            alternativeLabel!,
            style: shopText(context, ShopText.caption, muted: true),
          ),
          _amount(context, cashAmount!, cashUnit, muted: true),
        ],
      ),
      ShopPriceArrangement.reduced => Wrap(
        spacing: ShopMetrics.gapSm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (icon != null)
            SizedBox.square(
              dimension: ShopMetrics.gapXl + ShopMetrics.gapXs,
              child: icon,
            ),
          Text(
            previousPoints!,
            style: shopText(
              context,
              ShopText.caption,
              muted: true,
            ).copyWith(decoration: TextDecoration.lineThrough),
          ),
          if (separator != null)
            Text(
              separator!,
              style: shopText(context, ShopText.caption, muted: true),
            ),
          points,
        ],
      ),
    };
  }

  Widget _amount(
    BuildContext context,
    String amount,
    String? unit, {
    bool muted = false,
  }) {
    return Text.rich(
      TextSpan(
        text: amount,
        style: shopText(context, ShopText.body, muted: muted),
        children: [
          if (unit != null)
            TextSpan(
              text: ' $unit',
              style: shopText(context, ShopText.caption, muted: true),
            ),
        ],
      ),
    );
  }
}
