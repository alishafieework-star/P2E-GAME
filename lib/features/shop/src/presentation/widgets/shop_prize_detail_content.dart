import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_artwork_image.dart';
import 'shop_identity.dart';

import 'package:mygame_p2e/shared/widgets/price_tag_icon.dart';

import 'shop_pack_divider.dart';
import 'shop_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

class ShopPrizeMediaView {
  const ShopPrizeMediaView({this.image, this.video = false});
  final ImageProvider? image;
  final bool video;
}

/// Display-ready contract for source 19177:19693; data and decisions stay outside.
class ShopPrizeDetailContent extends StatelessWidget {
  const ShopPrizeDetailContent({
    super.key,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.rows,
    this.rowUnits = const {},
    required this.priceLabel,
    required this.points,
    required this.pointsUnit,
    required this.cash,
    required this.cashUnit,
    required this.orLabel,
    required this.howLabel,
    required this.instructions,
    required this.media,
    required this.cashActionLabel,
    required this.pointsActionLabel,
    required this.retryLabel,
    this.onCash,
    this.onPoints,
  });
  final String title,
      subtitle,
      priceLabel,
      points,
      pointsUnit,
      cash,
      cashUnit,
      orLabel;
  final String howLabel, cashActionLabel, pointsActionLabel, retryLabel;
  final VoidCallback? onCash, onPoints;
  final ImageProvider? image;
  final List<(String, String)> rows;
  final Map<int, String> rowUnits;
  final List<String> instructions;
  final List<ShopPrizeMediaView> media;

