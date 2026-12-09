import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import 'mission_panel.dart';

/// Type=Progress source anatomy; the caller supplies copy and ordered rewards.
class MissionProgressPanel extends StatelessWidget {
  const MissionProgressPanel({
    super.key,
    required this.title,
    required this.description,
    required this.note,
    required this.progress,
    required this.rewards,
  });
  final String title, description, note;
  final double progress;
  final Widget rewards;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: roles.color('Surface Container/High'),
        borderRadius: BorderRadiusDirectional.circular(
          MissionMetrics.panelRadius,
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: MissionMetrics.pageInset,
          vertical: MissionMetrics.gap,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: MissionMetrics.categoryTitleHeight,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  title,
                  style: GameDetailsText.labelMedium.copyWith(
                    color: roles.color('On Surface/Emphasis'),
                  ),
                ),
              ),
            ),
            if (description.isNotEmpty)
              Text(
                description,
                style: MissionText.sponsoredDescription.copyWith(
                  color: roles.color('On Surface/Variant'),
                ),
              ),
            const SizedBox(height: MissionMetrics.pageInset),
            MissionProgressLine(value: progress),
            const SizedBox(height: MissionMetrics.pageInset),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: MissionMetrics.innerGap,
              runSpacing: MissionMetrics.innerGap,
              children: [
                if (note.isNotEmpty)
                  Text(
                    note,
                    style: MissionText.sponsoredNote.copyWith(
                      color: roles.color('On Surface/Variant'),
                    ),
                  ),
                rewards,
              ],
            ),
          ],
        ),
      ),
    );
  }
}
