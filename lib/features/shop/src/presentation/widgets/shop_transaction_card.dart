import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';
import 'shop_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/shop_card_tokens.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// History row: Master Transaction Card `18994:23130` (D-423). One price row
/// and one status give the 370×68 Master frame.
enum ShopTransactionStatus { success, failed }

class ShopTransactionCard extends StatelessWidget {
  const ShopTransactionCard({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    this.icon,
    this.coinArtwork = false,
    required this.title,
    required this.subtitle,
    required this.amount,
    this.amountUnit,
    this.titleEmphasis,
    this.amountIcon = const AssetAppIcon(AppIconId.crown, decorative: true),
    this.status,
    this.statusLabel,
    this.onPressed,
  }) : assert(
         status == null || (statusLabel != null && statusLabel.length > 0),
       );

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final AppIcon? icon;
  final bool coinArtwork;
  final String title;
  final String subtitle;
  final String amount;
  final String? amountUnit, titleEmphasis;

  /// Null for a cash price: the Master Cash Price row has no icon (D-423).
  final AppIcon? amountIcon;
  final ShopTransactionStatus? status;
  final String? statusLabel;
  final VoidCallback? onPressed;

  /// Master Payment Status: the L1 Large Badge (ADR-DS-07), success or error
  /// tone (D-421) with the supplied status artwork.
  Widget _status() {
    final success = status == ShopTransactionStatus.success;
    return AppBadge(
      elementId: '$elementId.status',
      label: statusLabel!,
      size: BadgeSize.large,
      appearance: BadgeAppearance.tonal,
      tone: success ? BadgeTone.success : BadgeTone.error,
      iconMode: BadgeIconMode.fill,
      icon: SourceShopIcon(
        success
            ? ShopSourceArtwork.statusSuccess
            : ShopSourceArtwork.statusFailure,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final emphasis = titleEmphasis;
    final split = emphasis == null ? -1 : title.indexOf(emphasis);
    final richTitle = split < 0
        ? Text(title, style: shopText(context, ShopText.titleMedium))
        : Text.rich(
            TextSpan(
              style: shopText(context, ShopText.titleMedium),
              children: [
                TextSpan(
                  text: title.substring(0, split),
                  style: ShopText.titleMedium.copyWith(
                    color: ShopRoles.onSurface.resolve(context),
                  ),
                ),
                TextSpan(
                  text: emphasis,
                  style: ShopText.packNumber.copyWith(
                    color: ShopRoles.emphasis.resolve(context),
                  ),
                ),
                TextSpan(text: title.substring(split + emphasis!.length)),
              ],
            ),
          );
    final scale =
        MediaQuery.textScalerOf(context).scale(ShopText.body.fontSize!) /
        ShopText.body.fontSize!;
    final rowHeight =
        ShopMetrics.transactionMinHeight +
        (scale - 1).clamp(0.0, 1.0) * ShopMetrics.iconSlot;
    final row = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: ShopMetrics.blockWidth,
        minHeight: rowHeight,
      ),
      child: ClipRRect(
        borderRadius: BorderRadiusDirectional.all(
          Radius.circular(ShopMetrics.txRadius),
        ),
        child: DecoratedBox(
          decoration: shopSurface(context, radius: ShopMetrics.txRadius),
          child: CustomPaint(
            foregroundPainter: _TransactionNotches(
              ShopRoles.canvas.resolve(context),
              Directionality.of(context),
            ),
            child: Stack(
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.all(ShopMetrics.padMd),
                  child: Row(
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: coinArtwork
                              ? ShopPaints.coinPlate.resolve(context)
                              : ShopRoles.surfaceHigh.resolve(context),
                          borderRadius: BorderRadiusDirectional.all(
                            Radius.circular(ShopMetrics.radiusSm),
                          ),
                        ),
                        child: SizedBox.square(
                          dimension: ShopMetrics.transactionIcon,
                          child: Padding(
                            padding: EdgeInsetsDirectional.all(
                              coinArtwork
                                  ? ShopMetrics.gapXs
                                  : ShopMetrics.padSheet,
                            ),
                            child: icon,
                          ),
                        ),
                      ),
                      SizedBox(width: ShopMetrics.transactionGap),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: ShopMetrics.transactionTitleRow,
                              ),
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                heightFactor: 1,
                                child: richTitle,
                              ),
                            ),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight:
                                    ShopMetrics.transactionDescriptionRow,
                              ),
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                heightFactor: 1,
                                child: Text(
                                  subtitle,
                                  style: ShopText.bodyRegular.copyWith(
                                    color: ShopRoles.variant.resolve(context),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: ShopMetrics.transactionGap * 2),
                      SizedBox(
                        width: ShopMetrics.transactionStatusWidth,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: ShopMetrics.transactionPriceRow,
                              ),
                              child: Center(
                                heightFactor: 1,
                                child: Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: ShopMetrics.gapXs,
                                  children: [
                                    if (amountIcon != null)
                                      SizedBox.square(
                                        dimension:
                                            ShopTransactionTokens.priceIcon,
                                        child: amountIcon,
                                      ),
                                    Text.rich(
                                      TextSpan(
                                        style: shopText(
                                          context,
                                          ShopText.numberMedium,
                                        ),
                                        children: [
                                          TextSpan(text: amount),
                                          if (amountUnit != null)
                                            TextSpan(
                                              text: ' $amountUnit',
                                              style: ShopText.bodyRegular
                                                  .copyWith(
                                                    color: ShopRoles.onSurface
                                                        .resolve(context),
                                                  ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (status != null && statusLabel != null)
                              Padding(
                                padding: EdgeInsetsDirectional.only(
                                  top: ShopMetrics.gapXs,
                                ),
                                child: _status(),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                PositionedDirectional(
                  top: ShopMetrics.transactionDividerInset,
                  bottom: ShopMetrics.transactionDividerInset,
                  end:
                      ShopMetrics.padMd +
                      ShopMetrics.transactionStatusWidth +
                      ShopMetrics.transactionGap -
                      ShopMetrics.transactionDividerStroke / 2,
                  width: ShopMetrics.transactionDividerStroke,
                  child: SvgPicture.asset(
                    'assets/images/shop/figma/transaction_divider.svg',
                    fit: BoxFit.fill,
                    excludeFromSemantics: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return ShopFrame(
      elementId: elementId,
      runtimeLocator: runtimeLocator,
      componentId: 'shop.transaction-card',
      rawSetName: 'Transaction Card',
      rawVariantName: 'history',
      variantId: '106:25374',
      variants: {'status': status?.name ?? 'none'},
      declared: {'title': title, 'amount': amount},
      child: onPressed == null
          ? row
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onPressed,
              child: row,
            ),
    );
  }
}

class _TransactionNotches extends CustomPainter {
  const _TransactionNotches(this.hole, this._direction);
  final Color hole;
  @override
  void paint(Canvas canvas, Size size) {
    final direction = _direction;
    // PHYSICAL: caller's text direction is injected into the painter below.
    final x = direction == TextDirection.rtl
        ? ShopMetrics.padMd +
              ShopMetrics.transactionStatusWidth +
              ShopMetrics.transactionGap
        : size.width -
              ShopMetrics.padMd -
              ShopMetrics.transactionStatusWidth -
              ShopMetrics.transactionGap;
    final paint = Paint()..color = hole;
    canvas.drawCircle(Offset(x, 0), ShopMetrics.transactionCut / 2, paint);
    canvas.drawCircle(
      Offset(x, size.height),
      ShopMetrics.transactionCut / 2,
      paint,
    );
  }

  final TextDirection _direction;
  @override
  bool shouldRepaint(_TransactionNotches oldDelegate) =>
      oldDelegate.hole != hole || oldDelegate._direction != _direction;
}
