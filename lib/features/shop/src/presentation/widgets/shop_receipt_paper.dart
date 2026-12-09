import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'shop_receipt_models.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Standalone paper, reused for the printer and full-size PNG export.
/// The cut is outside the body; transparent teeth cannot become white-on-white.
class ShopReceiptPaper extends StatelessWidget {
  const ShopReceiptPaper({super.key, required this.slip, required this.copy});
  final ShopReceiptSlip slip;
  final ShopReceiptCopy copy;

  @override
  Widget build(BuildContext context) {
    final orderId = Directionality.of(context) == TextDirection.rtl
        ? '\u2066${slip.orderId}\u2069'
        : slip.orderId;
    final ink = ShopPaints.paperInk.resolve(context);
    final muted = ShopPaints.paperMuted.resolve(context);
    final line = ShopPaints.paperLine.resolve(context);
    final body = ShopText.slip.copyWith(color: muted);
    final strong = body.copyWith(color: ink, fontWeight: FontWeight.w700);
    final meta = ShopText.slipMeta.copyWith(color: muted);
    final metaStrong = meta.copyWith(color: ink, fontWeight: FontWeight.w700);
    Widget rule() => Padding(
      padding: EdgeInsetsDirectional.symmetric(vertical: ShopMetrics.padSheet),
      child: CustomPaint(
        size: Size(double.infinity, ShopMetrics.strokeSelected),
        painter: _PaperRule(line),
      ),
    );
    Widget row(
      String label,
      String value, {
      bool small = false,
      bool total = false,
      Color? color,
    }) => Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: ShopMetrics.gapMd),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: total
                ? strong
                : small
                ? meta
                : body,
          ),
          SizedBox(width: ShopMetrics.gapMd),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style:
                  (total
                          ? ShopText.slipTotal.copyWith(color: ink)
                          : small
                          ? metaStrong
                          : strong)
                      .copyWith(color: color),
            ),
          ),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(color: ShopRoles.paper.resolve(context)),
          child: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: ShopMetrics.receiptNoiseAlpha,
                    child: Image.asset(
                      'assets/images/shop/paper_noise.png',
                      repeat: ImageRepeat.repeat,
                      alignment: Alignment.topLeft,
                      filterQuality: FilterQuality.none,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  ShopMetrics.padSheet,
                  ShopMetrics.receiptPaperTop,
                  ShopMetrics.padSheet,
                  ShopMetrics.padSheet,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      'assets/images/shop/receipt_logo.svg',
                      width: ShopMetrics.receiptLogoWidth,
                      height: ShopMetrics.receiptLogoHeight,
                      excludeFromSemantics: true,
                    ),
                    rule(),
                    row(
                      copy.title,
                      '${copy.buy} ${slip.emphasis} ${slip.kind}',
                    ),
                    if (slip.bonus.isNotEmpty) row('', slip.bonus),
                    if (slip.duration.isNotEmpty)
                      row(slip.durationLabel, slip.duration),
                    rule(),
                    row(copy.subtotal, slip.subtotal),
                    row(copy.tax, slip.tax),
                    row(copy.total, slip.total, total: true),
                    rule(),
                    row(copy.order, orderId, small: true),
                    if (slip.track != ShopReceiptTrack.historyGoods)
                      row(copy.method, slip.methodValue, small: true),
                    row(copy.date, slip.date, small: true),
                    row(
                      copy.status,
                      slip.status,
                      small: true,
                      color: slip.succeeded
                          ? ink
                          : ShopPaints.plusHeroEnd.resolve(context),
                    ),
                    SizedBox(height: ShopMetrics.padSheet),
                    Text(
                      orderId,
                      style: ShopText.reference.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Image.asset(
          'assets/images/shop/receipt_cut.png',
          height: ShopMetrics.receiptCut,
          fit: BoxFit.fill,
          excludeFromSemantics: true,
        ),
      ],
    );
  }
}

class _PaperRule extends CustomPainter {
  const _PaperRule(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = ShopMetrics.strokeSelected;
    for (var x = 0.0; x < size.width; x += ShopMetrics.gapMd) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(math.min(x + ShopMetrics.dash, size.width), 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_PaperRule oldDelegate) => oldDelegate.color != color;
}
