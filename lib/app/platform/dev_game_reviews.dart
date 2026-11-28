import 'dart:convert';

/// In-memory review publication for the development API.
final class DevGameReviews {
  final _reviews = <String, Map<String, Map<String, Object?>>>{};
  int _nextId = 0;

  bool submit({
    required String gameId,
    required String account,
    required String username,
    required Object? payload,
    required DateTime now,
  }) {
    if (payload case {'rating': int rating, 'text': String text}
        when rating >= 1 && rating <= 5) {
      final body = text.trim();
      if (text.runes.length > 500) return false;
      final game = _reviews.putIfAbsent(gameId, () => {});
      final previous = game[account];
      final author = previous?['author'] as Map<String, Object?>?;
      if (previous?['rating'] == rating &&
          previous?['text'] == body &&
          author?['name'] == username) {
        return true;
      }
      final id = previous?['id'] ?? 'dev_review_${++_nextId}';
      game.remove(account);
      game[account] = {
        'id': id,
        'author': {'id': id, 'name': username, 'avatar': null},
        'rating': rating,
        'createdOn': now.toUtc().toIso8601String().split('T').first,
        'text': body,
      };
      return true;
    }
    return false;
  }

  String mergeDetails(String gameId, String raw) {
    final entries = _reviews[gameId]?.values;
    if (entries == null || entries.isEmpty) return raw;
    final document = jsonDecode(raw) as Map<String, dynamic>;
    final reviews = document['reviews'] as Map<String, dynamic>;
    final rating = document['rating'] as Map<String, dynamic>;
    final distribution = rating['distribution'] as Map<String, dynamic>;
    final originalCount = rating['count'] as int;
    final sum = entries.fold<int>(
      0,
      (sum, entry) => sum + (entry['rating'] as int),
    );
    for (final entry in entries) {
      final key = '${entry['rating']}';
      distribution[key] = (distribution[key] as int) + 1;
    }
    rating['count'] = originalCount + entries.length;
    rating['average'] =
        ((rating['average'] as num) * originalCount + sum) /
        (originalCount + entries.length);
    reviews['total'] = (reviews['total'] as int) + entries.length;
    reviews['items'] = [
      ...entries.toList().reversed,
      ...(reviews['items'] as List),
    ];
    return jsonEncode(document);
  }
}

final devGameReviews = DevGameReviews();
