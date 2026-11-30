import 'package:flutter/material.dart';

import 'quest_card.dart' show QuestPanel, QuestTotal;
import 'mission_surface_card.dart';
import 'mission_reward_button.dart';
import 'quest_progress.dart';
import 'quest_visibility.dart';
export 'quest_progress.dart' show QuestStepReward;
import '../mission_progress_copy.dart';

/// Ready/claimed Mission presentation. Home keeps its existing countdown card.
class MissionReadyQuestCard extends StatelessWidget {
  const MissionReadyQuestCard({
    super.key,
    required this.elementId,
    this.icon,
    this.leading,
    required this.gameName,
    required this.creator,
    this.creatorMark = '',
    required this.rewards,
    required this.completed,
    required this.started,
    required this.status,
    required this.earned,
    required this.possible,
    required this.unit,
    required this.actionLabel,
    this.onAction,
    this.spacing = MissionCardSpacing.list,
    this.claimed = false,
  });
  final String elementId,
      gameName,
      creator,
      creatorMark,
      status,
      earned,
      possible,
      unit,
      actionLabel;
  final ImageProvider? icon;
  final Widget? leading;
  final List<QuestStepReward> rewards;
  final int completed;
  final bool started;
  final VoidCallback? onAction;
  final MissionCardSpacing spacing;
  final bool claimed;
  @override
  Widget build(BuildContext context) => MissionSurfaceCard(
    title: gameName,
    spacing: spacing,
    subtitle: creator,
    subtitleMark: creatorMark,
    headerPresentation: MissionCardHeaderPresentation.sourceCard,
    icon: icon,
    leading: leading,
    bodyPresentation: MissionCardBodyPresentation.precomposed,
    body: QuestVisibility(
      child: RepaintBoundary(
        child: QuestPanel(
          presentation: QuestProgressPresentation.mission,
          elementId: elementId,
          rewards: rewards,
          completed: completed,
          started: started,
          progressLabel: status,
          status: missionProgressParts(status),
          total: QuestTotal(earned: earned, possible: possible, unit: unit),
        ),
      ),
    ),
    actions: [
      MissionRewardButton(
        adornment: MissionRewardButtonAdornment.gift,
        elementId: '$elementId.action',
        label: actionLabel,
        claimed: claimed,
        onPressed: onAction,
      ),
    ],
  );
}
