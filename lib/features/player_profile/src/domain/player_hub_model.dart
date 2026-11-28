/// Supported profile modules; unknown server selections fail closed.
enum PlayerHubKind {
  stats,
  recent,
  achievements,
  community,
  moreGames,
  rating,
  reviewAccepted,
  installed,
}

final class PlayerHubPage {
  const PlayerHubPage({
    required this.accountId,
    required this.username,
    required this.memberSince,
    required this.sections,
    required this.levels,
    this.playtimeGame,
  });
  final String accountId, username, memberSince;
  final List<PlayerHubSection> sections;
  final List<PlayerHubItem> levels;
  final PlayerHubItem? playtimeGame;
}

final class PlayerHubSection {
  const PlayerHubSection({
    required this.id,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.items,
  });
  final String id, title, subtitle;
  final PlayerHubKind kind;
  final List<PlayerHubItem> items;
}

enum PlayerHubBadge { summary, medal, arc }

enum PlayerHubRarity { neutral, uncommon, rare }

final class PlayerHubItem {
  const PlayerHubItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.caption,
    required this.value,
    required this.progress,
    this.icon,
    this.cover,
    this.nextLabel = '',
    this.nextValue = '',
    this.progressLabel = '',
    this.actionCaption = '',
    this.badge = PlayerHubBadge.medal,
    this.rarity = PlayerHubRarity.neutral,
    this.rank = 0,
    this.screenshots = const [],
  });
  final String id, title, subtitle, caption, value;
  final double progress;
  final Uri? icon, cover;
  final String nextLabel, nextValue;
  final String progressLabel, actionCaption;
  final PlayerHubBadge badge;
  final PlayerHubRarity rarity;
  final int rank;
  final List<Uri> screenshots;
}
