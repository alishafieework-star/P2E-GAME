import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'account_instance_identity.dart';
import 'account_source_artwork.dart';
import 'profile_progress_track.dart';

typedef ProfileAchievementEntry = ({
  String id,
  String title,
  bool earned,
  String status,
  String? date,
  String? time,
  String? reward,
  String rewardUnit,
  String? progressLabel,
  double? progress,
});

class ProfileAchievementsList extends StatelessWidget {
  const ProfileAchievementsList({
    super.key,
    required this.order,
    required this.entries,
    required this.earnedLabel,
    required this.lockedLabel,
    required this.emptyLabel,
    required this.progressTitle,
    required this.progressSummary,
    required this.progressPercent,
    required this.progress,
  });
  final List<String> order;
  final List<ProfileAchievementEntry> entries;
  final String earnedLabel, lockedLabel, emptyLabel, progressTitle;
  final String? progressSummary, progressPercent;
  final double? progress;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (order.isEmpty)
        Padding(
          padding: const EdgeInsetsDirectional.all(
            SettingsProfileInstanceMetrics.sectionPadding,
          ),
          child: Text(emptyLabel),
        ),
      for (final section in order)
        Padding(
          padding: const EdgeInsetsDirectional.all(
            SettingsProfileInstanceMetrics.sectionPadding,
          ),
          child: section == 'progress'
              ? ProfileAchievementOverview(
                  title: progressTitle,
                  summary: progressSummary,
                  percent: progressPercent,
                  value: progress,
                )
              : _group(context, section == 'earned'),
        ),
    ],
  );

  Widget _group(BuildContext context, bool earned) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final rows = entries.where((row) => row.earned == earned).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SettingsProfileInstanceMetrics.bioGap,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: SettingsProfileInstanceMetrics.bioLabelPadding,
          ),
          child: Text(
            earned ? earnedLabel : lockedLabel,
            style: SettingsProfileInstanceText.bioLabel(persian: persian)
                .copyWith(color: roles.onSurfaceEmphasis),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: SettingsProfileInstanceMetrics.achievementListGap,
          children: [
            if (rows.isEmpty) Text(emptyLabel),
            for (final (index, row) in rows.indexed)
              ProfileAchievementRow(
                key: ValueKey(row.id),
                elementId:
                    'account.achievements.${earned ? 'earned' : 'locked'}.item-$index',
                entry: row,
                lockedIcon: const AccountSourceArtwork.profileAchievementLock(),
              ),
          ],
        ),
      ],
    );
  }
}

