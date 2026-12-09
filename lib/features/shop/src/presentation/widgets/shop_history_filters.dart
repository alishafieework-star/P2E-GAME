import 'shop_filter_chip.dart';
import 'shop_source_artwork.dart';

import 'package:flutter/material.dart';

import 'shop_identity.dart';

import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// The History title row and the two dismissible filters (`106:25342`).
class ShopHistoryFilters extends StatelessWidget {
  const ShopHistoryFilters({
    super.key,
    required this.title,
    required this.filterLabel,
    required this.kindLabel,
    required this.timeLabel,
    required this.showKind,
    required this.showTime,
    required this.dismissLabel,
    required this.onDismissKind,
    required this.onDismissTime,
    required this.onFilter,
  });

  final String title;
  final String filterLabel;
  final String kindLabel;
  final String timeLabel;
  final bool showKind;
  final bool showTime;
  final String Function(String label) dismissLabel;
  final VoidCallback onDismissKind;
  final VoidCallback onDismissTime;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: ShopMetrics.historyHeadingHeight,
          ),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: ShopMetrics.padMd,
                  ),
                  child: Text(
                    title,
                    style: ShopText.page.copyWith(
                      color: ShopRoles.emphasis.resolve(context),
                    ),
                  ),
                ),
              ),
              _FilterAction(
                key: const ValueKey('shop.history.filter'),
                label: filterLabel,
                onPressed: onFilter,
              ),
            ],
          ),
        ),
        SizedBox(height: ShopMetrics.gapSm),
        Wrap(
          spacing: ShopMetrics.gapSm,
          runSpacing: ShopMetrics.gapSm,
          children: [
            if (showKind)
              ShopFilterChip(
                elementId: 'shop.history.kind',
                label: kindLabel,
                onPressed: onDismissKind,
                dismissible: true,
                dismissLabel: dismissLabel(kindLabel),
              ),
            if (showTime)
              ShopFilterChip(
                elementId: 'shop.history.time',
                label: timeLabel,
                onPressed: onDismissTime,
                dismissible: true,
                dismissLabel: dismissLabel(timeLabel),
              ),
          ],
        ),
      ],
    );
  }
}

/// D-174: measured Shop instance; the global DS Button geometry is unchanged.
class _FilterAction extends StatelessWidget {
  const _FilterAction({
    super.key,
    required this.label,
    required this.onPressed,
  });
  final String label;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => ShopFrame(
    elementId: 'shop.history.filter',
    componentId: 'shop.history.filter-action',
    rawSetName: 'Small Button - Dark Mode',
    rawVariantName: 'filter',
    variantId: '106:25351',
    variants: const {},
    declared: {'label': label},
    child: PressAction(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: Size(
          ShopMetrics.historyFilterMinWidth,
          ShopMetrics.historyFilterMinHeight,
        ),
        padding: EdgeInsetsDirectional.symmetric(horizontal: ShopMetrics.padLg),
        tapTargetSize: MaterialTapTargetSize.padded,
        backgroundColor: ShopRoles.surface.resolve(context),
        foregroundColor: ShopRoles.emphasis.resolve(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusDirectional.all(
            Radius.circular(ShopMetrics.gapLg),
          ),
        ),
        textStyle: ShopText.bodyStrong,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox.square(
            dimension: ShopMetrics.historyFilterGlyph,
            child: SourceShopIcon(ShopSourceArtwork.filter),
          ),
          SizedBox(width: ShopMetrics.gapXs),
          Flexible(
            child: Text(label, style: shopText(context, ShopText.bodyStrong)),
          ),
        ],
      ),
    ),
  );
}
