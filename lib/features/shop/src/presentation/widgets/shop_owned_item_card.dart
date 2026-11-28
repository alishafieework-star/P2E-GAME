import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:p2e_design_system/design_system.dart';

import 'shop_artwork_image.dart';
import 'shop_identity.dart';
import 'shop_physical_content.dart';

enum ShopOwnedItemTone { onway, active, expiring, expired }

class ShopOwnedItemCard extends StatelessWidget {
  const ShopOwnedItemCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.tone,
    required this.icon,
    this.image,
    this.onPressed,
  });
  final String title, subtitle, status;
  final ShopOwnedItemTone tone;
  final AppIcon icon;
  final ImageProvider? image;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _build(context, constraints.maxWidth),
  );

  Widget _build(BuildContext context, double cardWidth) {
    final ink = switch (tone) {
      ShopOwnedItemTone.onway => ShopPaints.plusHeroStart.resolve(context),
      ShopOwnedItemTone.active => ShopPaints.statusSuccess.resolve(context),
      ShopOwnedItemTone.expiring => ShopPaints.physicalExpiring.resolve(
        context,
      ),
      ShopOwnedItemTone.expired => ShopPaints.plusHeroEnd.resolve(context),
    };
    final badge = Container(
      constraints: BoxConstraints(
        minHeight: ShopMetrics.transactionStatusHeight,
      ),
      decoration: BoxDecoration(
        color: ShopRoles.canvas.resolve(context),
        borderRadius: BorderRadiusDirectional.all(
          Radius.circular(ShopMetrics.gapSm),
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(horizontal: ShopMetrics.gapXs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: ShopMetrics.transactionStatusIcon,
              child: ShopPhysicalIcon(switch (tone) {
                ShopOwnedItemTone.onway => ShopPhysicalArtwork.onway,
                ShopOwnedItemTone.active => ShopPhysicalArtwork.active,
                ShopOwnedItemTone.expiring => ShopPhysicalArtwork.expiring,
                ShopOwnedItemTone.expired => ShopPhysicalArtwork.rejected,
              }),
            ),
            SizedBox(width: ShopMetrics.transactionStatusGap),
            Flexible(
              child: Text(
                status,
                style: ShopText.summaryLabel.copyWith(color: ink),
              ),
            ),
          ],
        ),
      ),
    );
    final thumb = Container(
      width: ShopMetrics.transactionIcon,
      height: ShopMetrics.transactionIcon,
      decoration: shopSurface(
        context,
        radius: ShopMetrics.radiusSm,
        high: true,
      ),
      child: image == null
          ? Padding(
              padding: EdgeInsetsDirectional.all(ShopMetrics.padSheet),
              child: icon,
            )
          : ShopArtworkImage(
              image: ResizeImage.resizeIfNeeded(
                (ShopMetrics.transactionIcon *
                        MediaQuery.devicePixelRatioOf(context))
                    .ceil(),
                (ShopMetrics.transactionIcon *
                        MediaQuery.devicePixelRatioOf(context))
                    .ceil(),
                image!,
              ),
            ),
    );
    final expandedText = MediaQuery.textScalerOf(context).scale(1) > 1;
    final body = ClipRRect(
      borderRadius: BorderRadiusDirectional.all(
        Radius.circular(ShopMetrics.txRadius),
      ),
      child: CustomPaint(
        foregroundPainter: _OwnedItemCut(
          ShopRoles.canvas.resolve(context),
          ShopRoles.outline.resolve(context),
          Directionality.of(context),
          expandedText,
        ),
        child: Container(
          decoration: shopSurface(context, radius: ShopMetrics.txRadius),
          padding: EdgeInsetsDirectional.all(ShopMetrics.padMd),
          constraints: BoxConstraints(
            minHeight: ShopMetrics.transactionMinHeight,
          ),
          child: expandedText
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        thumb,
                        SizedBox(width: ShopMetrics.gapXl),
                        Expanded(
                          child: Text(
                            title,
                            style: shopText(context, ShopText.title),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      subtitle,
                      style: shopText(context, ShopText.body, muted: true),
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: badge,
                    ),
                  ],
                )
              : Row(
                  children: [
                    thumb,
                    SizedBox(width: ShopMetrics.transactionGap),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: ShopMetrics.transactionTitleRow,
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: shopText(context, ShopText.title),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: ShopMetrics.transactionDescriptionRow,
                            child: OverflowBox(
                              minWidth: 0,
                              maxWidth: cardWidth - 2 * ShopMetrics.padMd,
                              fit: OverflowBoxFit.deferToChild,
                              child: Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: ShopText.physicalInventoryDescription
                                    .copyWith(
                                      color: ShopRoles.variant.resolve(context),
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: ShopMetrics.transactionGap),
                    SizedBox(
                      width: ShopMetrics.transactionStatusWidth,
                      child: Center(child: badge),
                    ),
                  ],
                ),
        ),
      ),
    );
    if (onPressed == null) return body;
    return PressAction(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: body,
    );
  }
}

class _OwnedItemCut extends CustomPainter {
  const _OwnedItemCut(this.hole, this.line, this.direction, this.expandedText);
  final Color hole, line;
  final TextDirection direction;
  final bool expandedText;
  @override
  void paint(Canvas canvas, Size size) {
    if (expandedText) return;
    final offset =
        ShopMetrics.padMd +
        ShopMetrics.transactionStatusWidth +
        ShopMetrics.transactionGap;
    // PHYSICAL: map the logical trailing status column to canvas coordinates.
    final x = direction == TextDirection.rtl ? offset : size.width - offset;
    final stroke = Paint()
      ..color = line
      ..strokeWidth = ShopMetrics.transactionDividerStroke;
    for (
      double y = ShopMetrics.padMd;
      y < size.height;
      y += ShopMetrics.gapXl
    ) {
      canvas.drawLine(
        Offset(x, y),
        Offset(x, (y + ShopMetrics.gapSm).clamp(0, size.height)),
        stroke,
      );
    }
    canvas.drawCircle(
      Offset(x, 0),
      ShopMetrics.transactionCut / 2,
      Paint()..color = hole,
    );
    canvas.drawCircle(
      Offset(x, size.height),
      ShopMetrics.transactionCut / 2,
      Paint()..color = hole,
    );
  }

  @override
  bool shouldRepaint(_OwnedItemCut old) =>
      old.hole != hole ||
      old.line != line ||
      old.direction != direction ||
      old.expandedText != expandedText;
}
