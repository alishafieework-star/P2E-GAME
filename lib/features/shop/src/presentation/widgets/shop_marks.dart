import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';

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

/// Buy Pack, rewards and trial fills. Text stays white on the measured gradient.
enum ShopGradientButtonSize { standard, compact, medium, sourceSmall }

class ShopGradientButton extends StatelessWidget {
  const ShopGradientButton({
    super.key,
    required this.label,
    required this.gradient,
    this.onPressed,
    this.size = ShopGradientButtonSize.standard,
  });

  final String label;
  final ShopGradient gradient;
  final VoidCallback? onPressed;
  final ShopGradientButtonSize size;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadiusDirectional.all(
      Radius.circular(
        size == ShopGradientButtonSize.standard
            ? ShopMetrics.radiusXl
            : ShopMetrics.gapLg,
      ),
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
          gradient: shopLinearGradient(context, gradient),
          borderRadius: radius,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: switch (size) {
              ShopGradientButtonSize.compact =>
                ShopMetrics.coinCompactCtaHeight,
              ShopGradientButtonSize.medium => ShopMetrics.passCtaHeight,
              ShopGradientButtonSize.sourceSmall =>
                ShopMetrics.physicalConfirmHeight,
              ShopGradientButtonSize.standard => 0,
            },
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: ShopMetrics.padXl,
              vertical: size == ShopGradientButtonSize.standard
                  ? ShopMetrics.padLg
                  : 0,
            ),
            child: Center(
              child: Text(
                label,
                style: shopText(
                  context,
                  size == ShopGradientButtonSize.standard
                      ? ShopText.body
                      : ShopText.bodyStrong,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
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

/// Dashed cut with the two edge notches used by packs and the receipt.
class ShopTicketDivider extends StatelessWidget {
  const ShopTicketDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final notch = ShopMetrics.notch;
    final hole = ShopRoles.canvas.resolve(context);
    final dash = ShopRoles.outline.resolve(context);
    return SizedBox(
      height: notch,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Row(
            children: [
              for (var i = 0; i < 24; i++) ...[
                if (i > 0) SizedBox(width: ShopMetrics.dash),
                Expanded(
                  child: ColoredBox(
                    color: dash,
                    child: SizedBox(height: ShopMetrics.strokeHairline),
                  ),
                ),
              ],
            ],
          ),
          PositionedDirectional(
            start: -notch / 2,
            child: _Hole(color: hole, size: notch),
          ),
          PositionedDirectional(
            end: -notch / 2,
            child: _Hole(color: hole, size: notch),
          ),
        ],
      ),
    );
  }
}

class _Hole extends StatelessWidget {
  const _Hole({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: SizedBox.square(dimension: size),
    );
  }
}

/// The 24px mark at the end of a payment row.
class ShopSelectionMark extends StatelessWidget {
  const ShopSelectionMark({super.key, required this.selected});
  final bool selected;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: ShopMetrics.iconSlot,
    child: Center(
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : ShopMotion.duration(ShopMetrics.transitionMs),
        curve: FieldMotion.curve,
        decoration: BoxDecoration(
          borderRadius: BorderRadiusDirectional.all(
            Radius.circular(ShopMetrics.gapLg),
          ),
          border: Border.all(
            color: ShopRoles.outline.resolve(context),
            width: ShopMetrics.chipBorder,
          ),
          color: selected ? ShopRoles.outline.resolve(context) : null,
        ),
        child: SizedBox.square(
          dimension: ShopMetrics.sourceRadio,
          child: AnimatedOpacity(
            opacity: selected ? 1 : 0,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : ShopMotion.duration(ShopMetrics.transitionMs),
            curve: FieldMotion.curve,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: ShopRoles.emphasis.resolve(context),
                  borderRadius: BorderRadiusDirectional.all(
                    Radius.circular(ShopMetrics.gapXs),
                  ),
                ),
                child: SizedBox.square(dimension: ShopMetrics.sourceRadioInner),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

enum ShopMethodBadgeTone { popular, mci }

class ShopMethodBadge extends StatelessWidget {
  const ShopMethodBadge({super.key, required this.label, required this.tone});

  final String label;
  final ShopMethodBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final fill =
        (tone == ShopMethodBadgeTone.mci
                ? ShopPaints.badgeMint
                : ShopPaints.badgeCyan)
            .resolve(context);
    final text = tone == ShopMethodBadgeTone.mci
        ? ShopPaints.badgeMintInk.resolve(context)
        : ShopPaints.badgeCyanInk.resolve(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadiusDirectional.all(
          Radius.circular(ShopMetrics.gapSm),
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(horizontal: ShopMetrics.padSm),
        child: SizedBox(
          height: ShopMetrics.badgeHeight,
          child: Center(
            child: Text(
              label,
              style: ShopText.summaryLabel.copyWith(
                color: text,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
