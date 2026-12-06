import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/account_json_store.dart';
import '../../core/storage/json_store.dart';
import '../../core/time/clock.dart';
import '../../shared/backend/profile_avatar_media.dart';
import '../../shared/backend/invite_media.dart';
import '../../shared/platform/managed_cache.dart';
import '../../shared/platform/profile_media_cache.dart';
import '../../shared/session/session.dart';
import '../../features/player_profile/player_profile.dart';
import 'game_details_store.dart';
import 'bounded_account_cache.dart';
import 'cache_policy_store.dart';

final accountProfileMediaCacheProvider = Provider<AccountProfileMediaCache?>((
  ref,
) {
  final scope = ref.watch(sessionScopeProvider);
  if (scope.userId == null ||
      ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
    return null;
  }
  final cache = AccountProfileMediaCache(
    ref.watch(boundedAccountCacheProvider) ??
        AccountJsonStore(
          ref.watch(gameDetailsCacheStoreProvider),
          scope.userId!,
        ),
    clock: ref.watch(clockProvider),
    preferences: ref.watch(accountCachePolicyStoreProvider),
    current: () =>
        ref.mounted &&
        ref.read(sessionScopeProvider) == scope &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn,
  );
  Future<void> sweep() async {
    try {
      await cache.pruneExpired();
      if (!ref.mounted || ref.read(sessionScopeProvider) != scope) return;
      ref.invalidate(accountCachedProfileAvatarProvider);
      ref.invalidate(accountCachedInviteMediaProvider);
    } on Object {
      // The next read can retry unavailable local storage.
    }
  }

  final lifecycle = AppLifecycleListener(onResume: () => unawaited(sweep()));
  ref.onDispose(() {
    lifecycle.dispose();
  });
  return cache;
});

final class AccountProfileMediaCache
    implements ProfileMediaCache, CacheRetentionPort {
  AccountProfileMediaCache(
    this._store, {
    required this._current,
    this.clock = const SystemClock(),
    this.preferences,
  });

  static const avatarKey = cachedAvatarKey;
  static const inviteKey = cachedInviteKey;
  static const retentionKey = 'preferences/image-cache-retention';
  final Clock clock;
  final JsonStore? preferences;

  final JsonStore _store;
  final bool Function() _current;
  Future<void> _writes = Future.value();
  int _revision = 0;
  int _cleanupDepth = 0;
  bool get _cleaning => _cleanupDepth > 0;

  @override
  Future<CacheRetention> readRetention() async {
    if (!_current()) throw StateError('Cache account changed');
    final value = await (preferences ?? _store).read(retentionKey);
    if (!_current()) throw StateError('Cache account changed');
    return CacheRetention.fromStored(value);
  }

  @override
  Future<void> saveRetention(CacheRetention value) {
    final operation = _writes.then((_) async {
      if (!_current() || _cleaning) throw StateError('Cache account changed');
      await (preferences ?? _store).write(retentionKey, value.name);
    });
    _writes = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation.then((_) => pruneExpired());
  }

  Future<void> pruneExpired() {
    final revision = _revision;
    final operation = _writes.then((_) async {
      if (!_current() || _cleaning || revision != _revision) return;
      final duration = (await readRetention()).age;
      if (duration == null) return;
      final now = clock.now().toUtc();
      for (final key in [avatarKey, inviteKey]) {
        final raw = await _store.read(key);
        if (!_current() || _cleaning || revision != _revision) return;
        if (raw == null) continue;
        Object? data;
        try {
          data = jsonDecode(raw);
        } on FormatException {
          await _store.delete(key);
          continue;
        }
        final stamp = data is Map ? data['_cachedAt'] : null;
        final saved = stamp is String ? DateTime.tryParse(stamp) : null;
        // Legacy entries start their retention window when first inspected.
        if (saved == null && data is Map<String, dynamic>) {
          await _store.write(
            key,
            jsonEncode({...data, '_cachedAt': now.toIso8601String()}),
          );
        } else if (saved != null && !now.isBefore(saved.add(duration))) {
          await _store.delete(key);
        }
      }
    });
    _writes = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }

  @override
  int get revision => _revision;

  @override
  Future<ProfileAvatarMedia?> readAvatar() =>
      _read(avatarKey, ProfileAvatarMedia.fromJson);

  @override
  Future<InviteMedia?> readInvite() => _read(inviteKey, InviteMedia.fromJson);

  Future<T?> _read<T>(String key, T? Function(Object?) decode) async {
    final revision = _revision;
    if (!_current() || _cleaning) return null;
    try {
      await pruneExpired();
      await _writes;
      final raw = await _store.read(key);
      if (!_current() || _cleaning || revision != _revision || raw == null) {
        return null;
      }
      return decode(jsonDecode(raw));
    } on Exception {
      return null;
    } on StateError {
      return null;
    }
  }

  @override
  Future<void> recordAvatar(
    Object? avatar, {
    required int revision,
    required bool Function() stillCurrent,
  }) => _record(
    avatarKey,
    () => avatar == null ? null : ProfileAvatarMedia.fromJson(avatar).toJson(),
    revision: revision,
    stillCurrent: stillCurrent,
  );

  @override
  Future<void> recordInvite(
    Map<String, Object?> account, {
    required int revision,
    required bool Function() stillCurrent,
  }) => _record(
    inviteKey,
    () => InviteMedia.fromAccount(account)?.toJson(),
    revision: revision,
    stillCurrent: stillCurrent,
  );

  Future<void> _record(
    String key,
    Map<String, Object?>? Function() confirmed, {
    required int revision,
    required bool Function() stillCurrent,
  }) {
    bool canWrite() =>
        _current() && stillCurrent() && !_cleaning && revision == _revision;

    return _writes = _writes.then((_) async {
      if (!canWrite()) return;
      try {
        String? next;
        try {
          final media = confirmed();
          if (media != null) next = jsonEncode(media);
        } on FormatException {
          // A response without usable media retires the earlier copy.
        }
        final previous = await _store.read(key);
        if (!canWrite()) return;
        if (previous != null && next != null) {
          try {
            final stored = jsonDecode(previous);
            if (stored is Map<String, dynamic>) {
              stored.remove('_cachedAt');
              if (jsonEncode(stored) == next) return;
            }
          } on FormatException {
            // Replace an unreadable cache with the newly confirmed media.
          }
        }
        if (next == null) {
          await _store.delete(key);
        } else {
          await _store.write(
            key,
            jsonEncode({
              ...jsonDecode(next) as Map<String, dynamic>,
              '_cachedAt': clock.now().toUtc().toIso8601String(),
            }),
          );
        }
      } on Exception {
        // Cache failures cannot turn a confirmed account read into an error.
      } on StateError {
        // An unavailable cache does not affect account content.
      }
    });
  }

  Future<void> beginCleanup() {
    _cleanupDepth++;
    _revision++;
    return _writes;
  }

  void endCleanup() {
    _cleanupDepth--;
    if (!_cleaning) _revision++;
  }

  Future<void> clear() async {
    await beginCleanup();
    try {
      for (final key in [avatarKey, inviteKey]) {
        if (_current()) await _store.delete(key);
      }
    } finally {
      endCleanup();
    }
  }
}
