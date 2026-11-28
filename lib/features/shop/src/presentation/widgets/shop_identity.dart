import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

/// Wireframe file that owns the shop frames (D-163).
const shopFileKey = 'zfeAauxjuQsZW3ymibOIFi';
const shopRevisionFileKey = '6j6P4U7CuCpb2veyJfXKoW';

/// Shared provisional identity for a shop frame that is not a component set.
class ShopFrame extends StatelessWidget {
  const ShopFrame({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.componentId,
    required this.rawSetName,
    required this.rawVariantName,
    required this.variantId,
    required this.variants,
    required this.child,
    this.declared = const {},
    this.fileKey = shopFileKey,
  });

  final String elementId;
  final String fileKey;
  final UiRuntimeLocator? runtimeLocator;
  final String componentId;
  final String rawSetName;
  final String rawVariantName;
  final String? variantId;
  final Map<String, String> variants;
  final Map<String, Object?> declared;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: componentId,
      structureRef: componentId,
      fileKey: fileKey,
      variantId: variantId,
      componentSetId: null,
      rawSetName: rawSetName,
      rawVariantName: rawVariantName,
      variants: variants,
      resolved: const {},
      declared: declared,
      status: 'provisional',
      child: child,
    );
  }
}

/// Surface fill used by the shop cards. High is the inset track.
BoxDecoration shopSurface(
  BuildContext context, {
  required double radius,
  bool high = false,
  bool border = false,
}) {
  return BoxDecoration(
    color: (high ? ShopRoles.surfaceHigh : ShopRoles.surface).resolve(context),
    borderRadius: BorderRadiusDirectional.all(Radius.circular(radius)),
    border: border
        ? Border.all(
            color: ShopRoles.outline.resolve(context),
            width: ShopMetrics.strokeHairline,
          )
        : null,
  );
}

class ShopHairline extends StatelessWidget {
  const ShopHairline({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: ShopRoles.outlineVariant.resolve(context),
      child: SizedBox(
        height: ShopMetrics.strokeHairline,
        width: double.infinity,
      ),
    );
  }
}

TextStyle shopText(
  BuildContext context,
  TextStyle style, {
  bool muted = false,
}) {
  final role = muted ? ShopRoles.onSurface : ShopRoles.emphasis;
  return style.copyWith(color: role.resolve(context));
}

/// Avoids a zero-duration AnimatedSize controller mutating its own layout.
class ShopSizeTransition extends StatelessWidget {
  const ShopSizeTransition({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? child
      : AnimatedSize(
          duration: ShopMotion.duration(ShopMetrics.transitionMs),
          alignment: AlignmentDirectional.topStart,
          child: child,
        );
}
