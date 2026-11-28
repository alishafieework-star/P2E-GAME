import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/core/errors/retry_policy.dart';
import 'package:mygame_p2e/shared/session/session.dart';

import '../domain/game_details_repository.dart';

import '../domain/games_catalog.dart';
import '../domain/game_leaderboard.dart';
import '../domain/game_play_progress.dart';

final gameReviewSubmitProvider = Provider<GameReviewSubmit?>((ref) => null);

final gameReviewAvailableProvider = Provider<bool>((ref) {
  return ref.watch(sessionControllerProvider) == SessionStatus.signedIn &&
      ref.watch(gameReviewSubmitProvider) != null;
});

final gamePlayProgressRepositoryProvider =
    Provider<GamePlayProgressRepository?>((ref) => null);

typedef GamePlayProgressQuery = ({String gameId, String language});

final gamePlayProgressProvider = FutureProvider.autoDispose
    .family<GamePlayProgress?, GamePlayProgressQuery>((ref, query) {
      ref.watch(gamesAccountEpochProvider);
      final repository = ref.watch(gamePlayProgressRepositoryProvider);
      if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn ||
          repository == null) {
        return null;
      }
      return repository.load(gameId: query.gameId, language: query.language);
    }, retry: retryTransient);

final gameLeaderboardRepositoryProvider = Provider<GameLeaderboardRepository?>(
  (ref) => null,
);

typedef GameLeaderboardQuery = ({
  String gameId,
  String filter,
  String language,
});

final gameLeaderboardProvider = FutureProvider.autoDispose
    .family<GameLeaderboard, GameLeaderboardQuery>((ref, query) {
      ref.watch(gamesAccountEpochProvider);
      final repository = ref.watch(gameLeaderboardRepositoryProvider);
      if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn ||
          repository == null) {
        throw BusinessFailure('not_configured');
      }
      return repository.load(
        gameId: query.gameId,
        filter: query.filter,
        language: query.language,
      );
    }, retry: retryTransient);

typedef GamesAccountRequest = Future<Set<String>> Function(
  String group, {
  String? id,
  bool? enabled,
});

final gamesAccountRequestProvider = Provider<GamesAccountRequest>(
  (ref) =>
      (group, {id, enabled}) async => throw BusinessFailure('not_configured'),
);

class GamesAccountEpoch extends Notifier<int> {
  @override
  int build() => 0;

  void advance() => state++;
}

final gamesAccountEpochProvider = NotifierProvider<GamesAccountEpoch, int>(
  GamesAccountEpoch.new,
);

final gamesCatalogRepositoryProvider = Provider<GamesCatalogRepository?>(
  (ref) => null,
);

final gamesCatalogProvider = FutureProvider.autoDispose
    .family<GamesCatalog, String>((ref, language) {
      final repository = ref.watch(gamesCatalogRepositoryProvider);
      if (repository == null) throw BusinessFailure('not_configured');
      return repository.load(language);
    }, retry: retryTransient);

final gamesAccountIdsProvider = FutureProvider.autoDispose
    .family<Set<String>, String>((ref, group) {
      ref.watch(gamesAccountEpochProvider);
      if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
        return const <String>{};
      }
      return ref.watch(gamesAccountRequestProvider)(group);
    }, retry: retryTransient);

typedef GamesAccountMutation = Future<void> Function(
  String group,
  String id,
  bool enabled,
);

final gamesAccountMutationProvider = Provider<GamesAccountMutation>((ref) {
  final epoch = ref.watch(gamesAccountEpochProvider);
  final session = ref.watch(sessionControllerProvider);
  final request = ref.watch(gamesAccountRequestProvider);
  final pending = <(String, String), Future<void>>{};
  bool current() =>
      ref.mounted &&
      epoch == ref.read(gamesAccountEpochProvider) &&
      session == SessionStatus.signedIn &&
      ref.read(sessionControllerProvider) == session;

  return (group, id, enabled) {
    if (!current()) return Future.value();
    return pending.putIfAbsent(
      (group, id),
      () => Future<void>.microtask(() async {
        try {
          if (!current()) return;
          await request(group, id: id, enabled: enabled);
          if (!current()) return;
          ref.invalidate(gamesAccountIdsProvider(group));
          if (group == 'following') {
            ref.invalidate(gamesAccountIdsProvider('perks'));
          }
        } catch (_) {
          if (current()) rethrow;
        } finally {
          pending.remove((group, id));
        }
      }),
    );
  };
});
