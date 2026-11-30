import 'survey_fixture_content.dart';

/// Source copy for the development-only Mission HTTP handler (D-197).
/// These are payloads, never fallback content in the renderer.
Map<String, Object?> missionFixtureContent(String id, String? media) {
  String art(String file) =>
      '${media?.replaceAll(RegExp(r'/+$'), '') ?? ''}/missions/$file.png';
  Map<String, Object?> panel(
    String title,
    String description,
    String note,
    int points,
    int tokens, [
    double? progress,
  ]) => {
    'title': title,
    'description': description,
    'note': note,
    'rewardPoints': points,
    'rewardTokens': tokens,
    'progress': ?progress,
  };
  Map<String, Object?> section(
    String title,
    List<List<String>> rows, [
    List<String> paragraphs = const [],
  ]) => {
    'title': title,
    'rows': [
      for (final row in rows) {'label': row[0], 'value': row[1]},
    ],
    'paragraphs': paragraphs,
  };
  switch (id) {
    case 'task-railway':
      return {
        'heading': 'Railway Canyon',
        'subtitle': '2 missions · played today',
        'iconUrl': art('railway'),
        'panels': [
          {
            ...panel(
              'Railway Canyon Master',
              'Quest · Score 1,000 in one game',
              'Step 3 of 5 · ends in 10h',
              300,
              80,
              .4,
            ),
            'action': {'intent': 'open', 'targetId': 'quest:railway_canyon'},
          },
          panel(
            'Score 500 in Railway Canyon',
            'Daily · resets in 6h 12m',
            '320 / 500 score',
            40,
            15,
            .64,
          ),
          panel(
            'Play Railway Canyon 5 times',
            'Weekly',
            '3 / 5 games',
            60,
            25,
            .6,
          ),
        ],
      };
    case 'task-wait':
      return {
        'heading': 'Instagram',
        'subtitle': 'Meta',
        'subtitleMark': '®',
        'badgeLabel': 'Apps',
        'badgeKind': 'apps',
        'iconUrl': art('partner'),
        'description': 'Install Partner App',
        'note': 'Usually minutes · up to 48 h',
        'rewardTokens': 5,
        'panels': [
          panel(
            'Install Partner App',
            'One-Time. Partner App is confirming your install',
            'Usually minutes · up to 48 h',
            30,
            5,
            1,
          ),
        ],
      };
    case 'task-ready':
    case 'task-letter':
      return {
        'heading': 'Letter Burp',
        'subtitle': '1 mission · ready to claim',
        'iconUrl': art('letter_burp'),
        'description': 'Finish 5 Letter Burp levels',
        'note': 'Completed',
        'rewardPoints': 60,
        'rewardTokens': 25,
        'panels': [
          panel(
            'Finish 5 Letter Burp levels',
            'Weekly · claim before Mon 00:00',
            'Completed',
            60,
            25,
            1,
          ),
        ],
      };
    case 'task-offer':
      return {
        'heading': '8 Ball Pool',
        'subtitle': 'New this week',
        'iconUrl': art('pool'),
        'description': 'Score 200 in 8 Ball Pool',
        'note': '0 / 200 score',
        'rewardTokens': 20,
        'panels': [
          panel(
            'Score 200 in 8 Ball Pool',
            'Weekly',
            '0 / 200 score',
            50,
            20,
            0,
          ),
        ],
      };
    case 'app-installed':
    case 'app-downloadable':
    case 'app-downloading':
    case 'app-failed':
    case 'app-cancelled':
    case 'app-update':
      return {
        'subtitle': 'Food delivery · Partner Co.',
        'iconUrl': art('partner'),
        'description': 'Install Partner App',
        'note': 'Installed through MyGame · step 1 of 4',
        'rewardPoints': 20,
        'rewardTokens': 5,
        'panels': [
          panel(
            'Install Partner App',
            id == 'app-downloading'
                ? 'Downloading · 17 / 38 MB'
                : 'Installed through MyGame · 30 Oct',
            id == 'app-downloading' ? 'Keep MyGame open' : 'Ready to claim',
            20,
            5,
            id == 'app-downloading' ? .45 : 1,
          ),
          panel(
            'Open the app and sign in with MyGame',
            'Waiting for Partner App to confirm',
            'Usually minutes · up to 48 h',
            30,
            5,
            .72,
          ),
          panel(
            'Sign up for an account',
            'Do this in the app',
            'Confirms within 48 h',
            50,
            10,
            0,
          ),
          panel(
            'Reach level 5 in rewards club',
            'Tracked by the app',
            '0 / 5 levels',
            100,
            20,
            0,
          ),
        ],
        'sections': [
          section('About this app', [
            ['Developer', 'Partner Co.'],
            ['Version', '2.4'],
            ['Size', '38 MB'],
            ['Steps', '4'],
          ]),
          section('How it works', [], [
            'Download right here or open the web app',
            'Each step pays on its own',
            'Partner steps confirm within 48 hours',
          ]),
        ],
      };
    case 'app-web':
      return {
        'subtitle': 'You had this app before joining',
        'description': 'Install step not available',
        'note': 'Sign up is still available',
        'rewardTokens': 5,
        'rewardPoints': 60,
        'panels': [
          panel(
            'Install step not available',
            'Sign up is still available',
            'Remaining',
            60,
            5,
          ),
        ],
      };
    case 'qa-ended':
      return {
        'subtitle': 'Ended 2 weeks ago',
        'iconUrl': art('dome'),
        'panels': [
          panel(
            '2 reports · both confirmed',
            'Paid 30 Oct',
            'Earned',
            110,
            5,
            1,
          ),
        ],
      };
    case 'qa-partner':
      return {
        ...missionFixtureContent('qa-open', media),
        'subtitle': 'Partner Co. · iOS + Android',
        'iconUrl': art('partner'),
        'panels': [
          panel(
            'Test sign up and payment screens',
            'Up to 5 bugs',
            '4 / 30 spots left',
            60,
            10,
            .8667,
          ),
        ],
      };
    case 'qa-open':
    case 'qa-full':
      final full = id == 'qa-full';
      return {
        'subtitle': 'Nova Games · Android',
        'pageSubtitle': full
            ? 'Darkmatter · Android 0.9.3 · 120 MB'
            : 'Nova Games · Android 0.9.3 · 120 MB',
        'badgeLabel': full ? 'Full' : '',
        'iconUrl': art(full ? 'railway_ui' : 'crab'),
        'description': full
            ? 'New menus and level screens'
            : 'Find crashes and stuck levels',
        'note': full
            ? 'All 40 spots taken · budget used'
            : 'Up to 10 bugs · ends in 2 days',
        'rewardPoints': full ? 50 : 40,
        'rewardTokens': full ? 0 : 5,
        'panels': [
          panel(
            full
                ? 'New menus and level screens'
                : 'Find crashes and stuck levels',
            full
                ? 'All 40 spots taken · budget used'
                : 'Up to 10 bugs · ends in 2 days',
            full ? 'Minimum reward' : '12 / 50 spots left',
            full ? 50 : 40,
            full ? 0 : 5,
            full ? null : .76,
          ),
        ],
        'sections': [
          {
            ...section('How you earn', [
              ['Minimum reward', full ? '+50 pts' : '+40 pts'],
              [
                'Each confirmed bug',
                full ? 'at least +30 pts' : 'at least +25 pts',
              ],
              if (!full) ['Critical or important bug', 'bonus by developer'],
              if (!full) ['Finishing bonus', '+5 T'],
              ['Max confirmed bugs paid', full ? '8' : '10'],
            ]),
            'presentation': 'receipt',
            'rewardLabel': 'Guaranteed max',
            'reward': '290 pts',
          },
          {
            'title': 'What to test',
            'presentation': 'instructions',
            'instructions': [
              for (final text
                  in full
                      ? [
                          'New menus and level select screens',
                          'Text and buttons on small phones',
                        ]
                      : [
                          'Play levels 21 to 40 of the new pack',
                          'Try pause, resume and losing connection mid-level',
                          'Check rewards after finishing each level',
                        ])
                {'kind': 'check', 'text': text},
            ],
          },
          if (!full)
            {
              'title': 'Rules',
              'presentation': 'instructions',
              'instructions': [
                {
                  'kind': 'warning',
                  'text': 'One account per device. Emulators are rejected.',
                },
                {
                  'kind': 'warning',
                  'text': 'Duplicates count toward the minimum only',
                },
                {
                  'kind': 'privacy',
                  'text': 'Don’t share the build outside the platform',
                },
              ],
            },
          if (!full)
            section('Who can join', [
              ['Device', 'Android 10+'],
              ['Account level', 'Level 5+'],
              ['Spots', '12 / 50 left'],
            ]),
        ],
      };
    case 'survey-short':
    case 'survey-long':
    case 'survey-review':
    case 'survey-ideas':
    case 'survey-mobile':
    case 'survey-full':
      return surveyFixtureContent(id, art);
    case 'task-play':
    case 'task-claim':
      return {
        'heading': 'Daily missions',
        'subtitle': '3 missions · 1 ready',
        'iconUrl': art('platform_daily').replaceFirst('.png', '.svg'),
        'panels': [
          panel('Log in today', 'Ready to claim', 'Completed', 20, 5, 1),
          panel('Spin the Lucky Wheel', 'Free spin', '0 / 1 spin', 0, 0, 0),
          {
            ...panel(
              'Play any 3 games',
              'Any game counts',
              '2 / 3 games',
              30,
              5,
              2 / 3,
            ),
            'action': {'intent': 'open', 'targetId': 'games'},
          },
        ],
      };
    case 'task-quest':
      return {
        'heading': 'New player journey',
        'subtitle': '3 steps · ends in 12 days',
        'iconUrl': art('platform_quest').replaceFirst('.png', '.svg'),
      };
    case 'task-streak':
      return {
        'heading': 'Login streak',
        'subtitle': 'Weekly mission',
        'iconUrl': art('platform_weekly').replaceFirst('.png', '.svg'),
        'panels': [
          panel(
            'Log in 7 days in a row',
            'Keep your streak going',
            '4 / 7 days',
            100,
            20,
            4 / 7,
          ),
        ],
      };
    case 'task-invite':
    case 'task-shop':
    case 'task-profile':
      return {
        'heading': 'One-time missions',
        'subtitle': '3 missions',
        'iconUrl': art('platform_once').replaceFirst('.png', '.svg'),
        'panels': [
          panel(
            'Invite 3 friends',
            'They sign up and play one game',
            '1 / 3 friends',
            150,
            30,
            1 / 3,
          ),
          {
            ...panel(
              'Complete your profile',
              'Add avatar, birthday and city',
              '2 / 3 steps',
              50,
              0,
              2 / 3,
            ),
            'action': {'intent': 'open', 'targetId': 'profile'},
          },
          {
            ...panel(
              'Buy any Coin pack',
              'Ends with the campaign',
              '0 / 1 pack',
              80,
              20,
              0,
            ),
            'action': {'intent': 'open', 'targetId': 'shop'},
          },
        ],
      };
    case 'task-claimed':
      return {
        'heading': 'Claimed today',
        'subtitle': 'Back after the daily reset',
        'panels': [
          panel('Turn on notifications', 'Done 09:10', 'Claimed', 30, 0, 1),
        ],
      };
    case 'campaign':
      return {
        'iconUrl': art('campaign'),
        'rewardPoints': 1500,
        'description': 'Hero Electro Wizard is even more stunning than before! Activate his Hero ability to stun nearby enemies with twin beams of shocking proportions.',
        'rows': [
          {'label': 'Time left', 'value': '6 days'},
          {'label': 'Joined', 'value': '14,340 players'},
          {'label': 'Game', 'value': 'Clash of Clans'},
        ],
        'panels': [
          panel('Play 3 rounds of Clash of Clans', '0 of 3', '', 300, 5, 0),
          panel('Finish a round without losing', '0 of 1', '', 450, 5, 0),
          panel('Reach the weekly top 50', '0 of 1', '', 750, 5, 0),
        ],
        'sections': [
          {
            ...section('', [
              ['Steps', '3'],
            ]),
            'presentation': 'receipt',
            'rewardLabel': 'Total reward',
            'reward': '1,500 pts',
            'rewardCashIrr': 20000,
          },
        ],
      };
    default:
      return {};
  }
}
