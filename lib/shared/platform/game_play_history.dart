import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A civil date and measured foreground play for each supported game.
/// An empty map means the app has no observations for that day.
typedef GamePlayDay = ({DateTime date, Map<String, Duration> games});

abstract interface class ActiveGamePlay {
  Future<void> finish();
}

abstract interface class GamePlayHistory {
  ActiveGamePlay? begin(String gameId);

  /// Ordered, including today. Missing history never represents zero usage.
  Future<List<GamePlayDay>> readRecent();
}

final gamePlayHistoryProvider = Provider<GamePlayHistory?>((_) => null);

Future<Duration?> readTodayGamePlay(GamePlayHistory? history) async {
  final day = (await history?.readRecent())?.lastOrNull;
  return day?.games.values.fold<Duration>(
    Duration.zero,
    (total, duration) => total + duration,
  );
}
