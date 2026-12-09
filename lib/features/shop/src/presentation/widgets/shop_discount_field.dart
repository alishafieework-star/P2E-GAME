import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';
import 'shop_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Detached discount field: 52px input and a separate Apply capsule (D-164).
class ShopDiscountField extends StatelessWidget {
  const ShopDiscountField({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.label,
    required this.applyLabel,
    this.hint,
    this.icon,
    this.controller,
    this.onChanged,
    this.onApply,
    this.feedback = const FieldFeedback.neutral(),
    this.busy = false,
  });

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final String label;
  final String applyLabel;
  final String? hint;
  final AppIcon? icon;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onApply;
  final FieldFeedback feedback;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return ShopFrame(
      elementId: elementId,
      runtimeLocator: runtimeLocator,
      componentId: 'shop.discount-field',
      rawSetName: 'Discount Field',
      rawVariantName: 'apply',
      variantId: '106:48411',
      variants: const {},
      declared: {'label': label},
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: ShopMetrics.blockWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: shopText(context, ShopText.bodyStrong)),
            SizedBox(height: ShopMetrics.gapXl),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: AppTextField(
                    elementId: '$elementId.input',
                    label: label,
                    options: FieldInputOptions(
                      controller: controller,
                      hint: hint,
                      enabled: !busy,
                      presentation: FieldInputPresentation.detached,
                      leading:
                          icon ??
                          const SourceShopIcon(ShopSourceArtwork.discount),
                      autocorrect: false,
                      enableSuggestions: false,
                      onChanged: onChanged,
                      onSubmitted: (_) => onApply?.call(),
                    ),
                  ),
                ),
                SizedBox(width: ShopMetrics.gapLg),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: ShopMetrics.inputHeight,
                  ),
                  child: TextButton(
                    onPressed: busy ? null : onApply,
                    style: TextButton.styleFrom(
                      minimumSize: Size(
                        ShopMetrics.discountApplyMinWidth,
                        ShopMetrics.inputHeight,
                      ),
                      backgroundColor: ShopRoles.surface.resolve(context),
                      foregroundColor: onApply == null
                          ? ShopRoles.onSurfaceMuted.resolve(context)
                          : ShopRoles.emphasis.resolve(context),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusDirectional.all(
                          Radius.circular(ShopMetrics.radiusLg),
                        ),
                      ),
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: ShopMetrics.discountApplyInset,
                      ),
                      textStyle: ShopText.body,
                    ),
                    child: busy
                        ? SizedBox.square(
                            dimension: ShopMetrics.mark,
                            child: const CircularProgressIndicator(),
                          )
                        : Text(applyLabel),
                  ),
                ),
              ],
            ),
            ShopSizeTransition(
              child: feedback.supporting(null, show: true) == null
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: EdgeInsetsDirectional.only(
                        top: ShopMetrics.gapMd,
                      ),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          feedback.supporting(null, show: true)!,
                          style: shopText(context, ShopText.caption),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
