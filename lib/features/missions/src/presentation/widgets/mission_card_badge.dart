import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:p2e_design_system/design_system.dart';

/// Detached source badge19164:17555. Copy is an input, never a fixed timer.
enum MissionBadgeArtwork { timer, full, warning, download }

class MissionCardBadge extends StatelessWidget {
  const MissionCardBadge({
    super.key,
    required this.label,
    this.artwork = MissionBadgeArtwork.timer,
  });
  final String label;
  final MissionBadgeArtwork artwork;
  @override
  Widget build(BuildContext context) {
    final color = MissionPaints.statusInfo.resolve(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: MissionMetrics.statusOpacity),
        borderRadius: BorderRadiusDirectional.circular(
          MissionMetrics.actionRadius,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: MissionMetrics.actionHeight,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: MissionMetrics.statusPadding,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                'assets/images/missions/status_${artwork.name}.svg',
                width: MissionMetrics.rewardIcon,
                height: MissionMetrics.rewardIcon,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: MissionMetrics.rewardPadding),
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: MissionMetrics.statusLabelPadding,
                ),
                child: Text(
                  label,
                  style: ShopText.bodyStrong.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
