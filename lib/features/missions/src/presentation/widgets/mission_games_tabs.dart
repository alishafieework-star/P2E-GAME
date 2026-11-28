import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:p2e_design_system/design_system.dart';

enum MissionGamesTab { forYou, all }

/// Source tabs19007/19161: two independent36px controls.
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
      children: [for (final tab in MissionGamesTab.values) _tab(context, tab)],
    ),
  );

  Widget _tab(BuildContext context, MissionGamesTab tab) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final active = selected == tab;
    return Semantics(
      selected: active,
      button: true,
      child: PressAction(
        onPressed: () => onChanged(tab),
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: active ? roles.color('Surface Container/Highest') : null,
            border: active
                ? null
                : Border.all(
                    color: roles.color('Outline/Variant'),
                    width: MissionMetrics.choiceStroke,
                  ),
            borderRadius: BorderRadiusDirectional.circular(
              MissionMetrics.categoryIconRadius,
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: MissionMetrics.actionHeight,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: MissionMetrics.ticketNotch,
                vertical: MissionMetrics.innerGap,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (active) ...[
                    SvgPicture.asset(
                      'assets/images/missions/tab_${tab == MissionGamesTab.forYou ? 'for_you' : 'all'}.svg',
                      width:
                          MissionMetrics.categoryTitleHeight -
                          MissionMetrics.rewardPadding,
                      height:
                          MissionMetrics.categoryTitleHeight -
                          MissionMetrics.rewardPadding,
                      excludeFromSemantics: true,
                    ),
                    const SizedBox(width: MissionMetrics.rewardPadding),
                  ],
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: HomeTokens.infoQuestTextGap,
                    ),
                    child: Text(
                      tab == MissionGamesTab.forYou ? forYouLabel : allLabel,
                      style: ShopText.body.copyWith(
                        color: roles.color(
                          active ? 'On Surface/Emphasis' : 'On Surface/Variant',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
