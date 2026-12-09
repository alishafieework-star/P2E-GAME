import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Measured shop gradients. Stops are unbound paints from the wireframe frames.
enum ShopGradient {
  coin,
  data,
  rewards,
  limit,
  selection,
  prize,
  physicalConfirm,
}

List<Color> shopGradientColors(BuildContext context, ShopGradient gradient) {
  final stops = switch (gradient) {
    ShopGradient.prize => [ShopPaints.plusHeroStart, ShopPaints.plusHeroMiddle],
    ShopGradient.selection => [
      ShopPaints.plusHeroMiddle,
      ShopPaints.plusHeroStart,
      ShopPaints.ctaTeal,
    ],
    ShopGradient.coin => [ShopPaints.plusHeroStart, ShopPaints.ctaTeal],
    ShopGradient.data || ShopGradient.physicalConfirm => [
      ShopPaints.plusHeroStart,
      ShopPaints.plusHeroMiddle,
      ShopPaints.plusHeroEnd,
    ],
    ShopGradient.rewards => [
      ShopPaints.plusHeroMiddle,
      ShopPaints.plusHeroStart,
      ShopPaints.ctaTeal,
    ],
    ShopGradient.limit => [
      ShopPaints.plusHeroMiddle,
      ShopPaints.plusHeroStart,
      ShopPaints.passFillEnd,
    ],
  };
  return [for (final stop in stops) stop.resolve(context)];
}

LinearGradient shopLinearGradient(BuildContext context, ShopGradient gradient) {
  return LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: shopGradientColors(context, gradient),
    stops: switch (gradient) {
      ShopGradient.rewards => [
        ShopMetrics.passCtaStopFirst,
        ShopMetrics.passCtaStopSecond,
        1,
      ],
      ShopGradient.physicalConfirm => [
        0,
        ShopMetrics.physicalConfirmMiddleStop,
        1,
      ],
      _ => null,
    },
  );
}

/// Gray capsule beside a gradient action. Cancel on Buy Coins uses it.
class ShopSurfaceButton extends StatelessWidget {
  const ShopSurfaceButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadiusDirectional.all(
      Radius.circular(ShopMetrics.radiusXl),
    );
    return PressAction(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ShopRoles.surfaceHigh.resolve(context),
          borderRadius: radius,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: ShopMetrics.padXl,
            vertical: ShopMetrics.padLg,
          ),
          child: Center(
            child: Text(label, style: shopText(context, ShopText.body)),
          ),
        ),
      ),
    );
  }
}

/// Payment Method badge tones (Master `19862:43237`), drawn by Tonal [AppBadge] (D-405).
enum ShopMethodBadgeTone {
  // D-422: Master Popular is Palette/Primary on Primary Container.
  popular(BadgeTone.primary),
  mci(BadgeTone.emerald);

  const ShopMethodBadgeTone(this.badgeTone);
  final BadgeTone badgeTone;
}
