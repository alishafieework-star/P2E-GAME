import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

import 'price_tag.dart';

/// The points reward shown on game art, in every game card (Master Price Tag
/// Points / Small / Glass: `21050:94` EN, `21050:169` FA).
///
/// One owner for the card reward so Home, Games, Profile and event cards stay
/// identical. Presentational (L2): [amount] arrives localized, including its
/// sign. The sign stays on the leading (left) side of the digits in every
/// language, as in English, so the amount is one left-to-right run. Persian
/// shows the amount only: the unit text is not written (owner, D-506).
class GameRewardTag extends StatelessWidget {
  const GameRewardTag({
    super.key,
    required this.elementId,
    required this.amount,
    required this.unit,
    this.runtimeLocator,
  });

  final String elementId, amount, unit;
  final UiRuntimeLocator? runtimeLocator;

  @override
  Widget build(BuildContext context) {
    final persian = AppLocaleProfile.of(context).usesArabicScript;
    return PriceTag(
      elementId: elementId,
      runtimeLocator: runtimeLocator,
      size: PriceTagSize.small,
      style: PriceTagStyle.glass,
      amount: '\u2066$amount\u2069',
      unit: persian ? null : unit,
    );
  }
}
