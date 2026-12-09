import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';
import 'shop_physical_content.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Read-only owned voucher/code field, source19180:22330. The caller owns copy.
class ShopOwnedCode extends StatelessWidget {
  const ShopOwnedCode({
    super.key,
    required this.code,
    required this.copyLabel,
    this.onCopy,
  });
  final String code, copyLabel;
  final VoidCallback? onCopy;
  @override
  Widget build(BuildContext context) {
    final input = DecoratedBox(
      decoration: shopSurface(context, radius: ShopMetrics.radiusLg).copyWith(
        border: Border.all(
          color: ShopRoles.outlineVariant.resolve(context),
          width: ShopMetrics.transactionDividerStroke,
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.all(ShopMetrics.physicalCodeInset),
        child: Row(
          children: [
            SizedBox.square(
              dimension: ShopMetrics.mark,
              child: const ShopPhysicalIcon(ShopPhysicalArtwork.code),
            ),
            SizedBox(width: ShopMetrics.gapXl),
            Expanded(
              child: Text(
                code,
                style: shopText(context, ShopText.discountInput),
              ),
            ),
          ],
        ),
      ),
    );
    final copy = PressAction(
      onPressed: onCopy,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: DecoratedBox(
        decoration: shopSurface(context, radius: ShopMetrics.radiusLg),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: ShopMetrics.physicalCopyWidth,
            minHeight: ShopMetrics.mark + 2 * ShopMetrics.physicalCodeInset,
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.all(ShopMetrics.physicalCodeInset),
            child: ShopSizeTransition(
              child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : ShopMotion.duration(ShopMetrics.transitionMs),
                child: Text(
                  copyLabel,
                  key: ValueKey(copyLabel),
                  style: ShopText.body.copyWith(
                    color: ShopRoles.onSurfaceMuted.resolve(context),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (MediaQuery.textScalerOf(context).scale(1) > 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          input,
          SizedBox(height: ShopMetrics.gapMd),
          Align(alignment: AlignmentDirectional.centerEnd, child: copy),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: input),
        SizedBox(width: ShopMetrics.gapLg),
        copy,
      ],
    );
  }
}
