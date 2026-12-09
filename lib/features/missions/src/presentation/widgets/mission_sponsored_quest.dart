import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import 'mission_header_artwork.dart';
import 'mission_progress_panel.dart';
import 'mission_source_tag.dart';
import 'mission_surface_card.dart';

import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';

/// Display-ready reward. Ordering and currency belong to the caller's response.
class SponsoredQuestReward {
  const SponsoredQuestReward({
    required this.amount,
    required this.unit,
    required this.token,
  });

  final String amount, unit;
  final bool token;
}

/// Source card composition; route, localization and server data stay in its host.
class MissionSponsoredQuest extends StatelessWidget {
  const MissionSponsoredQuest({
    super.key,
    required this.elementId,
    required this.sectionTitle,
    required this.adLabel,
    required this.whyLabel,
    required this.sponsoredLabel,
    required this.title,
    required this.subtitle,
    this.subtitleMark = '',
    required this.icon,
    required this.stepTitle,
    required this.description,
    required this.progress,
    required this.note,
    required this.rewards,
    required this.startLabel,
    required this.onStart,
    required this.onWhy,
    this.sponsoredArtwork,
  });

  final String elementId, sectionTitle, adLabel, whyLabel, sponsoredLabel;
  final String title,
      subtitle,
      subtitleMark,
      stepTitle,
      description,
      note,
      startLabel;
  final ImageProvider? icon;
  final double progress;
  final List<SponsoredQuestReward> rewards;
  final VoidCallback? onStart, onWhy;

  /// Original Figma glyph only. The frame remains unaccepted while unavailable.
  final AppIcon? sponsoredArtwork;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          elementId: '$elementId.header',
          title: sectionTitle,
          badge: AppBadge(
            elementId: '$elementId.ad',
            label: adLabel,
            size: BadgeSize.small,
            appearance: BadgeAppearance.tonal,
          ),
          actionLabel: whyLabel,
          actionChevron: false,
          onAction: onWhy,
        ),
        const SizedBox(height: MissionMetrics.gap),
        MissionSurfaceCard(
          key: ValueKey('$elementId.card'),
          title: title,
          subtitle: subtitle,
          subtitleMark: subtitleMark,
          icon: icon,
          headerPresentation: MissionCardHeaderPresentation.sourceCard,
          spacing: MissionCardSpacing.carousel,
          bodyPresentation: MissionCardBodyPresentation.precomposed,
          trailing: MissionSourceTag(
            label: sponsoredLabel,
            artwork: sponsoredArtwork,
          ),
          body: MissionProgressPanel(
            title: stepTitle,
            description: description,
            note: note,
            progress: progress,
            rewards: Wrap(
              spacing: MissionMetrics.innerGap,
              runSpacing: MissionMetrics.innerGap,
              children: [for (final reward in rewards) _Reward(reward)],
            ),
          ),
          actions: [
            AppButton(
              elementId: '$elementId.start',
              label: startLabel,
              family: AppButtonFamily.fill,
              size: AppButtonSize.small,
              type: AppButtonType.filled,
              tone: AppButtonTone.accent,
              onPressed: onStart,
            ),
          ],
        ),
      ],
    );
  }
}

class _Reward extends StatelessWidget {
  const _Reward(this.reward);
  final SponsoredQuestReward reward;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: roles.color('Surface Container/Highest'),
        borderRadius: BorderRadiusDirectional.circular(
          MissionMetrics.sponsoredRewardRadius,
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MissionMetrics.rewardPadding,
          MissionMetrics.rewardPadding,
          MissionMetrics.sponsoredRewardEndInset,
          MissionMetrics.rewardPadding,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: MissionMetrics.rewardIcon,
              child: MissionRewardArtwork(token: reward.token),
            ),
            const SizedBox(width: MissionMetrics.rewardPadding),
            Text(
              reward.amount,
              textDirection: TextDirection.ltr,
              style: HomeText.rewardAmount.copyWith(
                color: roles.color('On Surface/Emphasis'),
              ),
            ),
            const SizedBox(width: MissionMetrics.sponsoredRewardUnitGap),
            Text(
              reward.unit,
              style: MissionText.rewardUnit.copyWith(
                color: roles.color('On Surface/Base'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
