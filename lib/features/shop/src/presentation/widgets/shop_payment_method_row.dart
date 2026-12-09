import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';
import 'shop_marks.dart';

import 'package:mygame_p2e/shared/tokens/shop_card_tokens.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// The four payment rows: Master Payment Method `19862:43237` (D-422).
enum ShopPaymentMethodKind { points, wallet, bankCard, mobileBill }

class ShopPaymentMethodRow extends StatelessWidget {
  const ShopPaymentMethodRow({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.kind,
    this.icon,
    required this.title,
    required this.selected,
    required this.onSelected,
    this.subtitle,
    this.subtitleEmphasis,
    this.badgeLabel,
    this.badgeTone,
    this.limitLabel,
    this.limitValue,
    this.limitAmount,
    this.limitEmphasis,
  }) : assert(badgeLabel == null || badgeTone != null),
       assert(kind != ShopPaymentMethodKind.mobileBill || limitValue != null);

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final ShopPaymentMethodKind kind;
  final AppIcon? icon;
  final String title;
  final bool selected;
  final VoidCallback onSelected;
  final String? subtitle;
  final String? subtitleEmphasis;
  final String? badgeLabel;
  final ShopMethodBadgeTone? badgeTone;
  final String? limitLabel;
  final double? limitValue;
  final String? limitAmount;

  /// The spent part of [limitAmount], drawn as the Master emphasis number.
  final String? limitEmphasis;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadiusDirectional.all(
      Radius.circular(ShopMetrics.methodRadius),
    );
    final border = selected ? ShopMetrics.methodBorder : 0.0;
    final header = Padding(
      padding: EdgeInsetsDirectional.all(ShopMetrics.padLg - border),
      child: Row(
        children: [
          SizedBox.square(
            dimension: ShopMetrics.iconSlot,
            child: DecoratedBox(
              decoration: shopSurface(
                context,
                radius: ShopMetrics.gapLg,
                high: true,
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.all(
                  (ShopMetrics.iconSlot - ShopMetrics.methodIcon) / 2,
                ),
                child: icon ?? const SizedBox.shrink(),
              ),
            ),
          ),
          SizedBox(width: ShopMetrics.gapXl),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Master Method Title is content-sized (20, or 22 with the
                // badge); D-422.
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: shopText(context, ShopText.title),
                      ),
                    ),
                    if (badgeLabel != null) ...[
                      SizedBox(width: ShopMetrics.gapSm),
                      AppBadge(
                        elementId: '$elementId.badge',
                        label: badgeLabel!,
                        size: BadgeSize.large,
                        appearance: BadgeAppearance.tonal,
                        tone: badgeTone!.badgeTone,
                      ),
                    ],
                  ],
                ),
                if (subtitle != null)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: ShopPaymentMethodTokens.infoRow,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _subtitle(context),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox.square(
            dimension: ShopMetrics.iconSlot,
            child: Center(
              child: AppRadioMark(
                elementId: '$elementId.mark',
                selected: selected,
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : ShopMotion.duration(ShopMetrics.transitionMs),
              ),
            ),
          ),
        ],
      ),
    );
    final inner = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        header,
        if (kind == ShopPaymentMethodKind.mobileBill)
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: ShopRoles.outlineVariant.resolve(context),
                  width: ShopMetrics.strokeSelected,
                ),
              ),
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                ShopMetrics.padXl - border,
                ShopMetrics.padXl,
                ShopMetrics.padXl - border,
                ShopMetrics.padXl - border,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: ShopMetrics.gapXs,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: ShopMetrics.methodLimitRowHeight,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          runSpacing: ShopMetrics.gapSm,
                          children: [
                            if (limitLabel != null)
                              Text(
                                limitLabel!,
                                style: ShopText.summaryLabel.copyWith(
                                  color: ShopRoles.onSurfaceMuted.resolve(
                                    context,
                                  ),
                                ),
                              ),
                            if (limitAmount != null) _limitAmount(context),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: ShopMetrics.gapMd),
                  ClipRRect(
                    borderRadius: BorderRadiusDirectional.all(
                      Radius.circular(ShopMetrics.track / 2),
                    ),
                    child: SizedBox(
                      height: ShopMetrics.track,
                      width: double.infinity,
                      child: ColoredBox(
                        // Master track: Surface Container/Highest (D-422).
                        color: ShopRoles.surfaceHighest.resolve(context),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: FractionallySizedBox(
                            widthFactor: limitValue!.clamp(0, 1),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: shopLinearGradient(
                                  context,
                                  ShopGradient.limit,
                                ),
                              ),
                              child: const SizedBox.expand(),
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
      ],
    );
    return ShopFrame(
      elementId: elementId,
      runtimeLocator: runtimeLocator,
      componentId: 'shop.payment-method',
      rawSetName: 'Payment Method',
      rawVariantName: kind.name,
      variantId: '106:48433',
      variants: {'kind': kind.name, 'selected': selected.toString()},
      declared: {'title': title},
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: ShopMetrics.blockWidth,
          minHeight: ShopMetrics.methodMinHeight,
        ),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onSelected,
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : ShopMotion.duration(ShopMetrics.transitionMs),
            curve: FieldMotion.curve,
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: selected
                  ? shopLinearGradient(context, ShopGradient.selection)
                  : null,
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.all(
                selected ? ShopMetrics.methodBorder : 0,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: ShopRoles.surface.resolve(context),
                  borderRadius: radius,
                ),
                child: inner,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _limitAmount(BuildContext context) {
    final text = limitAmount!;
    final emphasis = limitEmphasis;
    final index = emphasis == null ? -1 : text.indexOf(emphasis);
    final rest = shopText(context, ShopText.bodyRegular, muted: true);
    if (index < 0) return Text(text, style: rest);
    return Text.rich(
      TextSpan(
        style: rest,
        children: [
          TextSpan(text: text.substring(0, index)),
          TextSpan(
            text: emphasis,
            style: shopText(context, ShopText.numberMedium),
          ),
          TextSpan(text: text.substring(index + emphasis!.length)),
        ],
      ),
    );
  }

  Widget _subtitle(BuildContext context) {
    final text = subtitle!;
    final emphasis = subtitleEmphasis;
    final index = emphasis == null ? -1 : text.indexOf(emphasis);
    final style = ShopText.body.copyWith(
      color: ShopRoles.variant.resolve(context),
    );
    if (index < 0) return Text(text, style: style);
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: text.substring(0, index)),
          TextSpan(
            text: emphasis,
            style: shopText(context, ShopText.numberMedium),
          ),
          TextSpan(
            text: text.substring(index + emphasis!.length),
            style: shopText(context, ShopText.bodyRegular, muted: true),
          ),
        ],
      ),
    );
  }
}
