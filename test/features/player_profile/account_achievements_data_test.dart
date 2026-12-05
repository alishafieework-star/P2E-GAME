import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/account_achievements_data.dart';

Map<String, Object?> _data() => {
  'achievementSections': ['progress', 'earned', 'locked'],
  'achievementGame': 'Source fixture game',
  'achievementCount': 11,
  'achievementTotal': 44,
  'achievementLockedCount': 33,
  'achievementProgress': .25,
  'achievementItems': <Map<String, Object?>>[
    {
      'id': 'earned',
      'title': 'Earned fixture',
      'earned': true,
      'points': 2000,
      'earnedDateLabel': 'Nov 12',
      'earnedTimeLabel': '22:05',
    },
    {
      'id': 'locked',
      'title': 'Locked fixture',
      'earned': false,
      'current': 120,
      'target': 200,
      'progress': .6,
      'progressUnit': 'm',
    },
  ],
};

void main() {
  test(
    'server totals remain independent from loaded rows and completion ratio',
    () {
      final data = AccountAchievementsData.from(_data());
      expect(data.earnedCount, 11);
      expect(data.lockedCount, 33);
      expect(data.items.length, 2);
      expect(data.progress, .25);
      expect(data.items.last.earned, isFalse);
      expect(data.items.last.points, isNull);
    },
  );
  test('absent data does not fabricate sections, rewards or dates', () {
    final empty = AccountAchievementsData.from({});
    expect(empty.sections, isEmpty);
    expect(empty.items, isEmpty);
    expect(empty.progress, isNull);
    final data = _data();
    data['achievementItems'] = [
      {'id': 'minimal', 'title': 'Minimal', 'earned': false},
    ];
    final item = AccountAchievementsData.from(data).items.single;
    expect(item.points, isNull);
    expect(item.dateLabel, isNull);
    expect(item.progress, isNull);
  });
  test('section reorder/omission is authoritative and lists are immutable', () {
    final source = _data()..['achievementSections'] = ['locked'];
    final data = AccountAchievementsData.from(source);
    expect(data.sections, ['locked']);
    expect(() => data.sections.add('earned'), throwsUnsupportedError);
    expect(() => data.items.clear(), throwsUnsupportedError);
  });
  test('invalid recognized fields and unsupported sections are rejected', () {
    for (final change in <Map<String, Object?>>[
      {'achievementCount': -1},
      {'achievementCount': '11'},
      {'achievementProgress': double.nan},
      {'achievementProgress': 1.01},
      {
        'achievementSections': ['unsupported'],
      },
      {
        'achievementSections': ['earned', 'earned'],
      },
    ]) {
      expect(
        () => AccountAchievementsData.from({..._data(), ...change}),
        throwsFormatException,
      );
    }
  });
  test('status cannot be inferred and duplicate ids/ranges are rejected', () {
    for (final items in <List<Map<String, Object?>>>[
      [
        {'id': 'x', 'title': 'Missing status'},
      ],
      [
        {'id': 'x', 'title': 'Bad status', 'earned': 'true'},
      ],
      [
        {'id': 'x', 'title': 'Bad target', 'earned': false, 'target': 0},
      ],
      [
        {'id': 'x', 'title': 'Bad points', 'earned': false, 'points': -1},
      ],
      [
        {'id': 'x', 'title': 'A', 'earned': true},
        {'id': 'x', 'title': 'B', 'earned': false},
      ],
    ]) {
      expect(
        () => AccountAchievementsData.from({
          ..._data(),
          'achievementItems': items,
        }),
        throwsFormatException,
      );
    }
  });
  test(
    'authenticated development response supplies the complete source contract',
    () async {
      final response = await DevMissionsApi.handle(
        const MissionsApiRequest(
          method: 'GET',
          path: '/v1/missions/account-menu',
          accountKey: 'phase03-achievements-contract',
        ),
      );
      expect(response.status, 200);
      final body = Map<String, Object?>.from(jsonDecode(response.body) as Map);
      final data = AccountAchievementsData.from(body);
      expect(data.progress, 11 / 44);
      expect(data.items.where((row) => row.earned), hasLength(4));
      expect(data.items.where((row) => !row.earned), hasLength(2));
      expect(data.items.first.points, 2000);
      expect(data.items.last.progressUnit, 'm');
    },
  );
}
