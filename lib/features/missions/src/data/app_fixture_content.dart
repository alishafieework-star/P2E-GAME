/// Development payloads for the source Apps states. No renderer fallback.
Map<String, Object?> appFixtureContent(
  String id,
  String? media, {
  required bool detail,
  required String state,
}) {
  String art(String file) => '${media ?? ''}/missions/$file';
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
  final partner =
      id == 'app-installed' || id == 'app-pending' || id == 'app-downloading';
  final taxi = id == 'app-quick-taxi';
  final fit = id == 'app-fitsteps';
  final music = id == 'app-web';
  final downloading = state == 'downloading';
  final panels = partner
      ? [
          panel(
            'Install Partner App',
            state == 'cancelled'
                ? 'Download cancelled'
                : state == 'failed'
                ? 'Download failed'
                : detail
                ? 'Installed through MyGame · 30 Oct'
                : 'Installed through MyGame · step 1 of 4',
            state == 'cancelled' || state == 'failed'
                ? 'Download to continue'
                : detail
                ? 'Ready to claim'
                : 'Step reward',
            20,
            0,
            state == 'cancelled' || state == 'failed' ? 0 : 1,
          ),
          panel(
            'Open the app and sign in with MyGame',
            downloading
                ? 'Unlocks after install'
                : 'Waiting for Partner App to confirm',
            detail
                ? 'Usually minutes · up to 48 h'
                : 'Next: sign up · 3 steps left',
            30,
            5,
            downloading ? 0 : .6,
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
        ]
      : [
          if (taxi)
            panel(
              'Sign up for Quick Taxi',
              '1 retry left · use this phone and account',
              '2 steps left',
              50,
              10,
              0,
            )
          else if (fit)
            panel(
              '3 steps · no download',
              'Walk 10k steps',
              'Available now',
              150,
              20,
            )
          else if (music)
            panel(
              'Install step not available',
              'Sign up is still available',
              'Remaining',
              60,
              0,
            )
          else
            panel(
              '3 steps · download right here',
              'Steps unlock after install',
              '120 / 1,000 spots',
              250,
              40,
            ),
        ];
  return {
    'subtitle': detail && partner
        ? '4 steps · up to +200 pts'
        : switch (id) {
            'app-installed' => 'Installed through MyGame · step 1 of 4',
            'app-pending' || 'app-downloading' => 'Food delivery · Partner Co.',
            'app-quick-taxi' => 'Taxi booking · web app',
            'app-fitsteps' => 'Web app · opens inside MyGame',
            'app-web' => 'You had this app before joining',
            _ => 'Reading · BookClub',
          },
    'pageSubtitle': partner
        ? 'Food delivery · Partner Co. · 38 MB'
        : switch (id) {
            'app-quick-taxi' => 'Taxi booking · web app',
            'app-fitsteps' => 'Web app · opens inside MyGame',
            'app-web' => 'Music · web app',
            _ => 'Reading · BookClub · 38 MB',
          },
    'iconUrl': art(
      partner
          ? 'partner.png'
          : taxi
          ? 'app_taxi.svg'
          : fit
          ? 'app_fitsteps.svg'
          : music
          ? 'app_music.svg'
          : 'app_reader.svg',
    ),
    if (!detail &&
        (id == 'app-pending' || taxi || (!fit && !music && !partner))) ...{
      'badgeLabel': id == 'app-pending'
          ? 'Pending'
          : taxi
          ? 'Not confirmed'
          : '38 MB',
      'badgeKind': id == 'app-pending'
          ? 'timer'
          : taxi
          ? 'warning'
          : 'download',
    },
    'panels': !detail && id == 'app-pending' ? [panels[1]] : panels,
    if (detail)
      'sections': [
        {
          'title': 'About this app',
          'rows': [
            {
              'label': 'Developer',
              'value': partner
                  ? 'Partner Co.'
                  : taxi
                  ? 'Quick Taxi'
                  : fit
                  ? 'FitSteps'
                  : music
                  ? 'Music Box'
                  : 'BookClub',
            },
            {'label': 'Version', 'value': '2.4'},
            {
              'label': 'Size',
              'value': taxi || fit || music ? 'Web app' : '38 MB',
            },
            {'label': 'Steps', 'value': partner ? '4' : '3'},
          ],
        },
        {
          'title': 'How it works',
          'presentation': 'instructions',
          'instructions': [
            {
              'kind': 'download',
              'text': 'Download right here or open the web app',
            },
            {'kind': 'verified', 'text': 'Each step pays on its own'},
            {'kind': 'time', 'text': 'Partner steps confirm within 48 hours'},
          ],
        },
      ],
  };
}
