import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

/// Sponsored and Apps Mission header tag on the Master Badge (Large, Tonal,
/// Cyan tone, D-398). The original glyph is shown when the caller has it.
class MissionSourceTag extends StatelessWidget {
  const MissionSourceTag({super.key, required this.label, this.artwork});
  final String label;
  final AppIcon? artwork;

  @override
  Widget build(BuildContext context) => AppBadge(
    elementId: 'mission.source.tag',
    label: label,
    size: BadgeSize.large,
    appearance: BadgeAppearance.tonal,
    tone: BadgeTone.cyan,
    iconMode: artwork == null ? BadgeIconMode.none : BadgeIconMode.fill,
    icon: artwork,
  );
}
