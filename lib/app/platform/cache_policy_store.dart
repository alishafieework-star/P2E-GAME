import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/storage/account_json_store.dart';
import '../../core/storage/file_json_store.dart';
import '../../core/storage/json_store.dart';
import '../../shared/session/session.dart';
import 'game_details_store.dart';

final cachePolicyStoreProvider = Provider<JsonStore?>((_) => null);

JsonStore openCachePolicyStore() => FileJsonStore.lazy(() async {
  final root = await getApplicationSupportDirectory();
  return Directory('${root.path}/cache-policies');
});

final accountCachePolicyStoreProvider = Provider<JsonStore?>((ref) {
  final scope = ref.watch(sessionScopeProvider);
  final store = ref.watch(cachePolicyStoreProvider);
  if (store == null ||
      scope.userId == null ||
      ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
    return null;
  }
  return MigratingCachePolicyStore(
    AccountJsonStore(store, scope.userId!),
    AccountJsonStore(ref.watch(gameDetailsCacheStoreProvider), scope.userId!),
    current: () =>
        ref.mounted &&
        ref.read(sessionScopeProvider) == scope &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn,
  );
});

/// D-363: policy files survive OS cache eviction. Serialize migration with Save
/// so an old cache value cannot overwrite a newly persisted preference.
final class MigratingCachePolicyStore implements JsonStore {
  MigratingCachePolicyStore(this.store, this.legacy, {required this.current});
  final JsonStore store, legacy;
  final bool Function() current;
  Future<void> _tail = Future.value();

  Future<T> _run<T>(Future<T> Function() action) {
    final result = _tail.then((_) {
      if (!current()) throw StateError('Cache policy account changed');
      return action();
    });
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  @override
  Future<String?> read(String key) => _run(() async {
    final value = await store.read(key);
    if (value != null) return value;
    final previous = await legacy.read(key);
    if (!current()) throw StateError('Cache policy account changed');
    if (previous != null) await store.write(key, previous);
    return previous;
  });

  @override
  Future<void> write(String key, String value) =>
      _run(() => store.write(key, value));

  @override
  Future<void> delete(String key) => _run(() async {
    await store.delete(key);
    await legacy.delete(key);
  });

  @override
  Future<List<String>> keys() => _run(store.keys);
}
