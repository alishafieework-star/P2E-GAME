import 'account_menu_data.dart';
import 'account_profile_play_stats.dart';

/// Server-selected rows; counts never depend on the number of loaded games.
class AccountProfileSummaryData {
  const AccountProfileSummaryData({
    required this.achievementRows,
    required this.accountRows,
    this.earned,
    this.total,
    this.installed,
    this.progress,
    this.next,
    this.playStats,
  });

  final List<String> achievementRows, accountRows;
  final int? earned, total, installed;
  final double? progress;
  final String? next;
  final AccountProfilePlayStats? playStats;

  factory AccountProfileSummaryData.from(AccountMenuData data) {
    List<String> rows(String key, Set<String> supported) {
      final raw = data[key];
      if (raw == null) return const [];
      if (raw is! List ||
          raw.any((value) => value is! String || !supported.contains(value)) ||
          raw.toSet().length != raw.length) {
        throw FormatException('Invalid Profile composition: $key');
      }
      return List.unmodifiable(raw.cast<String>());
    }

    int? count(String key) {
      final value = data[key];
      if (value == null) return null;
      if (value is! int || value < 0) {
        throw FormatException('Invalid Profile count: $key');
      }
      return value;
    }

    final progress = data['achievementProgress'];
    if (progress != null &&
        (progress is! num ||
            !progress.isFinite ||
            progress < 0 ||
            progress > 1)) {
      throw const FormatException('Invalid Profile achievement fraction');
    }
    final next = data['nextAchievement'];
    if (next != null && next is! String) {
      throw const FormatException('Invalid next achievement');
    }
    return AccountProfileSummaryData(
      achievementRows: rows('profileAchievementRows', {'earned', 'next'}),
      accountRows: rows('profileAccountRows', {
        'games',
        'wallet',
        'privacy',
        'settings',
      }),
      earned: count('achievementCount'),
      total: count('achievementTotal'),
      installed: count('installedGameCount'),
      progress: (progress as num?)?.toDouble(),
      next: next as String?,
      playStats: AccountProfilePlayStats.read(data['profilePlayStats']),
    );
  }
}
