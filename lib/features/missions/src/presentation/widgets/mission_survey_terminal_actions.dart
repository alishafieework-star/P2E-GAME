import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

/// Terminal destinations remain deferred; larger copy stacks without clipping.
class MissionSurveyTerminalActions extends StatelessWidget {
  const MissionSurveyTerminalActions({
    super.key,
    required this.moreLabel,
    required this.doneLabel,
  });
  final String moreLabel, doneLabel;
  @override
  Widget build(BuildContext context) {
    final more = AppButton(
      elementId: 'missions.survey.more',
      label: moreLabel,
      type: AppButtonType.tonal,
      onPressed: null,
    );
    final done = AppButton(
      elementId: 'missions.survey.done',
      label: doneLabel,
      tone: AppButtonTone.accent,
      family: AppButtonFamily.fill,
      onPressed: null,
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
