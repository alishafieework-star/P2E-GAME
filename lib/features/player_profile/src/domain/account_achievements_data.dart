import 'account_menu_data.dart';

/// Read-only presentation data. Earned status/rewards are never inferred locally.
class AccountAchievementItem {
  const AccountAchievementItem({
    required this.id,
    required this.title,
    required this.earned,
    this.points,
    this.dateLabel,
    this.timeLabel,
    this.current,
    this.target,
    this.progress,
    this.progressUnit,
  });
  final String id, title;
  final bool earned;
  final int? points;
  final String? dateLabel, timeLabel, progressUnit;
  final int? current, target;
  final double? progress;
}

class AccountAchievementsData {
  const AccountAchievementsData({
    required this.sections,
    required this.items,
    this.game,
    this.earnedCount,
    this.totalCount,
    this.lockedCount,
    this.progress,
  });
  final List<String> sections;
  final List<AccountAchievementItem> items;
  final String? game;
  final int? earnedCount, totalCount, lockedCount;
  final double? progress;

  factory AccountAchievementsData.from(AccountMenuData data) {
    final order = _optional<List>(data, 'achievementSections') ?? const [];
    const supported = {'progress', 'earned', 'locked'};
    if (order.any((value) => value is! String || !supported.contains(value)) ||
        order.toSet().length != order.length) {
      throw const FormatException(
        'Unsupported or duplicate achievement section',
      );
    }
    final rawItems = _optional<List>(data, 'achievementItems') ?? const [];
    final items = <AccountAchievementItem>[];
    final ids = <String>{};
    for (final raw in rawItems) {
      if (raw is! Map<String, Object?>) {
        throw const FormatException('Invalid achievement item');
      }
      final id = _optional<String>(raw, 'id');
      final title = _optional<String>(raw, 'title');
      final earned = _optional<bool>(raw, 'earned');
      if (id == null ||
          id.trim().isEmpty ||
          !ids.add(id) ||
          title == null ||
          title.trim().isEmpty ||
          earned == null) {
        throw const FormatException(
          'Achievement requires unique id, title and explicit status',
        );
      }
      final current = _count(raw, 'current');
      final target = _count(raw, 'target');
      if (target != null && target == 0) {
        throw const FormatException('Invalid achievement current/target');
      }
      items.add(
        AccountAchievementItem(
          id: id,
          title: title,
          earned: earned,
          points: _count(raw, 'points'),
          dateLabel: _optional<String>(raw, 'earnedDateLabel'),
          timeLabel: _optional<String>(raw, 'earnedTimeLabel'),
          current: current,
          target: target,
          progress: _fraction(raw, 'progress'),
          progressUnit: _optional<String>(raw, 'progressUnit'),
        ),
      );
    }
    return AccountAchievementsData(
      sections: List.unmodifiable(order.cast<String>()),
      items: List.unmodifiable(items),
      game: _optional<String>(data, 'achievementGame'),
      earnedCount: _count(data, 'achievementCount'),
      totalCount: _count(data, 'achievementTotal'),
      lockedCount: _count(data, 'achievementLockedCount'),
      progress: _fraction(data, 'achievementProgress'),
    );
  }
}

T? _optional<T>(Map<String, Object?> data, String key) {
  final value = data[key];
  if (value == null) return null;
  if (value is! T) throw FormatException('Invalid achievement field: $key');
  return value as T;
}

int? _count(Map<String, Object?> data, String key) {
  final value = _optional<int>(data, key);
  if (value != null && value < 0) {
    throw FormatException('Negative achievement count: $key');
  }
  return value;
}

double? _fraction(Map<String, Object?> data, String key) {
  final value = _optional<num>(data, key)?.toDouble();
  if (value != null && (!value.isFinite || value < 0 || value > 1)) {
    throw FormatException('Invalid normalized achievement progress: $key');
  }
  return value;
}
