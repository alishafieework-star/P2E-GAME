import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'home_streak_card.dart';

import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';

/// The Daily Streak popup (D-492). Provisional: Figma has no frame yet.
class HomeStreakPopupContent extends StatelessWidget {
  const HomeStreakPopupContent({
    super.key,
    required this.title,
    required this.message,
    required this.claimLabel,
    required this.laterLabel,
    required this.onClaim,
    required this.onLater,
  });

  final String title, message, claimLabel, laterLabel;
  final VoidCallback onClaim, onLater;

  @override
  Widget build(BuildContext context) {
    final ink = HomeRoles.cardName.resolve(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CollectionTokens.sectionContentGap,
      children: [
        Text(title, style: HomeText.cardName.copyWith(color: ink)),
        Text(message, style: HomeText.creator.copyWith(color: ink)),
        AppButton(
          elementId: 'home.streak.popup.claim',
          label: claimLabel,
          onPressed: onClaim,
        ),
        AppButton(
          elementId: 'home.streak.popup.later',
          label: laterLabel,
          type: AppButtonType.tonal,
          onPressed: onLater,
        ),
      ],
    );
  }
}

class HomeStreakSheet extends StatelessWidget {
  const HomeStreakSheet({
    super.key,
    required this.title,
    required this.explanation,
    required this.days,
    required this.confirmLabel,
    required this.onConfirm,
  });

  final String title, explanation, confirmLabel;
  final List<HomeStreakDayView> days;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final ink = HomeRoles.cardName.resolve(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: HomeText.cardName.copyWith(color: ink)),
        Text(explanation, style: HomeText.creator.copyWith(color: ink)),
        for (final day in days)
          Text(
            '${day.label} ${day.rewardLabel}',
            style: HomeText.rewardAmount.copyWith(color: ink),
          ),
        AppButton(
          elementId: 'home.streak.sheet.confirm',
          label: confirmLabel,
          onPressed: onConfirm,
        ),
      ],
    );
  }
}
