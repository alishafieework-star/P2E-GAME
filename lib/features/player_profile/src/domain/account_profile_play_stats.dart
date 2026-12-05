import 'account_menu_data.dart';

enum ProfilePlayRange { thisWeek, thisMonth, allTime }

enum ProfilePlayCategory { action, puzzle, sports, casual }

typedef ProfilePlayCategoryTime = ({
  ProfilePlayCategory category,
  int minutes,
  double? ringFraction,
});

typedef ProfilePlaySample = ({
  ProfilePlayRange range,
  int? totalMinutes,
  int? gamesPlayed,
  double? winRate,
  int? bestStreakDays,
  List<ProfilePlayCategoryTime> categories,
});

final class AccountProfilePlayStats {
  const AccountProfilePlayStats._(this.defaultRange, this.ranges);

  final ProfilePlayRange defaultRange;
  final List<ProfilePlaySample> ranges;

  static AccountProfilePlayStats? read(Object? raw) {
    if (raw == null) return null;
    if (raw is! AccountMenuData || raw['ranges'] is! List) {
      throw const FormatException('Invalid profile play stats');
    }
    final items = raw['ranges']! as List;
    if (items.isEmpty && raw['defaultRange'] == null) return null;
    final selection = _variant(ProfilePlayRange.values, raw['defaultRange']);
    final seen = <ProfilePlayRange>{};
    final ranges = <ProfilePlaySample>[
      for (final item in items) _readRange(item, seen),
    ];
    if (!seen.contains(selection)) {
      throw const FormatException('Profile play stats default range absent');
    }
    return AccountProfilePlayStats._(selection, List.unmodifiable(ranges));
  }

  static ProfilePlaySample _readRange(Object? raw, Set<ProfilePlayRange> seen) {
    if (raw is! AccountMenuData) {
      throw const FormatException('Invalid profile play range');
    }
    final range = _variant(ProfilePlayRange.values, raw['id']);
    if (!seen.add(range)) throw const FormatException('Repeated play range');
    final winRate = raw['winRate'];
    if (winRate != null &&
        (winRate is! num || !winRate.isFinite || winRate < 0 || winRate > 1)) {
      throw const FormatException('Invalid profile win rate');
    }
    final categories = raw['categories'] ?? const [];
    if (categories is! List) throw const FormatException('Invalid play legend');
    final categoryKeys = <ProfilePlayCategory>{};
    return (
      range: range,
      totalMinutes: _count(raw['totalMinutes']),
      gamesPlayed: _count(raw['gamesPlayed']),
      winRate: (winRate as num?)?.toDouble(),
      bestStreakDays: _count(raw['bestStreakDays']),
      categories: List.unmodifiable([
        for (final item in categories) _readCategory(item, categoryKeys),
      ]),
    );
  }

  static ProfilePlayCategoryTime _readCategory(
    Object? raw,
    Set<ProfilePlayCategory> seen,
  ) {
    if (raw is! AccountMenuData) {
      throw const FormatException('Invalid play category');
    }
    final category = _variant(ProfilePlayCategory.values, raw['id']);
    final minutes = _count(raw['minutes']);
    if (!seen.add(category) || minutes == null) {
      throw const FormatException('Repeated or incomplete play category');
    }
    final ring = raw['ringFraction'];
    if (ring != null &&
        (ring is! num || !ring.isFinite || ring < 0 || ring > 1)) {
      throw const FormatException('Invalid profile play ring fraction');
    }
    return (
      category: category,
      minutes: minutes,
      ringFraction: (ring as num?)?.toDouble(),
    );
  }

  static T _variant<T extends Enum>(List<T> supported, Object? key) {
    for (final value in supported) {
      if (value.name == key) return value;
    }
    throw const FormatException('Unsupported profile play stats variant');
  }

  static int? _count(Object? value) {
    if (value == null) return null;
    if (value is! int || value < 0) {
      throw const FormatException('Invalid play count');
    }
    return value;
  }
}
