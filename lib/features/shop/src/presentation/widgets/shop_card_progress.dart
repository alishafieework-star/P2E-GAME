import 'package:flutter/widgets.dart';

import 'shop_identity.dart';
import 'shop_marks.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Shop Card progress strip: Master MCI Pack `20122:222` and Physical Prize
/// `20122:83` (D-405, D-420). A local strip, not an L1 Progress Bar instance.
class ShopCardProgress extends StatelessWidget {
  const ShopCardProgress({super.key, required this.value, this.label});
  final double value;
  final String? label;
  @override
  Widget build(BuildContext context) => Semantics(
    value: label,
    child: SizedBox(
      height: ShopMetrics.coinCompactCtaHeight,
      child: ClipRRect(
        borderRadius: BorderRadiusDirectional.all(
          Radius.circular(ShopMetrics.gapLg),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: ColoredBox(color: ShopRoles.surfaceHigh.resolve(context)),
            ),
            Positioned.fill(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: FractionallySizedBox(
                  // D-182 / E-129: represent server progress, not sample padding.
                  widthFactor: value.clamp(0, 1),
                  child: Opacity(
                    opacity: ShopMetrics.dataProgressAlpha,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadiusDirectional.all(
                          Radius.circular(ShopMetrics.gapLg),
                        ),
                        gradient: shopLinearGradient(
                          context,
                          ShopGradient.data,
                        ),
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
            if (label != null)
              PositionedDirectional(
                end: ShopMetrics.gapXs,
                top:
                    (ShopMetrics.coinCompactCtaHeight -
                        ShopText.bodyStrong.fontSize! *
                            ShopText.bodyStrong.height! -
                        ShopMetrics.dataProgressLabelPadVertical * 2) /
                    2,
                child: DecoratedBox(
                  // D-419: Master Overlay/Black-50 (20122:222), as the
                  // Token Badge.
                  decoration: BoxDecoration(
                    color: ShopRoles.ink
                        .resolve(context)
                        .withValues(alpha: ShopMetrics.coinRewardAlpha),
                    borderRadius: BorderRadiusDirectional.all(
                      Radius.circular(ShopMetrics.dataProgressLabelRadius),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: ShopMetrics.padSm,
                      vertical: ShopMetrics.dataProgressLabelPadVertical,
                    ),
                    child: Text(
                      label!,
                      style: shopText(context, ShopText.bodyStrong),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
