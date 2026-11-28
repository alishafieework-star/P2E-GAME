import 'dart:convert';

import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

import '../domain/game_leaderboard.dart';

final class HttpGameLeaderboard implements GameLeaderboardRepository {
  const HttpGameLeaderboard(this.transport, this.base);

  final JsonHttpTransport transport;
  final Uri base;

  @override
  Future<GameLeaderboard> load({
    required String gameId,
    required String filter,
    required String language,
  }) async {
    final uri = base
        .resolve('v1/games/leaderboard')
        .replace(queryParameters: {'gameId': gameId, 'filter': filter});
    final response = await transport.send(
      uri: uri,
      method: JsonMethod.get,
      headers: {'Accept-Language': language},
      timeout: const Duration(seconds: 8),
    );
    if (response.status != 200) {
      throw BusinessFailure('games_leaderboard_unavailable');
    }
    return decodeGameLeaderboard(response.body, expectedFilter: filter);
  }
}

GameLeaderboard decodeGameLeaderboard(
  String body, {
  required String expectedFilter,
}) {
  final root = _object(jsonDecode(body));
  final selected = _text(root['selectedFilter']);
  if (selected != expectedFilter) {
    throw const FormatException('Unexpected leaderboard filter');
  }
  final filters = _list(root['filters'])
      .map((value) {
        final item = _object(value);
        return (id: _text(item['id']), label: _text(item['label']));
      })
      .toList(growable: false);
  final filterIds = filters.map((item) => item.id).toSet();
  if (filterIds.length != filters.length || !filterIds.contains(selected)) {
    throw const FormatException('Invalid leaderboard filters');
  }
  final position = root['position'];
  return GameLeaderboard(
    filters: List.unmodifiable(filters),
    selectedFilter: selected,
    rows: _players(root['rows']),
    position: position == null ? null : _position(_object(position)),
  );
}

GameLeaderboardPosition _position(Map<String, Object?> value) =>
    GameLeaderboardPosition(
      player: _player(value['player']),
      pointsToNextRank: value['pointsToNextRank'] == null
          ? null
          : _count(value['pointsToNextRank']),
      nearby: _players(value['nearby']),
    );

List<GameLeaderboardPlayer> _players(Object? value) =>
    List.unmodifiable(_list(value).map(_player));

GameLeaderboardPlayer _player(Object? value) {
  final player = _object(value);
  final rank = _count(player['rank']);
  if (rank == 0) {
    throw const FormatException('Leaderboard rank must be positive');
  }
  return (
    id: _text(player['id']),
    name: _text(player['name']),
    rank: rank,
    points: _count(player['points']),
    avatarTheme: _count(player['avatarTheme']),
  );
}

Map<String, Object?> _object(Object? value) => value is Map<String, Object?>
    ? value
    : throw const FormatException('Expected leaderboard object');

List<Object?> _list(Object? value) => value is List<Object?>
    ? value
    : throw const FormatException('Expected leaderboard list');

String _text(Object? value) => value is String && value.trim().isNotEmpty
    ? value
    : throw const FormatException('Expected leaderboard text');

int _count(Object? value) => value is int && value >= 0
    ? value
    : throw const FormatException('Expected nonnegative leaderboard count');
