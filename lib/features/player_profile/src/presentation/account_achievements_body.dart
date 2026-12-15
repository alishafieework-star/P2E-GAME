import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/digits.dart';
import '../../../../shared/formatting/text_direction.dart';
import '../../../../shared/formatting/numbers.dart';
import '../domain/account_achievements_data.dart';
import 'widgets/profile_achievements_list.dart';

/// Level3 orchestration: domain records become locale-ready source slots.
class AccountAchievementsBody extends StatelessWidget {
  const AccountAchievementsBody({super.key, required this.data});
  final AccountAchievementsData data;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    String count(int value) => formatCount(value, languageCode: s.localeName);
    String label(String value) =>
        localizedDigits(value, languageCode: s.localeName);
    final earned = data.earnedCount;
    final total = data.totalCount;
    final locked = data.lockedCount;
    final progress = data.progress;
    final summary = earned != null && total != null
        ? s.accountAchievementSummaryV2(count(earned), count(total))
        : null;
    final headerSummary = earned != null && total != null
        ? s.accountFlowAchievementCount(count(earned), count(total))
        : null;
    final subtitle = [
      data.game == null ? null : isolatedServerText(data.game!),
      headerSummary,
    ].whereType<String>().toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
          elementId: 'account.achievements.heading',
          title: s.accountFlowAchievements,
          subtitle: subtitle.isEmpty ? null : subtitle.join(' · '),
        ),
        ProfileAchievementsList(
          order: data.sections,
          earnedLabel: earned == null
              ? s.accountFlowEarned
              : s.accountAchievementGroupV2(s.accountFlowEarned, count(earned)),
          lockedLabel: locked == null
              ? s.accountFlowLocked
              : s.accountAchievementGroupV2(s.accountFlowLocked, count(locked)),
          emptyLabel: s.accountFlowEmpty,
          progressTitle: s.accountFlowAchievementProgress,
          progressSummary: summary,
          progressPercent: progress == null
              ? null
              : label(
                  NumberFormat.percentPattern(s.localeName).format(progress),
                ),
          progress: progress,
          entries: [
            for (final item in data.items)
              (
                id: item.id,
                title: label(item.title),
                earned: item.earned,
                status: s.accountAchievementUnlockedV2,
                date: item.dateLabel == null ? null : label(item.dateLabel!),
                time: item.timeLabel == null ? null : label(item.timeLabel!),
                reward: item.points == null ? null : count(item.points!),
                rewardUnit: s.homePointsUnit,
                progress: item.progress,
                progressLabel: item.current != null && item.target != null
                    ? [
                        // The fraction keeps current-then-target left to
                        // right in every language (Figma FA 21061:172056).
                        '\u2066${s.accountAchievementFractionV2(count(item.current!), count(item.target!))}\u2069',
                        if (item.progressUnit case final unit?)
                          isolatedServerText(unit),
                      ].join(' ')
                    : item.progress == null
                    ? null
                    : label(
                        NumberFormat.percentPattern(s.localeName)
                            .format(item.progress!),
                      ),
              ),
          ],
        ),
      ],
    );
  }
}
