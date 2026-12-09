import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

class ShopPackDivider extends StatelessWidget {
  const ShopPackDivider({super.key, this.details = false});
  final bool details;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 0,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        PositionedDirectional(
          start: ShopMetrics.prizeDividerInset,
          end: ShopMetrics.prizeDividerInset,
          top: -ShopMetrics.prizeDividerStroke / 2,
          child: SvgPicture.asset(
            details
                ? 'assets/images/shop/figma/prize_detail_divider.svg'
                : 'assets/images/shop/figma/prize_divider.svg',
            height: details
                ? ShopMetrics.prizeDetailDividerStroke
                : ShopMetrics.prizeDividerStroke,
            fit: BoxFit.fill,
          ),
        ),
        for (final end in [false, true])
          PositionedDirectional(
            start: end
                ? null
                : -(details
                      ? ShopMetrics.prizeDetailNotchOffset
                      : ShopMetrics.prizeNotchOffset),
            end: end
                ? -(details
                      ? ShopMetrics.prizeDetailNotchOffset
                      : ShopMetrics.prizeNotchOffset)
                : null,
            top: -(details ? ShopMetrics.notch : ShopMetrics.prizeNotch) / 2,
            child: SizedBox.square(
              dimension: details ? ShopMetrics.notch : ShopMetrics.prizeNotch,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ShopRoles.canvas.resolve(context),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