class ProfileAchievementOverview extends StatelessWidget {
  const ProfileAchievementOverview({
    super.key,
    required this.title,
    required this.summary,
    required this.percent,
    required this.value,
  });
  final String title;
  final String? summary, percent;
  final double? value;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: 'account.achievements.overview',
      componentId: 'account.achievement-overview',
      sourceNode: '23168:224902',
      rawName: 'Achievement progress',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: roles.surfaceContainerHigh,
          borderRadius: BorderRadiusDirectional.circular(
            SettingsProfileInstanceMetrics.gameRadius,
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: SettingsProfileInstanceMetrics.sectionPadding,
            vertical: SettingsProfileInstanceMetrics.achievementOverviewBlock,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: SettingsProfileInstanceMetrics.achievementOverviewGap,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: SettingsProfileInstanceMetrics
                          .achievementOverviewTitleHeight,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        title,
                        style: SettingsProfileInstanceText.gameTitle(
                          persian: persian,
                        ).copyWith(color: roles.onSurfaceEmphasis),
                      ),
                    ),
                  ),
                  Wrap(
                    spacing: SettingsProfileInstanceMetrics.gameMetaGap,
                    children: [
                      if (summary case final summary?)
                        Text(
                          summary,
                          style: SettingsProfileInstanceText.bioCounter(
                            persian: persian,
                          ).copyWith(color: roles.onSurfaceVariant),
                        ),
                      if (summary != null && percent != null)
                        Text(
                          '·',
                          style: SettingsProfileInstanceText.bioCounter(
                            persian: persian,
                          ).copyWith(color: roles.onSurfaceVariant),
                        ),
                      if (percent case final percent?)
                        Text(
                          percent,
                          style: SettingsProfileInstanceText.achievementPercent(
                            persian: persian,
                          ).copyWith(color: roles.onSurfaceVariant),
                        ),
                    ],
                  ),
                ],
              ),
              if (value case final value?)
                ProfileProgressTrack(
                  elementId: 'account.achievements.overview.track',
                  kind: ProfileProgressKind.aggregate,
                  value: value,
                  label: title,
                  valueLabel: [
                    summary,
                    percent,
                  ].whereType<String>().join(' · '),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileAchievementRow extends StatelessWidget {
  const ProfileAchievementRow({
    super.key,
    required this.elementId,
    required this.entry,
    this.lockedIcon,
  });
  final String elementId;
  final ProfileAchievementEntry entry;
  final AppIcon? lockedIcon;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final titleStyle = SettingsProfileInstanceText.gameTitle(persian: persian)
        .copyWith(
          color: entry.earned
              ? roles.onSurfaceEmphasis
              : roles.onSurfaceVariant,
        );
    final metaStyle = SettingsProfileInstanceText.gameMeta(persian: persian)
        .copyWith(color: roles.onSurfaceVariant);
    double width(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final result = painter.width;
      painter.dispose();
      return result;
    }

    final reward = entry.reward == null
        ? null
        : ProfileAchievementReward(
            elementId: '$elementId.reward',
            amount: entry.reward!,
            unit: entry.rewardUnit,
            locked: !entry.earned,
          );
    final rewardWidth = entry.reward == null
        ? 0.0
        : SettingsProfileInstanceMetrics.achievementRewardStart +
              SettingsProfileInstanceMetrics.achievementRewardEnd +
              SettingsProfileInstanceMetrics.achievementRewardPlate +
              SettingsProfileInstanceMetrics.achievementRewardGap +
              SettingsProfileInstanceMetrics.achievementRewardAmountGap +
              width(
                entry.reward!,
                SettingsProfileInstanceText.achievementRewardAmount(
                  persian: persian,
                ),
              ) +
              width(
                entry.rewardUnit,
                SettingsProfileInstanceText.achievementRewardUnit(
                  persian: persian,
                ),
              );
    final minimumContent = [
      for (final word in entry.title.split(RegExp(r'\s+')))
        width(word, titleStyle),
      if (entry.earned)
        width(
              entry.status,
              SettingsProfileInstanceText.gameStatus(persian: persian),
            ) +
            SettingsProfileInstanceMetrics.gameBadgePaddingInline * 2,
      if (entry.progressLabel case final label?) width(label, metaStyle),
    ].fold(0.0, math.max);
    final originalIcon = entry.earned
        ? const AssetAppIcon(AppIconId.trophy)
        : lockedIcon;
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.achievement-row',
      sourceNode: entry.earned ? '23168:224933' : '23168:224947',
      rawName: 'Achievement Row',
      variants: {
        'earned': entry.earned.toString(),
        'hasOriginalArtwork': (originalIcon != null).toString(),
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: roles.surfaceContainerBase,
          borderRadius: BorderRadiusDirectional.circular(
            SettingsProfileInstanceMetrics.gameRadius,
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(
            SettingsProfileInstanceMetrics.gamePadding,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final available =
                  constraints.maxWidth -
                  SettingsProfileInstanceMetrics.achievementIconTile -
                  SettingsProfileInstanceMetrics.gameGap -
                  (reward == null
                      ? 0
                      : rewardWidth + SettingsProfileInstanceMetrics.gameGap);
              final stackReward = reward != null && available < minimumContent;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: SettingsProfileInstanceMetrics.gameGap,
                children: [
                  Row(
                    spacing: SettingsProfileInstanceMetrics.gameGap,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: roles.surfaceContainerHigh,
                          borderRadius: BorderRadiusDirectional.circular(
                            SettingsProfileInstanceMetrics
                                .achievementIconTileRadius,
                          ),
                        ),
                        child: SizedBox.square(
                          dimension: SettingsProfileInstanceMetrics
                              .achievementIconTile,
                          child: Center(
                            child: originalIcon == null
                                ? null
                                : IconTheme.merge(
                                    data: IconThemeData(
                                      size: SettingsProfileInstanceMetrics
                                          .achievementIcon,
                                      color: entry.earned
                                          ? roles.onSurfaceEmphasis
                                          : roles.onSurfaceMuted,
                                    ),
                                    child: originalIcon.forControl(
                                      AppIconStyle.fill,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: SettingsProfileInstanceMetrics
                              .achievementContentGap,
                          children: [
                            Text(entry.title, style: titleStyle),
                            if (entry.earned)
                              Wrap(
                                spacing: SettingsProfileInstanceMetrics
                                    .achievementMetaGap,
                                runSpacing:
                                    SettingsProfileInstanceMetrics.gameMetaGap,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: SettingsProfileInstanceColors
                                          .installedContainer,
                                      borderRadius:
                                          BorderRadiusDirectional.circular(
                                            SettingsProfileInstanceMetrics
                                                .gameBadgeRadius,
                                          ),
                                    ),
                                    child: Padding(
                                      padding:
                                          const EdgeInsetsDirectional.symmetric(
                                            horizontal:
                                                SettingsProfileInstanceMetrics
                                                    .gameBadgePaddingInline,
                                            vertical:
                                                SettingsProfileInstanceMetrics
                                                    .gameBadgePaddingBlock,
                                          ),
                                      child: Text(
                                        entry.status,
                                        style:
                                            SettingsProfileInstanceText.gameStatus(
                                              persian: persian,
                                            ).copyWith(
                                              color:
                                                  SettingsProfileInstanceColors
                                                      .installed,
                                            ),
                                      ),
                                    ),
                                  ),
                                  Wrap(
                                    spacing: SettingsProfileInstanceMetrics
                                        .gameMetaGap,
                                    children: [
                                      if (entry.date case final date?)
                                        Text(date, style: metaStyle),
                                      if (entry.date != null &&
                                          entry.time != null)
                                        Text('·', style: metaStyle),
                                      if (entry.time case final time?)
                                        Text(
                                          time,
                                          style:
                                              SettingsProfileInstanceText.gameRating(
                                                persian: persian,
                                              ).copyWith(
                                                color: roles.onSurfaceVariant,
                                              ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            if (!entry.earned && entry.progress != null)
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final track = ProfileProgressTrack(
                                    elementId: '$elementId.progress',
                                    kind: ProfileProgressKind.achievement,
                                    value: entry.progress!,
                                    label: entry.title,
                                    valueLabel: entry.progressLabel ?? '',
                                  );
                                  final label = entry.progressLabel;
                                  if (label == null) return track;
                                  if (width(label, metaStyle) +
                                          SettingsProfileInstanceMetrics
                                              .achievementMetaGap >=
                                      constraints.maxWidth) {
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      spacing: SettingsProfileInstanceMetrics
                                          .gameMetaGap,
                                      children: [
                                        track,
                                        Text(label, style: metaStyle),
                                      ],
                                    );
                                  }
                                  return Row(
                                    spacing: SettingsProfileInstanceMetrics
                                        .achievementMetaGap,
                                    children: [
                                      Expanded(child: track),
                                      Text(label, style: metaStyle),
                                    ],
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                      if (reward != null && !stackReward) reward,
                    ],
                  ),
                  if (stackReward)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: reward,
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class ProfileAchievementReward extends StatelessWidget {
  const ProfileAchievementReward({
    super.key,
    required this.elementId,
    required this.amount,
    required this.unit,
    required this.locked,
  });
  final String elementId, amount, unit;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.achievement-reward',
      sourceNode: locked ? '23168:224947' : '23168:224933',
      rawName: 'Reward',
      variants: {'locked': locked.toString()},
      child: Opacity(
        opacity: locked
            ? SettingsProfileInstanceMetrics.achievementLockedRewardOpacity
            : 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: roles.surfaceContainerHighest,
            borderRadius: BorderRadiusDirectional.circular(
              SettingsProfileInstanceMetrics.achievementRewardRadius,
            ),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: SettingsProfileInstanceMetrics.achievementRewardStart,
              end: SettingsProfileInstanceMetrics.achievementRewardEnd,
              top: SettingsProfileInstanceMetrics.achievementRewardBlock,
              bottom: SettingsProfileInstanceMetrics.achievementRewardBlock,
            ),
            child: Wrap(
              spacing: SettingsProfileInstanceMetrics.achievementRewardGap,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: SettingsAccountInstanceColors.pointsContainer,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox.square(
                    dimension:
                        SettingsProfileInstanceMetrics.achievementRewardPlate,
                    child: Center(
                      child: AssetAppIcon(
                        AppIconId.crown,
                        size: SettingsProfileInstanceMetrics
                            .achievementRewardIcon,
                        color: SettingsAccountInstanceColors.pointsInk,
                        decorative: true,
                      ),
                    ),
                  ),
                ),
                Wrap(
                  spacing:
                      SettingsProfileInstanceMetrics.achievementRewardAmountGap,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      amount,
                      style:
                          SettingsProfileInstanceText.achievementRewardAmount(
                            persian: persian,
                          ).copyWith(color: roles.onSurfaceEmphasis),
                    ),
                    Text(
                      unit,
                      style: SettingsProfileInstanceText.achievementRewardUnit(
                        persian: persian,
                      ).copyWith(color: roles.onSurfaceBase),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
