import 'shop_sheet.dart';

import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Words for the Internet pack confirmation. The screen owns localization.
class ShopRedeemCopy {
  const ShopRedeemCopy({
    required this.title,
    required this.packValueLabel,
    required this.packValue,
    required this.durationLabel,
    required this.duration,
    required this.totalLabel,
    required this.total,
    required this.cancel,
    required this.redeem,
  });

  final String title;
  final String packValueLabel;
  final String packValue;
  final String durationLabel;
  final String duration;
  final String totalLabel;
  final String total;
  final String cancel;
  final String redeem;
}

/// Confirm one Internet pack. Frame `106:29948` is this sheet, not a route.
class ShopRedeemSheet extends StatefulWidget {
  const ShopRedeemSheet({
    super.key,
    required this.copy,
    this.onRedeem,
    this.requestError,
  });

  final ShopRedeemCopy copy;
  final Future<bool> Function()? onRedeem;
  final String? requestError;

  static Future<bool> show(
    BuildContext context, {
    required ShopRedeemCopy copy,
    Future<bool> Function()? onRedeem,
    String? requestError,
  }) async {
    final accepted = await ShopSheet.show<bool>(
      context,
      elementId: 'shop.redeem',
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          ShopMetrics.padSheet,
          ShopMetrics.padSheet,
          ShopMetrics.padSheet,
          ShopMetrics.padSheet,
        ),
        child: ShopRedeemSheet(
          copy: copy,
          onRedeem: onRedeem,
          requestError: requestError,
        ),
      ),
    );
    return accepted ?? false;
  }

  @override
  State<ShopRedeemSheet> createState() => _ShopRedeemSheetState();
}

class _ShopRedeemSheetState extends State<ShopRedeemSheet> {
  var _busy = false;
  var _failed = false;
  ShopRedeemCopy get copy => widget.copy;

  Future<void> _redeem() async {
    if (_busy) return;
    if (widget.onRedeem == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _busy = true;
      _failed = false;
    });
    var accepted = false;
    try {
      accepted = await widget.onRedeem!();
    } on Object {
      accepted = false;
    }
    if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
    if (accepted) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ShopFrame(
      elementId: 'shop.redeem',
      componentId: 'shop.redeem',
      rawSetName: 'Shop Page - MCI Packages - Category',
      rawVariantName: 'Redeem',
      variantId: '106:29948',
      variants: const {'sheet': 'redeem'},
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox.square(dimension: ShopMetrics.iconSlot),
              SizedBox(width: ShopMetrics.gapMd),
              Expanded(
                child: Text(
                  copy.title,
                  style: shopText(context, ShopText.title),
                ),
              ),
            ],
          ),
          SizedBox(height: ShopMetrics.gapXl),
          DecoratedBox(
            decoration: shopSurface(context, radius: ShopMetrics.txRadius),
            child: Padding(
              padding: EdgeInsetsDirectional.all(ShopMetrics.padXl),
              child: Column(
                children: [
                  _pair(context, copy.packValueLabel, copy.packValue),
                  SizedBox(height: ShopMetrics.gapMd),
                  _pair(context, copy.durationLabel, copy.duration),
                  SizedBox(height: ShopMetrics.gapMd),
                  const AppDivider(elementId: 'shop.redeem.divider'),
                  SizedBox(height: ShopMetrics.gapMd),
                  _pair(context, copy.totalLabel, copy.total),
                ],
              ),
            ),
          ),
          SizedBox(height: ShopMetrics.padSheet),
          ShopSizeTransition(
            child: _failed && widget.requestError != null
                ? Semantics(
                    liveRegion: true,
                    child: Text(
                      widget.requestError!,
                      style: shopText(context, ShopText.body),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          Row(
            children: [
              AppButton(
                key: const ValueKey('shop.redeem.cancel'),
                elementId: 'shop.redeem.cancel',
                label: copy.cancel,
                onPressed: () => Navigator.of(context).pop(false),
                family: AppButtonFamily.hug,
                tone: AppButtonTone.quiet,
              ),
              SizedBox(width: ShopMetrics.gapXl),
              Expanded(
                child: AppButton(
                  key: const ValueKey('shop.redeem.confirm'),
                  elementId: 'shop.redeem.confirm',
                  label: copy.redeem,
                  loading: _busy,
                  loadingSemanticsLabel: copy.redeem,
                  onPressed: _busy ? null : _redeem,
                  family: AppButtonFamily.fill,
                  backgroundColor: ShopPaints.plusHeroStart.resolve(context),
                  foregroundColor: ShopRoles.emphasis.resolve(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pair(BuildContext context, String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: shopText(context, ShopText.caption, muted: true),
          ),
        ),
        Text(value, style: shopText(context, ShopText.body)),
      ],
    );
  }
}
