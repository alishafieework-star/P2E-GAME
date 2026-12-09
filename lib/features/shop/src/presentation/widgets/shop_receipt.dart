import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';

import 'package:mygame_p2e/shared/widgets/price_tag_icon.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// One labeled line inside a receipt. Display-ready on both sides.
class ShopReceiptLine {
  const ShopReceiptLine({
    required this.label,
    required this.value,
    this.icon,
    this.emphasis,
    this.reward = false,
  });

  final String label;
  final String value;
  final AppIcon? icon;
  final String? emphasis;
  final bool reward;
}

/// Checkout receipt. The inner frame stays here and is not the history card.
class ShopReceipt extends StatelessWidget {
  const ShopReceipt({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.icon,
    required this.title,
    required this.lines,
    required this.totalLabel,
    required this.pointsAmount,
    required this.pointsUnit,
    required this.cashAmount,
    required this.cashUnit,
    required this.alternativeLabel,
    this.pointsIcon = const PriceTagIcon(PriceTagIconType.points),
    this.cashIcon = const PriceTagIcon(PriceTagIconType.rial),
  });

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final AppIcon icon;
  final String title;
  final List<ShopReceiptLine> lines;
  final String totalLabel;
  final String pointsAmount;
  final String pointsUnit;
  final String cashAmount;
  final String cashUnit;
  final String alternativeLabel;
  final AppIcon pointsIcon;
  final AppIcon cashIcon;