  @override
  Widget build(BuildContext context) => ListView(
    key: const ValueKey('shop.prize.details.scroll'),
    padding: EdgeInsetsDirectional.only(bottom: ShopMetrics.padSm),
    children: [
      Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: ShopMetrics.padSheet,
          vertical: ShopMetrics.padMd,
        ),
        child: ClipRRect(
          borderRadius: BorderRadiusDirectional.all(
            Radius.circular(ShopMetrics.radiusLg),
          ),
          child: ColoredBox(
            color: ShopRoles.surface.resolve(context),
            child: SizedBox(
              height: ShopMetrics.prizeDetailHeroHeight,
              child: image == null
                  ? null
                  : ShopArtworkImage(
                      image: image!,
                      retryLabel: retryLabel,
                      fit: BoxFit.contain,
                    ),
            ),
          ),
        ),
      ),
      Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: ShopMetrics.catalogHeaderInset,
          vertical: ShopMetrics.padMd,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: shopText(context, ShopText.page)),
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: ShopMetrics.mciSubtitleHeight,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  subtitle,
                  style: shopText(
                    context,
                    ShopText.catalogSubtitle,
                    muted: true,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          ShopMetrics.padSheet,
          0,
          ShopMetrics.padSheet,
          ShopMetrics.padMd,
        ),
        child: DecoratedBox(
          decoration: shopSurface(context, radius: ShopMetrics.radiusLg),
          child: Padding(
            padding: EdgeInsetsDirectional.all(ShopMetrics.padXl),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.all(ShopMetrics.padMd),
                  child: Column(
                    children: [
                      for (var i = 0; i < rows.length; i++) ...[
                        if (i > 0)
                          SizedBox(height: ShopMetrics.prizeDetailRowGap),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                rows[i].$1,
                                style:
                                    shopText(
                                      context,
                                      ShopText.prizeDetailCaption,
                                    ).copyWith(
                                      color: ShopRoles.onSurfaceMuted.resolve(
                                        context,
                                      ),
                                    ),
                              ),
                            ),
                            SizedBox(width: ShopMetrics.gapLg),
                            Flexible(
                              flex: 3,
                              child: Padding(
                                padding: EdgeInsetsDirectional.only(
                                  end: ShopMetrics.gapXs,
                                ),
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(text: rows[i].$2),
                                      if (rowUnits[i] case final unit?)
                                        TextSpan(
                                          text: ' $unit',
                                          style: shopText(
                                            context,
                                            ShopText.body,
                                            muted: true,
                                          ),
                                        ),
                                    ],
                                  ),
                                  textAlign: TextAlign.end,
                                  style: shopText(
                                    context,
                                    ShopText.numberMedium,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: ShopMetrics.gapXl),
                const ShopPackDivider(details: true),
                SizedBox(height: ShopMetrics.gapXl),
                Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: ShopMetrics.padMd,
                  ),
                  child: _prices(context),
                ),
              ],
            ),
          ),
        ),
      ),
      if (instructions.isNotEmpty)
        Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: ShopMetrics.padSheet,
            vertical: ShopMetrics.padMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: ShopMetrics.padMd,
                ),
                child: Text(
                  howLabel,
                  style: shopText(context, ShopText.bodyStrong),
                ),
              ),
              SizedBox(height: ShopMetrics.gapXl),
              DecoratedBox(
                decoration: shopSurface(context, radius: ShopMetrics.radiusLg),
                child: Column(
                  children: [
                    for (var i = 0; i < instructions.length; i++)
                      Container(
                        padding: EdgeInsetsDirectional.all(ShopMetrics.padXl),
                        decoration: BoxDecoration(
                          border: i == instructions.length - 1
                              ? null
                              : Border(
                                  bottom: BorderSide(
                                    color: ShopRoles.outlineVariant.resolve(
                                      context,
                                    ),
                                    width: ShopMetrics.strokeSelected,
                                  ),
                                ),
                        ),
                        child: Row(
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: ShopRoles.purplePlate.resolve(context),
                                borderRadius: BorderRadiusDirectional.all(
                                  Radius.circular(ShopMetrics.gapLg),
                                ),
                              ),
                              child: SizedBox.square(
                                dimension: ShopMetrics.prizeDetailIconPlate,
                                child: Center(
                                  child: SizedBox.square(
                                    dimension: ShopMetrics.mark,
                                    child: SourceShopIcon(switch (i) {
                                      0 => ShopSourceArtwork.prizeIdentity,
                                      1 => ShopSourceArtwork.prizeAddress,
                                      _ => ShopSourceArtwork.prizeInventory,
                                    }),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: ShopMetrics.padSheet),
                            Expanded(
                              child: Text(
                                instructions[i],
                                style: shopText(context, ShopText.title),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      if (media.isNotEmpty)
        Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: ShopMetrics.padSheet,
            vertical: ShopMetrics.padMd,
          ),
          child: ShopPrizeMediaSlider(items: media, retryLabel: retryLabel),
        ),
      Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          ShopMetrics.padSheet,
          ShopMetrics.padSheet,
          ShopMetrics.padSheet,
          ShopMetrics.gapXs,
        ),
        child: Row(
          children: [
            AppButton(
              elementId: 'shop.prize.buy-cash',
              label: cashActionLabel,
              onPressed: onCash,
              family: AppButtonFamily.hug,
              tone: AppButtonTone.quiet,
            ),
            SizedBox(width: ShopMetrics.gapXl),
            Expanded(
              child: AppButton(
                elementId: 'shop.prize.buy-points',
                label: pointsActionLabel,
                onPressed: onPoints,
                family: AppButtonFamily.fill,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _prices(BuildContext context) {
    final label = Text(
      priceLabel,
      style: ShopText.prizeDetailCaption.copyWith(
        color: ShopRoles.onSurfaceMuted.resolve(context),
      ),
    );
    final prices = Wrap(
      spacing: ShopMetrics.gapSm,
      runSpacing: ShopMetrics.gapXs,
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _price(context, PriceTagIconType.points, points, pointsUnit),
        Text(
          orLabel,
          style: ShopText.bodyRegular.copyWith(
            color: ShopRoles.onSurfaceMuted.resolve(context),
          ),
        ),
        _price(context, PriceTagIconType.rial, cash, cashUnit),
      ],
    );
    if (MediaQuery.textScalerOf(context).scale(ShopText.body.fontSize!) >
        ShopText.body.fontSize!) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          label,
          SizedBox(height: ShopMetrics.gapXs),
          prices,
        ],
      );
    }
    return Row(
      children: [
        label,
        SizedBox(width: ShopMetrics.gapSm),
        Expanded(child: prices),
      ],
    );
  }

  Widget _price(
    BuildContext context,
    PriceTagIconType currency,
    String amount,
    String unit,
  ) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox.square(
        dimension: ShopMetrics.prizePriceIcon,
        child: PriceTagIcon(currency),
      ),
      SizedBox(width: ShopMetrics.gapXs),
      Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: amount,
              style: shopText(context, ShopText.numberMedium),
            ),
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

class ShopPrizeMediaSlider extends StatefulWidget {
  const ShopPrizeMediaSlider({
    super.key,
    required this.items,
    required this.retryLabel,
  });
  final List<ShopPrizeMediaView> items;
  final String retryLabel;
  @override
  State<ShopPrizeMediaSlider> createState() => _PrizeMediaState();
}

class _PrizeMediaState extends State<ShopPrizeMediaSlider> {
  int index = 0;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: ShopMetrics.prizeVideoHeight,
        child: AppShelf(
          elementId: 'shop.prize.media',
          layout: AppShelfLayout.paged,
          pageIndex: index.clamp(0, widget.items.length - 1),
          onPageChanged: (i) => setState(() => index = i),
          children: [
            for (final item in widget.items)
              ClipRRect(
                borderRadius: BorderRadiusDirectional.all(
                  Radius.circular(ShopMetrics.prizeVideoRadius),
                ),
                child: ColoredBox(
                  color: ShopRoles.surface.resolve(context),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (item.image != null)
                        ShopArtworkImage(
                          image: item.image!,
                          retryLabel: widget.retryLabel,
                          fit: BoxFit.contain,
                        ),
                      if (item.video)
                        Center(
                          child: SizedBox.square(
                            dimension: ShopMetrics.prizeVideoPlaySize,
                            child: const SourceShopIcon(
                              ShopSourceArtwork.prizeVideoPlay,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      if (widget.items.length > 1) ...[
        SizedBox(height: ShopMetrics.gapMd),
        AppPageIndicator(
          elementId: 'shop.prize.media.pages',
          count: widget.items.length,
          index: index.clamp(0, widget.items.length - 1),
        ),
      ],
    ],
  );
}
