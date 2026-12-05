import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/account_json_store.dart';
import '../../core/storage/json_store.dart';
import '../../shared/platform/managed_cache.dart';
import '../../shared/session/session.dart';
import '../../features/games/games.dart';
import 'game_details_store.dart';

/// P-07 first registered owner: only the current account's downloadable game
/// detail JSON. Bookmarks, credentials, pending operations and unknown keys are
/// excluded. Other categories remain unmeasured until their owners register.
final accountManagedCacheProvider = Provider<ManagedCache?>((ref) {
  final scope = ref.watch(sessionScopeProvider);
  if (scope.userId == null ||
      ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
    return null;
  }
  return AccountManagedJsonCache(
    AccountJsonStore(ref.watch(gameDetailsCacheStoreProvider), scope.userId!),
    current: () =>
        ref.mounted &&
        ref.read(sessionScopeProvider) == scope &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn,
    onCleared: () {
      if (!ref.mounted || ref.read(sessionScopeProvider) != scope) return;
      // Drop current-account read caches, never the separate bookmark/save store.
      ref.invalidate(gameDetailsRepositoryProvider);
      ref.invalidate(gameDetailsProvider);
    },
  );
});

final class AccountManagedJsonCache implements ManagedCache {
  AccountManagedJsonCache(this.store, {required this.current, this.onCleared});
  final JsonStore store;
  final bool Function() current;
  final void Function()? onCleared;
  Future<void> _writes = Future.value();
  static final _downloadable = RegExp(
    r'^game/[a-z]{2}(?:-[a-z0-9]+)?/[a-z0-9_-]+$',
  );

  void _requireCurrent() {
    if (!current()) throw StateError('Cache account changed');
  }

  Future<Map<String, String>> _entries() async {
    _requireCurrent();
    final result = <String, String>{};
    for (final key in await store.keys()) {
      _requireCurrent();
      if (!_downloadable.hasMatch(key)) continue;
      final raw = await store.read(key);
      _requireCurrent();
      if (raw != null) result[key] = raw;
    }
    return result;
  }

  ManagedCacheInventory _inventory(
    Map<String, String> entries,
  ) => ManagedCacheInventory([
    ManagedCacheUsage(
      category: ManagedCacheCategory.cache,
      // FileJsonStore writes the exact UTF-8 payload. This is content length,
      // not allocated disk blocks or total phone/app storage.
      bytes: entries.values.fold(
        0,
        (sum, raw) => sum + utf8.encode(raw).length,
      ),
      files: entries.length,
    ),
  ]);

  String _id(String key) => sha256.convert(utf8.encode(key)).toString();

  @override
  Future<ManagedCacheInventory> measure() async {
    await _writes;
    return _inventory(await _entries());
  }

  @override
  Future<ManagedCacheClearResult> clear(Set<ManagedCacheCategory> selected) {
    final operation = _writes.then((_) async {
      final before = await _entries();
      final issues = <String, ManagedCacheIssue>{};
      var deleted = 0, bytes = 0;
      if (selected.contains(ManagedCacheCategory.cache)) {
        for (final entry in before.entries) {
          if (!current()) {
            issues[_id(entry.key)] = ManagedCacheIssue.accountChanged;
            break;
          }
          try {
            final now = await store.read(entry.key);
            if (!current()) {
              issues[_id(entry.key)] = ManagedCacheIssue.accountChanged;
              break;
            }
            if (now == null) continue;
            if (now != entry.value) {
              issues[_id(entry.key)] =
                  ManagedCacheIssue.changedSinceMeasurement;
              continue;
            }
            final conditional = store;
            if (conditional is! ConditionalJsonStore) {
              issues[_id(entry.key)] = ManagedCacheIssue.unavailable;
              continue;
            }
            if (!await conditional.deleteIfUnchanged(entry.key, now)) {
              issues[_id(entry.key)] =
                  ManagedCacheIssue.changedSinceMeasurement;
              continue;
            }
            deleted++;
            bytes += utf8.encode(now).length;
          } on UnsupportedError {
            issues[_id(entry.key)] = ManagedCacheIssue.unavailable;
          } on Exception {
            issues[_id(entry.key)] = ManagedCacheIssue.failed;
          } on StateError {
            issues[_id(entry.key)] = ManagedCacheIssue.failed;
          }
        }
      }
      // A changed account must not render the previous account's totals. Throw
      // rather than returning a guessed zero or exposing a stale inventory.
      _requireCurrent();
      if (deleted > 0) onCleared?.call();
      final after = await _entries();
      return ManagedCacheClearResult(
        before: _inventory(before),
        after: _inventory(after),
        deletedFiles: deleted,
        deletedBytes: bytes,
        issues: issues,
        unavailableCategories: selected.difference({
          ManagedCacheCategory.cache,
        }),
      );
    });
    _writes = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }
}