  @override
  Widget build(BuildContext context) {
    return ShopFrame(
      elementId: elementId,
      runtimeLocator: runtimeLocator,
      componentId: 'shop.receipt',
      rawSetName: 'Receipt',
      rawVariantName: 'checkout',
      variantId: '106:48355',
      variants: {'lines': lines.length.toString()},
      declared: {'title': title},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: ShopMetrics.summaryHeader,
            child: Row(
              children: [
                DecoratedBox(
                  decoration: shopSurface(
                    context,
                    radius: ShopMetrics.radiusSm,
                  ),
                  child: SizedBox.square(
                    dimension: ShopMetrics.iconSlot,
                    child: Padding(
                      padding: EdgeInsetsDirectional.all(ShopMetrics.gapXs),
                      child: icon,
                    ),
                  ),
                ),
                SizedBox(width: ShopMetrics.gapLg),
                Expanded(
                  child: Text(
                    title,
                    style: shopText(context, ShopText.productTitle),
                  ),
                ),
              ],
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: ShopMetrics.blockWidth,
              minHeight: ShopMetrics.summaryCardHeight,
            ),
            child: DecoratedBox(
              decoration: shopSurface(context, radius: ShopMetrics.radiusLg),
              child: Padding(
                padding: EdgeInsetsDirectional.all(ShopMetrics.summaryOuterPad),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsetsDirectional.all(
                        ShopMetrics.summaryInfoPad,
                      ),
                      child: Column(
                        children: [
                          for (final (index, line) in lines.indexed) ...[
                            if (index > 0)
                              SizedBox(height: ShopMetrics.summaryInfoGap),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    line.label,
                                    style: ShopText.summaryLabel.copyWith(
                                      color: ShopRoles.onSurfaceMuted.resolve(
                                        context,
                                      ),
                                    ),
                                  ),
                                ),
                                Flexible(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (line.icon != null) ...[
                                        SizedBox.square(
                                          dimension: ShopMetrics.notch,
                                          child: line.icon,
                                        ),
                                        SizedBox(width: ShopMetrics.gapXs),
                                      ],
                                      Flexible(
                                        child: _SummaryValue(line: line),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: ShopMetrics.gapXl),
                    LayoutBuilder(
                      builder: (context, constraints) => SizedBox(
                        height: 0,
                        child: OverflowBox(
                          minWidth:
                              constraints.maxWidth +
                              ShopMetrics.summaryOuterPad * 2,
                          maxWidth:
                              constraints.maxWidth +
                              ShopMetrics.summaryOuterPad * 2,
                          minHeight: ShopMetrics.notch,
                          maxHeight: ShopMetrics.notch,
                          child: CustomPaint(
                            size: Size(double.infinity, ShopMetrics.notch),
                            painter: _SummaryDivider(
                              ShopRoles.outline.resolve(context),
                              ShopRoles.canvas.resolve(context),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: ShopMetrics.gapXl),
                    Padding(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: ShopMetrics.summaryInfoPad,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: ShopMetrics.mark,
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          child: Align(
                            heightFactor: 1,
                            alignment: AlignmentDirectional.centerStart,
                            child: SizedBox(
                              width: double.infinity,
                              child: Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                runSpacing: ShopMetrics.gapMd,
                                children: [
                                  Text(
                                    totalLabel,
                                    style: ShopText.summaryLabel.copyWith(
                                      color: ShopRoles.onSurfaceMuted.resolve(
                                        context,
                                      ),
                                    ),
                                  ),
                                  Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: ShopMetrics.gapSm,
                                    runSpacing: ShopMetrics.gapSm,
                                    children: [
                                      _Total(
                                        icon: pointsIcon,
                                        amount: pointsAmount,
                                        unit: pointsUnit,
                                      ),
                                      Text(
                                        alternativeLabel,
                                        style: ShopText.bodyRegular.copyWith(
                                          color: ShopRoles.onSurfaceMuted
                                              .resolve(context),
                                        ),
                                      ),
                                      _Total(
                                        icon: cashIcon,
                                        amount: cashAmount,
                                        unit: cashUnit,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({required this.line});
  final ShopReceiptLine line;
  @override
  Widget build(BuildContext context) {
    final emphasis = line.emphasis;
    final index = emphasis == null ? -1 : line.value.indexOf(emphasis);
    final value = Text.rich(
      TextSpan(
        style: shopText(
          context,
          line.reward ? ShopText.summaryLabel : ShopText.body,
        ),
        children: index < 0
            ? [TextSpan(text: line.value)]
            : [
                TextSpan(text: line.value.substring(0, index)),
                TextSpan(
                  text: emphasis,
                  style:
                      (line.reward
                              ? ShopText.summaryLabel
                              : ShopText.numberMedium)
                          .copyWith(fontWeight: FontWeight.w600),
                ),
                TextSpan(
                  text: line.value.substring(index + emphasis!.length),
                  style: TextStyle(color: ShopRoles.onSurface.resolve(context)),
                ),
              ],
      ),
    );
    if (!line.reward) {
      return Padding(
        padding: EdgeInsetsDirectional.symmetric(horizontal: ShopMetrics.gapXs),
        child: value,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ShopRoles.surfaceHighest.resolve(context),
        borderRadius: BorderRadiusDirectional.all(
          Radius.circular(ShopMetrics.radiusSm),
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(horizontal: ShopMetrics.gapXs),
        child: value,
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.icon, required this.amount, required this.unit});

  final AppIcon icon;
  final String amount;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: ShopMetrics.gapXl + ShopMetrics.gapXs,
          child: icon,
        ),
        SizedBox(width: ShopMetrics.gapXs),
        Text.rich(
          TextSpan(
            text: amount,
            style: shopText(context, ShopText.numberMedium),
            children: [
              TextSpan(
                text: ' $unit',
                style: shopText(context, ShopText.bodyRegular, muted: true),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryDivider extends CustomPainter {
  const _SummaryDivider(this.line, this.hole);
  final Color line, hole;
  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final pen = Paint()
      ..color = line
      ..strokeWidth = ShopMetrics.summaryDividerStroke;
    for (
      var x = ShopMetrics.summaryDividerInset;
      x < size.width - ShopMetrics.summaryDividerInset;
      x += ShopMetrics.summaryDividerDash + ShopMetrics.gapXs
    ) {
      canvas.drawLine(
        Offset(x, y),
        Offset(
          math.min(
            x + ShopMetrics.summaryDividerDash,
            size.width - ShopMetrics.summaryDividerInset,
          ),
          y,
        ),
        pen,
      );
    }
    pen.color = hole;
    canvas.drawCircle(Offset(0, y), ShopMetrics.notch / 2, pen);
    canvas.drawCircle(Offset(size.width, y), ShopMetrics.notch / 2, pen);
  }

  @override
  bool shouldRepaint(_SummaryDivider old) =>
      old.line != line || old.hole != hole;
}
