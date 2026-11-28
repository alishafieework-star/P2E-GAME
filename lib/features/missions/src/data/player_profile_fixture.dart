/// Development payload for the owner-authorized outgoing HTML Profile page.
Map<String, Object?> playerProfileFixture({
  required String accountId,
  required int coins,
  required String? media,
  int? stars,
  bool dismissed = false,
}) {
  final base = media?.replaceAll(RegExp(r'/+$'), '') ?? '';
  Map<String, Object?> item(
    String id,
    String title, {
    String subtitle = '',
    String caption = '',
    String value = '',
    double progress = 0,
    String? icon,
    String? cover,
    String nextLabel = '',
    String nextValue = '',
    String progressLabel = '',
    String actionCaption = '',
    String badge = 'medal',
    String rarity = 'neutral',
    int rank = 0,
    List<String> screenshots = const [],
  }) => {
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'caption': caption,
    'value': value,
    'progress': progress,
    'icon': icon == null ? null : '$base/home/$icon',
    'cover': cover == null ? null : '$base/home/$cover',
    'nextLabel': nextLabel,
    'nextValue': nextValue,
    'progressLabel': progressLabel,
    'actionCaption': actionCaption,
    'badge': badge,
    'rarity': rarity,
    'rank': rank,
    'screenshots': [for (final path in screenshots) '$base$path'],
  };
  Map<String, Object?> section(
    String id,
    String kind,
    String title,
    List<Map<String, Object?>> items, {
    String subtitle = '',
  }) => {
    'id': id,
    'kind': kind,
    'title': title,
    'subtitle': subtitle,
    'items': items,
  };
  return {
    'accountId': accountId,
    'username': 'Alex',
    'memberSince': 'Member since Oct 2026',
    'playtimeGame': item(
      'eight_ball_pool',
      '8 Ball Pool',
      icon: 'quest_icon_2.png',
    ),
    'levels': [
      for (final (index, level) in [
        ('On your way', '0'),
        ('Rookie', '1'),
        ('Dabbler', '3'),
        ('Hobbyist', '10'),
        ('Enthusiast', '20'),
        ('Devotee', '40'),
        ('Fanatic', '60'),
        ('Expert', '100'),
        ('Prodigy', '300'),
        ('Champion', '500'),
        ('Mastermind', '750'),
        ('Legend', '1000'),
        ('Grandmaster', '1500'),
      ].indexed)
        item(
          'level-$index',
          level.$1,
          subtitle: index == 0 ? 'The crowd goes wild!!' : '${level.$2} Hour',
          caption: index == 0 ? 'Minute' : 'Hour',
          value: index == 0 ? '59' : level.$2,
          rank: index,
          progress: index == 0 ? 59 / 60 : 0,
          nextLabel: index == 0 ? 'Next: Rookie' : '',
          nextValue: index == 0 ? '1 hour' : '',
        ),
    ],
    'sections': [
      section('stats', 'stats', '', [
        item('level', 'Level reached', value: '11'),
        item('coins', 'Coins', value: '$coins'),
      ]),
      section('recent', 'recent', 'Recently played games', [
        item(
          'monopoly',
          'MONOPOLY',
          subtitle: 'Marmalade Game',
          caption: '2h ago',
          progressLabel: 'Daily quest progress',
          value: '2/3',
          actionCaption: 'Level 14',
          progress: 2 / 3,
          icon: 'monopoly_icon.png',
          cover: 'monopoly_banner.jpg',
        ),
      ]),
      section('achievements', 'achievements', 'Unlock your next achievement', [
        item(
          'summary',
          '11/44',
          subtitle: 'Achievements',
          value: '11/44',
          caption: '25% earned',
          badge: 'summary',
        ),
        item(
          '1000',
          'Score 1000',
          subtitle: 'Score at least 1000 points',
          value: '1000',
          caption: 'Uncommon',
          rarity: 'uncommon',
        ),
        item(
          '100m',
          'Leap 100m',
          subtitle: 'Leap at least 100m',
          value: '100m',
          caption: 'Rare',
          badge: 'arc',
          rarity: 'rare',
        ),
        item(
          '750',
          'Score 750',
          subtitle: 'Score at least 750 points',
          value: '750',
          caption: 'Uncommon',
          rarity: 'uncommon',
        ),
        item(
          '500',
          'Score 500',
          subtitle: 'Score at least 500 points',
          value: '500',
          caption: 'Uncommon',
          rarity: 'uncommon',
        ),
      ], subtitle: 'For Alex'),
      section('community', 'community', 'Community posts', [
        item(
          'write',
          'Join the community',
          subtitle:
              'Ask your first question or teach others a trick you know..',
        ),
      ], subtitle: 'Share gaming tips and ask questions'),
      section('more', 'moreGames', 'More of your games', [
        item(
          'eight_ball_pool',
          '8 Ball Pool',
          caption: 'Last played: 2 days ago',
          icon: 'quest_icon_2.png',
        ),
        item(
          'chess',
          'Chess',
          caption: 'Last played: 33 weeks ago',
          icon: 'chess.jpg',
        ),
      ]),
      if (!dismissed)
        section(
          'review',
          stars == null ? 'rating' : 'reviewAccepted',
          'Share your experience',
          [
            stars == null
                ? item(
                    'nine_kings',
                    '9 Kings',
                    subtitle: 'Reviews are public and show your username..',
                    icon: 'nine_kings.jpg',
                  )
                : item(
                    'nine_kings',
                    'Thanks for your review!!',
                    subtitle: '$stars stars for 9 Kings saved..',
                  ),
          ],
          subtitle: 'Your review helps others find the right game',
        ),
      section('installed', 'installed', 'Recently installed', [
        item(
          'clash_royal',
          'Clash Royale',
          subtitle: 'Supercell · Card',
          caption: '100M+',
          value: '4.7',
          icon: 'quest_icon_1.png',
          cover: 'hero_background.jpg',
          screenshots: [
            '/home/hero_background.jpg',
            '/profile/gallery_event.jpg',
          ],
        ),
      ]),
    ],
  };
}
