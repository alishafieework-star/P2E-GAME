import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Two columns on compact phones; wider layouts retain the source card width.
class ShopCatalogGrid extends StatelessWidget {
  const ShopCatalogGrid({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final gap = ShopMetrics.gapLg;
      final columns = SizeClass.of(context) == SizeClass.compact
          ? 2
          : ((box.maxWidth + gap) / (ShopMetrics.coinInlineWidth + gap))
                .floor()
                .clamp(2, 6);
      final width = (box.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}
