import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/missions/src/data/missions_codec.dart';
import 'package:mygame_p2e/features/missions/src/domain/mission_flow.dart';

void main() {
  test('server selects supported step reward sign formatting without changing amounts', () {
    final content = MissionCodec.cardContent({
      'presentation': {
        'stepRewardFormats': ['gain', 'gain', 'count'],
      },
    });
    expect(content.stepRewardFormats, [
      MissionRewardAmountFormat.gain,
      MissionRewardAmountFormat.gain,
      MissionRewardAmountFormat.count,
    ]);
    expect(MissionCodec.cardContent({}).stepRewardFormats, isEmpty);
    expect(
      () => MissionCodec.cardContent({
        'presentation': {
          'stepRewardFormats': ['cash'],
        },
      }),
      throwsFormatException,
    );
  });
  test('source card mark and Apps tag remain optional server presentation', () {
    final content = MissionCodec.cardContent({
      'presentation': {
        'subtitle': 'Server studio',
        'subtitleMark': '®',
        'badgeLabel': 'Apps',
        'badgeKind': 'apps',
      },
    });
    expect(content.subtitle, 'Server studio');
    expect(content.subtitleMark, '®');
    expect(content.badgeKind, MissionBadgeKind.apps);
    expect(content.badgeLabel, 'Apps');
    expect(MissionCodec.cardContent({}).subtitleMark, isEmpty);
    expect(
      () => MissionCodec.cardContent({
        'presentation': {'subtitleMark': 12},
      }),
      throwsFormatException,
    );
  });
  test(
    'sponsorship preserves server reward order, currency and explanation',
    () {
      final module =
          MissionCodec.module(_payload()) as MissionSponsoredQuestModule;
      expect(module.gameId, 'server-game');
      expect(module.action.targetId, 'server-game');
      expect(module.rewards.map((reward) => reward.kind), [
        MissionRewardKind.points,
        MissionRewardKind.tokens,
        MissionRewardKind.tokens,
      ]);
      expect(module.rewards.map((reward) => reward.amount), [80, 5, 12]);
      expect(module.explanation.reasons, ['Server reason']);
    },
  );

  test(
    'sponsorship rejects another game, non-launch action and unknown currency',
    () {
      for (final action in [
        {'intent': 'launch', 'targetId': 'another-game'},
        {'intent': 'open', 'targetId': 'server-game'},
      ]) {
        expect(
          () => MissionCodec.module({..._payload(), 'action': action}),
          throwsFormatException,
        );
      }
      expect(
        () => MissionCodec.module({
          ..._payload(),
          'rewards': [
            {'kind': 'cash', 'amount': 10},
          ],
        }),
        throwsFormatException,
      );
      expect(
        () => MissionCodec.module({..._payload(), 'variant': 'compact'}),
        throwsFormatException,
      );
    },
  );
}

Map<String, dynamic> _payload() => {
  'id': 'sponsor',
  'kind': 'sponsoredQuest',
  'variant': 'hero',
  'title': 'Server sponsorship',
  'gameId': 'server-game',
  'action': {'intent': 'launch', 'targetId': 'server-game'},
  'presentation': {'heading': 'Server game'},
  'rewards': [
    {'kind': 'points', 'amount': 80},
    {'kind': 'tokens', 'amount': 5},
    {'kind': 'tokens', 'amount': 12},
  ],
  'explanation': {
    'title': 'Server explanation',
    'reasons': ['Server reason'],
  },
};
