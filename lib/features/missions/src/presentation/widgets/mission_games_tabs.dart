import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

enum MissionGamesTab { forYou, all }

/// Games For You / All on the Master Chip (19862:42707, D-395): two
/// independent 36px chips; the selected chip carries its source glyph.
class MissionGamesTabs extends StatelessWidget {
  const MissionGamesTabs({
    super.key,
    required this.selected,
    required this.forYouLabel,
    required this.allLabel,
    required this.onChanged,
  });
  final MissionGamesTab selected;
  final String forYouLabel, allLabel;
  final ValueChanged<MissionGamesTab> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.symmetric(
      vertical: MissionMetrics.innerGap,
    ),
    child: Wrap(
      spacing: MissionMetrics.innerGap,
      runSpacing: MissionMetrics.innerGap,
      children: [
        for (final tab in MissionGamesTab.values)
          AppFilterChip(
            elementId: tab == MissionGamesTab.forYou
                ? 'mission.games.tab.for-you'
                : 'mission.games.tab.all',
            label: tab == MissionGamesTab.forYou ? forYouLabel : allLabel,
            selected: selected == tab,
            presentation: AppFilterChipPresentation.master,
            leadingIcon: selected == tab ? _MissionTabArtwork(tab) : null,
            onSelected: (_) => onChanged(tab),
          ),
      ],
    ),
  );
}

class _MissionTabArtwork extends AppIcon {
  const _MissionTabArtwork(this.tab);
  final MissionGamesTab tab;
  @override
  String get iconId => 'source.mission-tab-${tab.name}';
  @override
  AppIcon withStyle(AppIconStyle style) => this;
  @override
  AppIcon forControl(AppIconStyle style) => this;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/images/missions/tab_${tab == MissionGamesTab.forYou ? 'for_you' : 'all'}.svg',
    width: IconTheme.of(context).size,
    height: IconTheme.of(context).size,
    excludeFromSemantics: true,
  );
}
