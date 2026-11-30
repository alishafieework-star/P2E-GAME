import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'mission_surface_card.dart';
import 'mission_reward_button.dart';
import 'mission_panel.dart';

/// Card header and primary action have independent hit targets.
class MissionTaskCard extends StatelessWidget {
  const MissionTaskCard({
    super.key,
    required this.elementId,
    required this.title,
    required this.detail,
    required this.progress,
    required this.actionLabel,
    this.onAction,
    this.onOpen,
    this.subtitle = '',
    this.subtitleMark = '',
    this.description = '',
    this.note = '',
    this.icon,
    this.supportingText = '',
    this.tokens = '',
    this.body,
    this.trailing,
    this.headerPresentation = MissionCardHeaderPresentation.standard,
    this.rewardAction = false,
    this.spacing = MissionCardSpacing.list,
  });
  final String elementId,
      title,
      detail,
      actionLabel,
      subtitle,
      subtitleMark,
      description,
      note;
  final String supportingText, tokens;
  final ImageProvider? icon;
  final double progress;
  final VoidCallback? onAction, onOpen;
  final Widget? body, trailing;
  final MissionCardHeaderPresentation headerPresentation;
  final bool rewardAction;
  final MissionCardSpacing spacing;
  @override
  Widget build(BuildContext context) {
    return MissionSurfaceCard(
      title: title,
      spacing: spacing,
      subtitle: subtitle,
      subtitleMark: subtitleMark,
      trailing: trailing,
      headerPresentation: headerPresentation,
      icon: icon,
      onHeader: onOpen,
      bodyPresentation: body == null
          ? MissionCardBodyPresentation.panel
          : MissionCardBodyPresentation.precomposed,
      body:
          body ??
          MissionPanel(
            title: description,
            description: supportingText,
            note: note,
            progress: progress,
            points: detail,
            tokens: tokens,
          ),
      actions: [
        if (rewardAction)
          MissionRewardButton(
            elementId: '$elementId.action',
            label: actionLabel,
            onPressed: onAction,
          )
        else if (onAction == null)
          MissionInactiveAction(label: actionLabel)
        else
          AppButton(
            elementId: '$elementId.action',
            label: actionLabel,
            family: AppButtonFamily.fill,
            size: AppButtonSize.small,
            type: AppButtonType.tonal,
            onPressed: onAction,
          ),
      ],
    );
  }
}
