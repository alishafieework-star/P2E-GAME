import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/account_json_store.dart';
import '../../core/storage/json_store.dart';
import '../../shared/platform/managed_cache.dart';
import '../../shared/session/session.dart';
import 'game_details_store.dart';
import 'cache_policy_store.dart';

const cachedAvatarKey = 'profile/avatar-photo';
const cachedInviteKey = 'profile/invite-media';
final _reelCacheKey = RegExp(r'^reel-media/[a-f0-9]{64}$');
final _gameDetailsKey = RegExp(r'^game/[a-z]{2}(?:-[a-z0-9]+)?/[a-z0-9_-]+$');
final _legacyGameDetailsKey = RegExp(
  r'^(game/[a-z]{2}(?:-[a-z0-9]+)?/)([a-z0-9_/-]+)$',
);

bool isCachedGameDetailsKey(String key) => _gameDetailsKey.hasMatch(key);
bool isCachedReelKey(String key) => _reelCacheKey.hasMatch(key);

final boundedAccountCacheProvider = Provider<BoundedAccountCache?>((ref) {
  final scope = ref.watch(sessionScopeProvider);
  final store = ref.watch(gameDetailsCacheStoreProvider);
  if (scope.userId == null ||
      store is! MeasuredJsonStore ||
      ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
    return null;
  }
  return BoundedAccountCache(
    MeasuredAccountJsonStore(store, scope.userId!),
    preferences: ref.watch(accountCachePolicyStoreProvider),
    current: () =>
        ref.mounted &&
        ref.read(sessionScopeProvider) == scope &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn,
  );
});

/// D-352: the budget covers downloadable details and known image files.
/// Save and cache writes share a queue so a replacement cannot be pruned by
/// its own admission check. User preferences and game archives are separate.
final class BoundedAccountCache
    implements MeasuredJsonStore, CacheSizeLimitPort {
  BoundedAccountCache(this._store, {required this.current, this.preferences});

  static const limitKey = 'preferences/maximum-cache-size';
  final MeasuredJsonStore _store;
  final JsonStore? preferences;
  final bool Function() current;
  Future<void> _writes = Future.value();

  bool _eligible(String key) =>
      key == cachedAvatarKey ||
      key == cachedInviteKey ||
      isCachedGameDetailsKey(key) ||
      isCachedReelKey(key);

  void _requireCurrent() {
    if (!current()) throw StateError('Cache account changed');
  }

  Future<void> _serialize(Future<void> Function() action) {
    final operation = _writes.then((_) async {
      _requireCurrent();
      await action();
    });
    _writes = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }

  @override
  Future<CacheSizeLimit> readLimit() async {
    _requireCurrent();
    final value = await (preferences ?? _store).read(limitKey);
    _requireCurrent();
    return CacheSizeLimit.fromStored(value);
  }

  @override
  Future<void> saveLimit(CacheSizeLimit value) => _serialize(() async {
    await _trim(value.bytes);
    _requireCurrent();
    await (preferences ?? _store).write(limitKey, value.name);
    _requireCurrent();
  });

  Future<void> enforceLimit() => _serialize(() async {
    await _trim((await readLimit()).bytes);
  });

  @override
  Future<String?> read(String key) => _store.read(key);

  @override
  Future<List<String>> keys() async {
    // The old filename encoding reads double underscores as separators.
    // Game details use a single ID segment after the locale.
    return [
      for (final key in await _store.keys())
        key.replaceFirstMapped(
          _legacyGameDetailsKey,
          (match) => '${match[1]}${match[2]!.replaceAll('/', '__')}',
        ),
    ];
  }

  @override
  Future<void> delete(String key) => _store.delete(key);

  @override
  Future<bool> deleteIfUnchanged(String key, String expected) =>
      _store.deleteIfUnchanged(key, expected);

  @override
  Future<JsonFileInfo?> fileInfo(String key) => _store.fileInfo(key);

  @override
  Future<bool> deleteIfFileUnchanged(String key, JsonFileInfo expected) =>
      _store.deleteIfFileUnchanged(key, expected);

  @override
  Future<void> write(String key, String value) => _serialize(() async {
    if (_eligible(key)) {
      final available = (await readLimit()).bytes - utf8.encode(value).length;
      if (available < 0) {
        // A confirmed response too large to store must not leave old content.
        _requireCurrent();
        await _store.delete(key);
        return;
      }
      await _trim(available, replacing: key);
    }
    _requireCurrent();
    await _store.write(key, value);
  });

  Future<void> _trim(int budget, {String? replacing}) async {
    final files = <(String, JsonFileInfo)>[];
    var bytes = 0;
    for (final key in await keys()) {
      _requireCurrent();
      if (key == replacing || !_eligible(key)) continue;
      final info = await _store.fileInfo(key);
      if (info == null) continue;
      files.add((key, info));
      bytes += info.bytes;
    }
    if (bytes <= budget) return;
    files.sort((a, b) {
      final age = a.$2.modified.compareTo(b.$2.modified);
      return age == 0 ? a.$1.compareTo(b.$1) : age;
    });
    for (final (key, info) in files) {
      _requireCurrent();
      if (!await _store.deleteIfFileUnchanged(key, info)) {
        if (await _store.fileInfo(key) != null) {
          throw StateError('Cache file changed during size enforcement');
        }
      }
      bytes -= info.bytes;
      if (bytes <= budget) return;
    }
  }
}
