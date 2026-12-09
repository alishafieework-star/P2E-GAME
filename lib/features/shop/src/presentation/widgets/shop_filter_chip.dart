import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// History check and filter tab. Geometry follows its source variant (D-164).
enum ShopFilterChipPresentation { history, inventory }

class ShopFilterChip extends StatelessWidget {
  const ShopFilterChip({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.label,
    this.detail,
    this.icon,
    this.selected = false,
    this.dismissible = false,
    this.dismissLabel,
    this.onPressed,
    this.presentation = ShopFilterChipPresentation.history,
  });

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final String label;
  final String? detail;
  final Widget? icon;
  final bool selected, dismissible;
  final String? dismissLabel;
  final VoidCallback? onPressed;
  final ShopFilterChipPresentation presentation;

  @override
  Widget build(BuildContext context) {
    final mark =
        (dismissible
            ? AssetAppIcon(
                AppIconId.close,
                color: ShopRoles.variant.resolve(context),
                decorative: true,
              )
            : icon) ??
        (selected
            ? AssetAppIcon(
                AppIconId.check,
                color: ShopPaints.plusHeroStart.resolve(context),
                decorative: true,
              )
            : null);
    final chip = AnimatedContainer(
      // Paint the stroke inside the source bounds; Container otherwise adds
      // decoration padding and changes the height when selection changes.
      padding: EdgeInsets.zero,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : ShopMotion.duration(ShopMetrics.transitionMs),
      decoration: BoxDecoration(
        color:
            (selected
                    ? ShopRoles.surfaceHighest
                    : presentation == ShopFilterChipPresentation.inventory
                    ? ShopRoles.canvas
                    : ShopRoles.surface)
                .resolve(context),
        borderRadius: BorderRadiusDirectional.all(
          Radius.circular(ShopMetrics.radiusSm),
        ),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadiusDirectional.all(
          Radius.circular(ShopMetrics.radiusSm),
        ),
        border: selected
            ? null
            : Border.all(
                color: ShopRoles.outlineVariant.resolve(context),
                width: dismissible
                    ? ShopMetrics.strokeSelected
                    : ShopMetrics.chipBorder,
              ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(horizontal: ShopMetrics.padMd),
        child: SizedBox(
          height: ShopMetrics.chipHeight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (mark != null) ...[
                SizedBox.square(dimension: ShopMetrics.chipIcon, child: mark),
                SizedBox(width: ShopMetrics.gapXs),
              ],
              Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal:
                      dismissible ||
                          presentation == ShopFilterChipPresentation.inventory
                      ? ShopMetrics.filterChipLabelPad
                      : 0,
                ),
                child: Text(
                  label,
                  style: ShopText.body.copyWith(
                    color:
                        (selected
                                ? ShopRoles.emphasis
                                : dismissible
                                ? ShopRoles.onSurface
                                : ShopRoles.variant)
                            .resolve(context),
                  ),
                ),
              ),
              if (detail != null) ...[
                SizedBox(width: ShopMetrics.gapXs),
                Text(
                  detail!,
                  style: shopText(context, ShopText.body, muted: true),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    final control = onPressed == null
        ? chip
        : Semantics(
            button: true,
            selected: selected,
            label: dismissible ? dismissLabel : null,
            child: PressAction(
              onPressed: onPressed,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: chip,
            ),
          );
    return ShopFrame(
      elementId: elementId,
      runtimeLocator: runtimeLocator,
      componentId: 'shop.filter-chip',
      rawSetName: 'Tab Button',
      rawVariantName: selected ? 'selected' : 'rest',
      fileKey: presentation == ShopFilterChipPresentation.inventory
          ? shopRevisionFileKey
          : shopFileKey,
      variantId: presentation == ShopFilterChipPresentation.inventory
          ? '19180:20000'
          : '106:25898',
      variants: {'selected': selected.toString()},
      declared: {'label': label},
      child: control,
    );
  }
}
