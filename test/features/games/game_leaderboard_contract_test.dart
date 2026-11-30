import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/dev_games_server.dart';
import 'package:mygame_p2e/features/games/games_data.dart';

void main() {
  Future<String?> fixture(String path) async {
    final file = File(path);
    return await file.exists() ? file.readAsString() : null;
  }

  test(
    'leaderboard fixture preserves filters and server-owned position',
    () async {
      final game = await buildDevGameLeaderboard(
        fixture,
        gameId: 'clash_of_clans',
        filter: 'clash_of_clans',
        language: 'en',
      );
      final overall = await buildDevGameLeaderboard(
        fixture,
        gameId: 'clash_of_clans',
        filter: 'overall',
        language: 'fa',
      );
      final gameBoard = decodeGameLeaderboard(
        game,
        expectedFilter: 'clash_of_clans',
      );
      final overallBoard = decodeGameLeaderboard(
        overall,
        expectedFilter: 'overall',
      );
      expect(gameBoard.rows.first.rank, 1);
      expect(
        overallBoard.rows.first.points,
        greaterThan(gameBoard.rows.first.points),
      );
      expect(overallBoard.filters.first.label, 'کلی');
      expect(overallBoard.position!.player.name, 'شما');
      expect(
        overallBoard.position!.nearby,
        contains(overallBoard.position!.player),
      );
      expect(
        () => decodeGameLeaderboard(game, expectedFilter: 'overall'),
        throwsFormatException,
      );
    },
  );

  test('leaderboard fixture rejects an unsupported filter', () async {
    await expectLater(
      buildDevGameLeaderboard(
        fixture,
        gameId: 'clash_of_clans',
        filter: 'unknown',
        language: 'en',
      ),
      throwsArgumentError,
    );
  });
}
