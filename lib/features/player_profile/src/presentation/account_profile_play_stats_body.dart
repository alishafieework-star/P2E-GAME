import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/digits.dart';
import '../../../../shared/formatting/numbers.dart';
import '../domain/account_profile_play_stats.dart';
import 'widgets/profile_play_stats.dart';

class AccountProfilePlayStatsBody extends StatefulWidget {
  const AccountProfilePlayStatsBody({super.key, required this.stats});
  final AccountProfilePlayStats stats;

  @override
  State<AccountProfilePlayStatsBody> createState() => _PlayStatsState();
}

class _PlayStatsState extends State<AccountProfilePlayStatsBody> {
  ProfilePlayRange? _choice;

  @override
  void didUpdateWidget(covariant AccountProfilePlayStatsBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.stats.ranges.any((row) => row.range == _choice)) _choice = null;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final stats = widget.stats;
    final range = _choice ?? stats.defaultRange;
    final active = stats.ranges.firstWhere((item) => item.range == range);
    String digits(String value) =>
        localizedDigits(value, languageCode: s.localeName);
    final hours = NumberFormat.decimalPattern(s.localeName)
      ..maximumFractionDigits = 1;
    final winRate = NumberFormat.percentPattern(s.localeName);
    String time(int minutes) => s.accountProfilePlayTimeV2(
      formatCount(minutes ~/ 60, languageCode: s.localeName),
      digits((minutes % 60).toString().padLeft(2, '0')),
    );
    String rangeLabel(ProfilePlayRange value) => switch (value) {
      ProfilePlayRange.thisWeek => s.accountProfilePlayWeekV2,
      ProfilePlayRange.thisMonth => s.accountProfilePlayMonthV2,
      ProfilePlayRange.allTime => s.accountProfilePlayAllV2,
    };
    String categoryLabel(ProfilePlayCategory value) => switch (value) {
      ProfilePlayCategory.action => s.accountProfilePlayActionV2,
      ProfilePlayCategory.puzzle => s.accountProfilePlayPuzzleV2,
      ProfilePlayCategory.sports => s.accountProfilePlaySportsV2,
      ProfilePlayCategory.casual => s.accountProfilePlayCasualV2,
    };
    return ProfilePlayStats(
      title: s.accountProfilePlayStatsV2,
      total: active.totalMinutes == null
          ? null
          : s.accountProfilePlayTotalHoursV2(
              digits(hours.format(active.totalMinutes! / 60)),
            ),
      totalLabel: s.accountProfilePlayTotalV2,
      emptyLabel: s.accountFlowEmpty,
      filters: [
        for (final item in stats.ranges)
          (
            kind: ProfilePlayFilterKind.values.byName(item.range.name),
            label: rangeLabel(item.range),
            selected: item.range == range,
            onPressed: () => setState(() => _choice = item.range),
          ),
      ],
      legend: [
        for (final item in active.categories)
          (
            swatch: ProfilePlaySwatch.values.byName(item.category.name),
            label: categoryLabel(item.category),
            value: time(item.minutes),
            ringFraction: item.ringFraction,
          ),
      ],
      highlights: [
        if (active.gamesPlayed case final played?)
          (
            label: s.accountProfilePlayGamesV2,
            value: formatCount(played, languageCode: s.localeName),
          ),
        if (active.winRate case final rate?)
          (
            label: s.accountProfilePlayWinV2,
            value: digits(winRate.format(rate)),
          ),
        if (active.bestStreakDays case final days?)
          (
            label: s.accountProfilePlayStreakV2,
            value: digits(s.accountProfilePlayDaysV2(days)),
          ),
      ],
    );
  }
}
