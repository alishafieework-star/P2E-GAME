import 'dart:async';

import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/core/errors/retry_policy.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/game_details.dart';
import '../domain/game_details_repository.dart';

part 'game_details_providers.g.dart';

@riverpod
GameDetailsRepository gameDetailsRepository(Ref ref) =>
    throw StateError('Game details composition missing');

@Riverpod(keepAlive: true)
GameBookmarkStore gameBookmarkStore(Ref ref) =>
    throw StateError('Bookmark store composition missing');

/// Deletes cached details and bookmarks when the session ends (D-123).
@riverpod
void gameDetailsSession(Ref ref) {
  ref.listen(sessionControllerProvider, (previous, next) {
    if (next == SessionStatus.signedIn) return;
    unawaited(ref.read(gameDetailsRepositoryProvider).clear());
    unawaited(ref.read(gameBookmarksProvider.notifier).clear());
  });
}

@Riverpod(retry: retryTransient)
Future<GameDetailsSnapshot> gameDetails(
  Ref ref,
  String id,
  String languageCode,
) async {
  final result = await ref
      .watch(gameDetailsRepositoryProvider)
      .details(id, languageCode: languageCode);
  return switch (result) {
    Success(:final value) => value,
    Failure(:final error) => throw error,
  };
}

@Riverpod(keepAlive: true)
class GameBookmarks extends _$GameBookmarks {
  Future<void> _pending = Future.value();
  final _pendingServerGames = <(GameBookmarkStore, String), Future<void>>{};

  @override
  Future<Set<String>> build() {
    final store = ref.watch(gameBookmarkStoreProvider);
    if (store is ServerGameBookmarkStore &&
        ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
      return Future.value(const {});
    }
    return store.read();
  }

  /// Serializes read-modify-write cycles so overlapping toggles accumulate
  /// instead of overwriting each other. Caller futures keep their own errors;
  /// the chain itself survives a failed write.
  Future<void> toggle(String id) {
    final store = ref.read(gameBookmarkStoreProvider);
    if (store is! ServerGameBookmarkStore) return _queueToggle(id, store);
    final key = (store, id);
    return _pendingServerGames.putIfAbsent(
      key,
      () => _queueToggle(id, store).whenComplete(() {
        _pendingServerGames.remove(key);
      }),
    );
  }

  Future<void> _queueToggle(String id, GameBookmarkStore store) {
    final operation = _pending.then((_) => _toggleNow(id, store));
    _pending = operation.catchError((_) {});
    return operation;
  }

  Future<void> _toggleNow(String id, GameBookmarkStore store) async {
    if (!ref.mounted ||
        !identical(store, ref.read(gameBookmarkStoreProvider))) {
      return;
    }
    // The initial store read may still be running; deriving the set from a
    // null value would persist a partial set and lose the stored bookmarks.
    if (store is ServerGameBookmarkStore) {
      if (ref.read(sessionControllerProvider) != SessionStatus.signedIn) return;
      final previous = state.isReloading
          ? await store.read()
          : state.value ?? await store.read();
      if (!ref.mounted ||
          !identical(store, ref.read(gameBookmarkStoreProvider))) {
        return;
      }
      final next = await store.setBookmarked(id, !previous.contains(id));
      if (ref.mounted &&
          identical(store, ref.read(gameBookmarkStoreProvider))) {
        state = AsyncData(next);
      }
      return;
    }
    final previous = state.value ?? await store.read();
    final next = {...previous};
    if (!next.add(id)) next.remove(id);
    state = AsyncData(next);
    try {
      await store.write(next);
    } catch (_) {
      // The store keeps the last persisted set; match memory to it instead of
      // leaving the optimistic state on disk that never happened (D-123).
      if (ref.mounted) state = AsyncData(previous);
    }
  }

  Future<void> clear() async {
    final store = ref.read(gameBookmarkStoreProvider);
    await store.clear();
    if (ref.mounted && identical(store, ref.read(gameBookmarkStoreProvider))) {
      state = const AsyncData({});
    }
  }
}
