import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:p2e_design_system/design_system.dart';

export '../../../../../shared/widgets/player_header_artwork.dart';

enum MissionCategoryGlyph { games, apps, platform, qa, surveys }

class MissionRewardArtwork extends AppIcon {
  const MissionRewardArtwork({required this.token, super.key});
  final bool token;
  @override
  String get iconId => token ? 'source.token' : 'source.points';
  @override
  AppIcon withStyle(AppIconStyle style) => this;
  @override
  AppIcon forControl(AppIconStyle style) => this;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    token
        ? 'assets/images/missions/token_badge.svg'
        : 'assets/images/missions/points_badge.svg',
    excludeFromSemantics: true,
  );
}

/// Complete source icon plates, exported without changing paths or paint.
class MissionCategoryArtwork extends AppIcon {
  const MissionCategoryArtwork(this.glyph, {super.key});
  final MissionCategoryGlyph glyph;
  @override
  String get iconId => 'missions.category.${glyph.name}';
  @override
  AppIcon withStyle(AppIconStyle style) => this;
  @override
  AppIcon forControl(AppIconStyle style) => this;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/images/missions/category_${glyph.name}.svg',
    excludeFromSemantics: true,
  );
}
