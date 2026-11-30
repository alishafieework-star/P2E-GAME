import 'dart:convert';
import 'dart:io';

import 'package:mygame_p2e/features/missions/src/data/missions_api.dart';
import 'package:mygame_p2e/features/missions/src/data/missions_codec.dart';
import 'package:mygame_p2e/features/missions/src/domain/mission_flow.dart';

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

Future<void> main() async {
  DevMissionsApi.debugReset();
  final results = <String, Object?>{};
  for (final fixture in ['expand', 'beta']) {
    final response = await DevMissionsApi.handle(
      MissionsApiRequest(
        method: 'GET',
        path: '/v1/missions/page',
        headers: {'x-mission-fixture': fixture},
        mediaBase: 'https://media.example',
        accountKey: 'sponsor-$fixture',
      ),
    );
    check(response.status == 200, 'page response');
    final wire = jsonDecode(response.body) as Map<String, dynamic>;
    final page = MissionCodec.page(wire);
    final module = page.modules.whereType<MissionSponsoredQuestModule>().single;
    check(module.content.subtitleMark == '®', 'server brand mark');
    final waiting = page.modules
        .whereType<MissionTaskModule>()
        .firstWhere((module) => module.id == 'waiting')
        .tasks
        .first;
    check(
      waiting.progress == 1 && waiting.content.panels.first.progress == 1,
      'source waiting sample progress',
    );
    check(
      waiting.content.badgeKind == MissionBadgeKind.apps &&
          waiting.content.badgeLabel == 'Apps',
      'server source Apps tag',
    );
    if (fixture == 'expand') {
      check(
        page.modules
                .whereType<MissionTaskModule>()
                .firstWhere((module) => module.id == 'ready')
                .tasks
                .first
                .content
                .note ==
            'Completed 2 of 3',
        'owner-approved independent Ready sample label',
      );
    }
    check(module.action.targetId == module.gameId, 'target belongs to quest');
    check(
      module.rewards.length == 2 &&
          module.rewards.every(
            (r) => r.kind == MissionRewardKind.tokens && r.amount == 5,
          ),
      'owner-approved sample rewards',
    );
    check(
      module.content.iconUrl.toString() ==
          'https://media.example/missions/pool.png',
      'media contract',
    );
    final launch = await DevMissionsApi.handle(
      MissionsApiRequest(
        method: 'GET',
        path: '/v1/missions/launch-targets/${module.action.targetId}',
        accountKey: 'sponsor-$fixture',
      ),
    );
    final target = jsonDecode(launch.body) as Map<String, dynamic>;
    check(
      launch.status == 200 && target['id'] == module.gameId,
      'same game resolved',
    );
    final raw = (wire['modules'] as List)
        .cast<Map<String, dynamic>>()
        .singleWhere((m) => m['kind'] == 'sponsoredQuest');
    final varied = MissionCodec.module({
      ...raw,
      'rewards': [
        {'kind': 'points', 'amount': 80},
        {'kind': 'tokens', 'amount': 12},
      ],
    }) as MissionSponsoredQuestModule;
    check(
      varied.rewards.first.kind == MissionRewardKind.points &&
          varied.rewards.first.amount == 80 &&
          varied.rewards.last.amount == 12,
      'server-selected reward order/types/count',
    );
    var rejected = 0;
    for (final change in <Map<String, dynamic>>[
      {
        'action': {'intent': 'launch', 'targetId': 'wrong-game'},
      },
      {
        'action': {'intent': 'claim', 'targetId': module.gameId},
      },
      {
        'rewards': [
          {'kind': 'cash', 'amount': 5},
        ],
      },
      {'variant': 'compact'},
    ]) {
      try {
        MissionCodec.module({...raw, ...change});
      } on FormatException {
        rejected++;
      }
    }
    check(rejected == 4, 'invalid payloads fail closed');
    results[fixture] = {
      'moduleOrder': page.modules.map((m) => m.id).toList(),
      'slides': page.modules
          .whereType<MissionSliderModule>()
          .single
          .slides
          .length,
      'launchTarget': target['id'],
      'sampleRewardCount': module.rewards.length,
      'variableRewards': 'passed',
      'invalidPayloadsRejected': rejected,
    };
  }
  final unauthorized = await DevMissionsApi.handle(
    const MissionsApiRequest(method: 'GET', path: '/v1/missions/page'),
  );
  check(unauthorized.status == 401, 'account is required');
  results['unauthenticatedStatus'] = unauthorized.status;
  stdout.writeln(const JsonEncoder.withIndent('  ').convert(results));
}
