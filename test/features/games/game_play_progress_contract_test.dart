import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/dev_games_server.dart';
import 'package:mygame_p2e/features/games/games_data.dart';

void main() {
  const gameId = 'clash_of_clans';
  Map<String, dynamic> fixture() =>
      jsonDecode(buildDevGamePlayProgress(gameId, 'fa'))
          as Map<String, dynamic>;

  test('progress uses the first threshold and the final server milestone', () {
    final payload = fixture();
    final progress = decodeGamePlayProgress(
      jsonEncode(payload),
      gameId: gameId,
    );
    expect(progress.level.title, 'در آغاز راه');
    expect(progress.nextLevel?.minutes, 60);
    expect(progress.levelFraction, closeTo(59 / 60, 0.0001));
    expect(progress.achievements, (earned: 11, total: 44));

    payload['minutesPlayed'] = 60;
    final rookie = decodeGamePlayProgress(jsonEncode(payload), gameId: gameId);
    expect(rookie.level.id, 'rookie');
    expect(rookie.levelFraction, 0);

    payload['minutesPlayed'] = 1500;
    final highest = decodeGamePlayProgress(jsonEncode(payload), gameId: gameId);
    expect(highest.nextLevel, isNull);
    expect(highest.levelFraction, 1);
  });

  test(
    'progress rejects mixed game IDs and impossible milestones or counts',
    () {
      final payload = fixture();
      expect(
        () => decodeGamePlayProgress(jsonEncode(payload), gameId: 'sifu'),
        throwsFormatException,
      );
      payload['achievements'] = {'earned': 45, 'total': 44};
      expect(
        () => decodeGamePlayProgress(jsonEncode(payload), gameId: gameId),
        throwsFormatException,
      );
      payload['achievements'] = null;
      (payload['milestones'] as List)[1]['minutes'] = 0;
      expect(
        () => decodeGamePlayProgress(jsonEncode(payload), gameId: gameId),
        throwsFormatException,
      );
    },
  );
}
