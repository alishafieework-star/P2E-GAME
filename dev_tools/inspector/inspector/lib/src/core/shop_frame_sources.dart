import 'package:flutter/painting.dart';
import 'package:p2e_design_system/design_system.dart';

/// Wireframe copy that owns the shop frames. The product keeps the same key
/// on its own identity; this package does not import the product.
const shopWireframeFileKey = 'zfeAauxjuQsZW3ymibOIFi';

/// Resting source geometry for a shop frame that is not a Figma component set.
///
/// Heights that are not generated tokens are the measured contract in
/// `docs/reports/shop-fidelity-audit/feature-component-contracts.md`.
class ShopFrameSource {
  const ShopFrameSource({
    required this.width,
    required this.height,
    this.padding,
    this.radius,
    this.gap,
    this.motion = const {},
    this.colors = const {},
  });

  final double width;
  final double height;
  final EdgeInsetsDirectional? padding;
  final double? radius;
  final double? gap;
  final Map<String, Object?> motion;
  final Map<String, Object?> colors;

  Map<String, Object?> get data => {
    'kind': 'shop-frame',
    'componentSet': 'not a component set',
    'width': width,
    'height': height,
    'gap': gap,
    'radius': radius,
    'typography': const {'glyphEquality': 'not claimed'},
    'colors': {'pixelEquality': 'not claimed', ...colors},
    'motion': motion,
  };
}

/// Documented resting frames. A shop node absent from this map has no
/// recorded source geometry and must stay explicit, not invented.
const shopFrameSources = <String, ShopFrameSource>{
  '106:29868': ShopFrameSource(
    width: ShopMetrics.blockWidth,
    height: 282,
    padding: EdgeInsetsDirectional.all(ShopMetrics.padXl),
    radius: ShopMetrics.radiusXl,
    gap: ShopMetrics.gapXl,
    colors: {
      'gradientStopCyan': ShopMetrics.passStopCyan,
      'gradientStopGreen': ShopMetrics.passStopGreen,
    },
    motion: {
      'fillMs': ShopMetrics.passFillMs,
      'stripeMs': ShopMetrics.passStripeMs,
    },
  ),
  '106:29799': ShopFrameSource(
    width: ShopMetrics.blockWidth,
    height: ShopMetrics.inventoryMinHeight,
    gap: ShopMetrics.gapXl,
  ),
  '106:29813': _category,
  '106:29822': _category,
  '106:29835': _category,
  '106:29847': _category,
  '106:25222': ShopFrameSource(
    width: ShopMetrics.dataCardWidth,
    height: 232,
    padding: EdgeInsetsDirectional.all(ShopMetrics.padLg),
    radius: ShopMetrics.radiusMd,
    gap: ShopMetrics.gapXl,
  ),
  '106:25208': ShopFrameSource(
    width: ShopMetrics.coinCardWidth,
    height: 314,
    gap: ShopMetrics.gapLg,
  ),
};

const _category = ShopFrameSource(
  width: ShopMetrics.categoryWidth,
  height: ShopMetrics.categoryHeight,
  padding: EdgeInsetsDirectional.all(ShopMetrics.padMd),
);

ShopFrameSource? shopFrameSource(String? variantId) =>
    variantId == null ? null : shopFrameSources[variantId];

/// Frame name for a shop identity. Does not invent a component-set id.
String shopComponentSetLabel(ElementIdentity identity, String unavailable) {
  final set = identity.componentSetId;
  if (set != null) return set;
  final shop =
      shopFrameSource(identity.variantId) != null ||
      identity.fileKey == shopWireframeFileKey;
  if (!shop || identity.rawSetName.isEmpty) return unavailable;
  return '${identity.rawSetName} · ${identity.status} frame, not a component set';
}
