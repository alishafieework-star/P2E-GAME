import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:p2e_design_system/design_system.dart';

/// Mission status badge on the Master Badge (Large, Tonal, Cyan tone,
/// D-398). Copy is an input, never a fixed timer.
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
  Widget build(BuildContext context) => AppBadge(
    elementId: 'mission.card.badge',
    label: label,
    size: BadgeSize.large,
    appearance: BadgeAppearance.tonal,
    tone: BadgeTone.cyan,
    iconMode: BadgeIconMode.fill,
    icon: _MissionStatusArtwork(artwork),
  );
}

/// Original monochrome status glyph, tinted with the badge ink (D-023).
class _MissionStatusArtwork extends AppIcon {
  const _MissionStatusArtwork(this.artwork);
  final MissionBadgeArtwork artwork;
  @override
  String get iconId => 'source.mission-status-${artwork.name}';
  @override
  AppIcon withStyle(AppIconStyle style) => this;
  @override
  AppIcon forControl(AppIconStyle style) => this;
  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return SvgPicture.asset(
      'assets/images/missions/status_${artwork.name}.svg',
      width: theme.size,
      height: theme.size,
      colorFilter: theme.color == null
          ? null
          : ColorFilter.mode(theme.color!, BlendMode.srcIn),
      excludeFromSemantics: true,
    );
  }
}
