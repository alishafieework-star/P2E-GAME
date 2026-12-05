/// The authenticated development endpoint supplies the recorded time totals.
Map<String, Object?> profilePlayStatsFixture({required bool alternate}) {
  const week = {
    'id': 'thisWeek',
    'totalMinutes': 750,
    'gamesPlayed': 9,
    'winRate': .58,
    'bestStreakDays': 6,
    'categories': [
      {'id': 'action', 'minutes': 285, 'ringFraction': .85},
      {'id': 'puzzle', 'minutes': 180, 'ringFraction': .536842},
      {'id': 'sports', 'minutes': 150, 'ringFraction': .447368},
      {'id': 'casual', 'minutes': 135, 'ringFraction': .402631},
    ],
  };
  const month = {
    'id': 'thisMonth',
    'totalMinutes': 2340,
    'gamesPlayed': 21,
    'winRate': .51,
    'bestStreakDays': 8,
    'categories': [
      {'id': 'action', 'minutes': 960, 'ringFraction': .7},
      {'id': 'puzzle', 'minutes': 600, 'ringFraction': .62},
      {'id': 'sports', 'minutes': 480, 'ringFraction': .52},
      {'id': 'casual', 'minutes': 300, 'ringFraction': .36},
    ],
  };
  const allTime = {
    'id': 'allTime',
    'totalMinutes': 5520,
    'gamesPlayed': 103,
    'winRate': .62,
    'bestStreakDays': 11,
    'categories': [
      {'id': 'action', 'minutes': 2400, 'ringFraction': .92},
      {'id': 'puzzle', 'minutes': 1440, 'ringFraction': .68},
      {'id': 'sports', 'minutes': 960, 'ringFraction': .54},
      {'id': 'casual', 'minutes': 720, 'ringFraction': .47},
    ],
  };
  return alternate
      ? {
          'defaultRange': 'allTime',
          'ranges': [
            {
              'id': 'allTime',
              'totalMinutes': 45,
              'gamesPlayed': 2,
              'categories': [
                {'id': 'puzzle', 'minutes': 45, 'ringFraction': 1.0},
              ],
            },
            {'id': 'thisWeek', 'gamesPlayed': 0},
          ],
        }
      : {
          'defaultRange': 'thisWeek',
          'ranges': [week, month, allTime],
        };
}
