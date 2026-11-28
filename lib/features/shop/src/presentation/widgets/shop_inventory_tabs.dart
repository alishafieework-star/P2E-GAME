import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_filter_chip.dart';
import 'shop_identity.dart';
import 'shop_physical_content.dart';

/// Display-only inventory navigation, with source tab geometry and press motion.
class ShopInventoryTabs extends StatelessWidget {
  const ShopInventoryTabs({
    super.key,
    required this.activeLabel,
    required this.usedLabel,
    required this.used,
    required this.onActive,
    required this.onUsed,
  });
  final String activeLabel, usedLabel;
  final bool used;
  final VoidCallback onActive, onUsed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.symmetric(vertical: ShopMetrics.padSm),
    child: Wrap(
      spacing: ShopMetrics.gapSm,
      runSpacing: ShopMetrics.gapMd,
      children: [
        ShopFilterChip(
          elementId: 'shop.physical.active',
          label: activeLabel,
          presentation: ShopFilterChipPresentation.inventory,
          selected: !used,
          icon: !used
              ? const ShopPhysicalIcon(ShopPhysicalArtwork.selected)
              : null,
          onPressed: onActive,
        ),
        ShopFilterChip(
          elementId: 'shop.physical.used',
          label: usedLabel,
          presentation: ShopFilterChipPresentation.inventory,
          selected: used,
          icon: used
              ? const ShopPhysicalIcon(ShopPhysicalArtwork.selected)
              : null,
          onPressed: onUsed,
        ),
      ],
    ),
  );
}

/// Tab content crossfades without changing the source ticket spacing at rest.
class ShopInventoryItems extends StatelessWidget {
  const ShopInventoryItems({
    super.key,
    required this.used,
    required this.children,
  });
  final bool used;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => ShopSizeTransition(
    child: AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : ShopMotion.duration(ShopMetrics.transitionMs),
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.topStart,
        children: [...previous, ?current],
      ),
      child: Column(
        key: ValueKey(used),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: ShopMetrics.gapLg),
            children[i],
          ],
        ],
      ),
    ),
  );
}
