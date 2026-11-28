import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/dev_game_reviews.dart';
import 'package:mygame_p2e/app/platform/dev_games_server.dart';
import 'package:mygame_p2e/features/games/games_data.dart';

void main() {
  const gameId = 'clash_of_clans';
  final now = DateTime.utc(2026, 11, 25);
  final raw = File('tool/fake_backend/fixtures/games/$gameId.json')
      .readAsStringSync()
      .replaceAll('{{media}}', 'https://assets.example.test');

  test(
    'rating-only reviews publish under a public username and replace a retry',
    () {
      final store = DevGameReviews();
      final before = parseGameDetails(raw);
      bool submit(
        int rating,
        String text, {
        String account = 'private_account',
      }) => store.submit(
        gameId: gameId,
        account: account,
        username: 'public_player',
        payload: {'rating': rating, 'text': text},
        now: now,
      );

      expect(submit(4, ''), isTrue);
      final ratingOnly = parseGameDetails(store.mergeDetails(gameId, raw));
      expect(ratingOnly.reviews.items.first.text, isEmpty);
      expect(ratingOnly.reviews.items.first.author.name, 'public_player');
      expect(ratingOnly.reviews.total, before.reviews.total + 1);

      expect(submit(4, ''), isTrue);
      expect(submit(5, 'An update'), isTrue);
      expect(submit(0, 'Invalid rating'), isFalse);
      expect(submit(5, 'x' * 501), isFalse);
      final merged = store.mergeDetails(gameId, raw);
      final updated = parseGameDetails(merged);
      expect(merged, isNot(contains('private_account')));
      expect(updated.reviews.items.first.id, ratingOnly.reviews.items.first.id);
      expect(updated.reviews.items.first.text, 'An update');
      expect(updated.reviews.total, before.reviews.total + 1);
      expect(
        updated.rating.distribution.first,
        before.rating.distribution.first + 1,
      );
    },
  );

  test('both development servers use the same Games endpoint matcher', () {
    for (final name in ['reviews', 'leaderboard', 'play-progress']) {
      expect(isDevGamesPageRequest(Uri.parse('/v1/games/$name')), isTrue);
    }
    expect(isDevGamesPageRequest(Uri.parse('/v1/games/$gameId')), isFalse);
  });
}
