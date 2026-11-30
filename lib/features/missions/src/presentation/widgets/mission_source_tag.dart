import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

/// Source Cyan status tag shared by Sponsored and Apps Mission headers.
/// Its original glyph slot remains reserved while source artwork is unavailable.
class MissionSourceTag extends StatelessWidget {
  const MissionSourceTag({super.key, required this.label, this.artwork});
  final String label;
  final AppIcon? artwork;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ShopPaints.badgeCyan.resolve(context),
      borderRadius: BorderRadiusDirectional.circular(
        MissionMetrics.sponsoredBadgeRadius,
      ),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MissionMetrics.statusPadding,
        vertical: MissionMetrics.rewardPadding,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: MissionMetrics.sponsoredBadgeIcon,
            child: artwork,
          ),
          const SizedBox(width: MissionMetrics.rewardPadding),
          Text(
            label,
            style: MissionText.sponsoredBadge.copyWith(
              color: ShopPaints.badgeCyanInk.resolve(context),
            ),
          ),
        ],
      ),
    ),
  );
}
