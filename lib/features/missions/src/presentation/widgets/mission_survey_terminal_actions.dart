import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

/// More Surveys returns to the survey list. Done closes the result (D-370).
/// Larger copy stacks without clipping.
class MissionSurveyTerminalActions extends StatelessWidget {
  const MissionSurveyTerminalActions({
    super.key,
    required this.moreLabel,
    required this.doneLabel,
    required this.onMore,
    required this.onDone,
  });
  final String moreLabel, doneLabel;
  final VoidCallback onMore, onDone;
  @override
  Widget build(BuildContext context) {
    final more = AppButton(
      elementId: 'missions.survey.more',
      label: moreLabel,
      type: AppButtonType.tonal,
      onPressed: onMore,
    );
    final done = AppButton(
      elementId: 'missions.survey.done',
      label: doneLabel,
      tone: AppButtonTone.accent,
      family: AppButtonFamily.fill,
      onPressed: onDone,
    );
    return MediaQuery.textScalerOf(context).scale(1) > 1
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              more,
              const SizedBox(height: MissionMetrics.gap),
              done,
            ],
          )
        : Row(
            children: [
              more,
              const SizedBox(width: MissionMetrics.gap),
              Expanded(child: done),
            ],
          );
  }
}
