import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Display-only inventory navigation: Master Tabs `19875:200` through
/// [AppSegmentedTabs] (D-405).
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
    child: AppSegmentedTabs(
      elementId: 'shop.physical.tabs',
      style: AppSegmentedTabsStyle.master,
      tabs: [
        AppSegmentedTabItem(label: activeLabel),
        AppSegmentedTabItem(label: usedLabel),
      ],
      selectedIndex: used ? 1 : 0,
      onChanged: (index) => index == 0 ? onActive() : onUsed(),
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
