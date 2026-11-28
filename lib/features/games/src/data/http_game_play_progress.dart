import 'dart:convert';

import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

import '../domain/game_play_progress.dart';

final class HttpGamePlayProgress implements GamePlayProgressRepository {
  const HttpGamePlayProgress(this.transport, this.base);

  final JsonHttpTransport transport;
  final Uri base;

  @override
  Future<GamePlayProgress?> load({
    required String gameId,
    required String language,
  }) async {
    final response = await transport.send(
      uri: base
          .resolve('v1/games/play-progress')
          .replace(queryParameters: {'gameId': gameId}),
      method: JsonMethod.get,
      headers: {'Accept-Language': language},
      timeout: const Duration(seconds: 8),
    );
    if (response.status == 204) return null;
    if (response.status != 200) {
      throw BusinessFailure('games_play_progress_unavailable');
    }
    return decodeGamePlayProgress(response.body, gameId: gameId);
  }
}

GamePlayProgress decodeGamePlayProgress(String body, {required String gameId}) {
  final json = jsonDecode(body);
  if (json
      case {
        'gameId': String id,
        'minutesPlayed': int minutes,
        'milestones': List<Object?> levels,
      }
      when id == gameId && minutes >= 0) {
    final milestones = <PlayMilestone>[];
    final ids = <String>{};
    for (final entry in levels) {
      if (entry
          case {
            'id': String id,
            'title': String title,
            'minutes': int threshold,
          }
          when id.trim().isNotEmpty &&
              title.trim().isNotEmpty &&
              ids.add(id) &&
              (milestones.isEmpty
                  ? threshold == 0
                  : threshold > milestones.last.minutes)) {
        milestones.add((id: id, title: title, minutes: threshold));
      } else {
        throw const FormatException('Invalid play level threshold');
      }
    }
    if (milestones.isEmpty) throw const FormatException('Missing play levels');
    final achievements = switch (json['achievements']) {
      null => null,
      {'earned': int earned, 'total': int total}
          when total > 0 && earned >= 0 && earned <= total =>
        (earned: earned, total: total),
      _ => throw const FormatException('Invalid game achievements'),
    };
    return GamePlayProgress(
      minutesPlayed: minutes,
      milestones: List.unmodifiable(milestones),
      achievements: achievements,
    );
  }
  throw const FormatException('Invalid game play progress');
}
