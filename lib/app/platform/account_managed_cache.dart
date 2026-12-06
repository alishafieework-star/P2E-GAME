import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/account_json_store.dart';
import '../../core/storage/json_store.dart';
import '../../shared/platform/managed_cache.dart';
import '../../shared/session/session.dart';
import '../../features/games/games.dart';
import '../../features/games/games_data.dart';
import '../../features/player_profile/player_profile.dart';
import 'account_profile_media_cache.dart';
import 'game_details_store.dart';
import 'account_download_cache.dart';
import 'account_reel_cache.dart';
import 'bounded_account_cache.dart';
import 'composite_managed_cache.dart';

/// P-07: only registered current-account disposable entries are included.
final accountManagedCacheProvider = Provider<ManagedCache?>((ref) {
  final scope = ref.watch(sessionScopeProvider);
  if (scope.userId == null ||
      ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
    return null;
  }
  final media = ref.watch(accountProfileMediaCacheProvider);
  final bounded = ref.watch(boundedAccountCacheProvider);
  final json = AccountManagedJsonCache(
    bounded ??
        AccountJsonStore(
          ref.watch(gameDetailsCacheStoreProvider),
          scope.userId!,
        ),
    beforeMeasure: bounded?.enforceLimit,
    current: () =>
        ref.mounted &&
        ref.read(sessionScopeProvider) == scope &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn,
    beforeClear: () async {
      final repository = ref.read(gameDetailsRepositoryProvider);
      if (repository is CachedGameDetailsRepository) {
        await repository.drainForStorageCleanup();
      }
    },
    onCleared: () {
      if (!ref.mounted || ref.read(sessionScopeProvider) != scope) return;
      // Drop current-account read caches, never the separate bookmark/save store.
      ref.invalidate(gameDetailsRepositoryProvider);
      ref.invalidate(gameDetailsProvider);
    },
    media: media,
    onMediaCleared: () {
      if (ref.mounted && ref.read(sessionScopeProvider) == scope) {
        ref.invalidate(accountCachedProfileAvatarProvider);
        ref.invalidate(accountCachedInviteMediaProvider);
      }
    },
  );
  final downloads = ref.watch(accountDownloadCacheProvider);
  final reels = ref.watch(accountReelCacheProvider);
  return downloads == null && reels == null
      ? json
      : CompositeManagedCache({
          ManagedCacheCategory.cache: json,
          ManagedCacheCategory.images: json,
          ManagedCacheCategory.gamesData: ?downloads,
          ManagedCacheCategory.reelsAndVideos: ?reels,
        });
});

final class AccountManagedJsonCache implements ManagedCache {
  AccountManagedJsonCache(
    this.store, {
    required this.current,
    this.beforeMeasure,
    this.beforeClear,
    this.onCleared,
    this.media,
    this.onMediaCleared,
  });
  final JsonStore store;
  final bool Function() current;
  final void Function()? onCleared;
  final Future<void> Function()? beforeMeasure;
  final Future<void> Function()? beforeClear;
  final AccountProfileMediaCache? media;
  final void Function()? onMediaCleared;
  Future<void> _writes = Future.value();

  ManagedCacheCategory? _category(String key) {
    if (media != null &&
        (key == AccountProfileMediaCache.avatarKey ||
            key == AccountProfileMediaCache.inviteKey)) {
      return ManagedCacheCategory.images;
    }
    return isCachedGameDetailsKey(key) ? ManagedCacheCategory.cache : null;
  }

  Set<ManagedCacheCategory> get _supported => {
    ManagedCacheCategory.cache,
    if (media != null) ManagedCacheCategory.images,
  };

  void _requireCurrent() {
    if (!current()) throw StateError('Cache account changed');
  }

  Future<Map<String, String>> _entries() async {
    _requireCurrent();
    final result = <String, String>{};
    for (final key in await store.keys()) {
      _requireCurrent();
      if (_category(key) == null) continue;
      final raw = await store.read(key);
      _requireCurrent();
      if (raw != null) result[key] = raw;
    }
    return result;
  }

  ManagedCacheInventory _inventory(Map<String, String> entries) =>
      ManagedCacheInventory(
        _supported.map((category) {
          final records = entries.entries.where(
            (entry) => _category(entry.key) == category,
          );
          return ManagedCacheUsage(
            category: category,
            // Count exact UTF-8 disk payload bytes, including media envelopes.
            bytes: records.fold(
              0,
              (sum, entry) => sum + utf8.encode(entry.value).length,
            ),
            files: records.length,
          );
        }),
      );

  String _id(String key) => sha256.convert(utf8.encode(key)).toString();

  @override
  Future<ManagedCacheInventory> measure() async {
    await _writes;
    await media?.pruneExpired();
    await beforeMeasure?.call();
    return _inventory(await _entries());
  }

  @override
  Future<ManagedCacheClearResult> clear(Set<ManagedCacheCategory> selected) {
    final operation = _writes.then((_) async {
      _requireCurrent();
      final clearsDetails = selected.contains(ManagedCacheCategory.cache);
      final clearsMedia =
          media != null && selected.contains(ManagedCacheCategory.images);
      var deleted = 0;
      var detailsDeleted = false;
      try {
        if (clearsMedia) await media!.beginCleanup();
        if (clearsDetails) await beforeClear?.call();
        final before = await _entries();
        final issues = <String, ManagedCacheIssue>{};
        var bytes = 0;
        for (final entry in before.entries) {
          final category = _category(entry.key);
          if (!selected.contains(category)) continue;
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
              _requireCurrent();
              // A different cleanup may already have removed the payload.
              // Only a remaining entry needs another user-visible attempt.
              if (await store.read(entry.key) != null) {
                issues[_id(entry.key)] =
                    ManagedCacheIssue.changedSinceMeasurement;
              }
              continue;
            }
            deleted++;
            detailsDeleted |= category == ManagedCacheCategory.cache;
            bytes += utf8.encode(now).length;
          } on UnsupportedError {
            issues[_id(entry.key)] = ManagedCacheIssue.unavailable;
          } on Exception {
            issues[_id(entry.key)] = ManagedCacheIssue.failed;
          } on StateError {
            issues[_id(entry.key)] = ManagedCacheIssue.failed;
          }
        }
        // A changed account must not render the previous account's totals. Throw
        // rather than returning a guessed zero or exposing a stale inventory.
        _requireCurrent();
        final after = await _entries();
        return ManagedCacheClearResult(
          before: _inventory(before),
          after: _inventory(after),
          deletedFiles: deleted,
          deletedBytes: bytes,
          issues: issues,
          unavailableCategories: selected.difference(_supported),
        );
      } finally {
        // Refetching while the final scan is running changes the after-size.
        // Even a failed scan must release readers invalidated by the fence.
        if (clearsMedia) {
          media!.endCleanup();
          if (current()) onMediaCleared?.call();
        }
        if (current() &&
            clearsDetails &&
            (detailsDeleted || beforeClear != null)) {
          onCleared?.call();
        }
      }
    });
    _writes = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }
}
