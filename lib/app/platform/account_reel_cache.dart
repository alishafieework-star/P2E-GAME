import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/json_store.dart';
import '../../core/time/clock.dart';
import '../../shared/platform/managed_cache.dart';
import '../../shared/platform/reel_media_cache.dart';
import 'bounded_account_cache.dart';
import 'cache_policy_store.dart';

final reelDevelopmentOriginsProvider = Provider<Set<String>>((_) => const {});

final accountReelCacheProvider = Provider<AccountReelCache?>((ref) {
  final store = ref.watch(boundedAccountCacheProvider);
  if (store == null) return null;
  final cache = AccountReelCache(
    store,
    current: store.current,
    developmentOrigins: ref.watch(reelDevelopmentOriginsProvider),
    clock: ref.watch(clockProvider),
    preferences: ref.watch(accountCachePolicyStoreProvider),
  );
  final lifecycle = AppLifecycleListener(
    onResume: () => unawaited(
      cache.measure().then<void>((_) {}, onError: (Object _, StackTrace _) {}),
    ),
  );
  ref.onDispose(lifecycle.dispose);
  return cache;
});

/// D-353: account-local copies of bounded, cacheable MP4 responses. The
/// mounted player owns its loaded bytes, so deleting disk copies is safe.
final class AccountReelCache
    implements ReelMediaCache, CacheRetentionPort, ManagedCache {
  AccountReelCache(
    this._store, {
    required this.current,
    this.developmentOrigins = const {},
    this.clock = const SystemClock(),
    this.preferences,
  });

  static const _limit = 15000000;
  static const _timeout = Duration(seconds: 12);
  static const _category = ManagedCacheCategory.reelsAndVideos;
  static const _retentionKey = 'preferences/reel-cache-retention';
  final MeasuredJsonStore _store;
  final bool Function() current;
  final Set<String> developmentOrigins;
  final Clock clock;
  final JsonStore? preferences;
  Future<void> _writes = Future.value();
  int _revision = 0;
  bool _retired = false;

  void _requireCurrent() {
    if (!current()) throw StateError('Reel cache account changed');
  }

  Future<T> _serialize<T>(Future<T> Function() action) {
    final operation = _writes.then((_) async {
      _requireCurrent();
      return action();
    });
    _writes = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }

  @override
  Future<CacheRetention> readRetention() async {
    _requireCurrent();
    final raw = await (preferences ?? _store).read(_retentionKey);
    _requireCurrent();
    return raw == null ? CacheRetention.week : CacheRetention.fromStored(raw);
  }

  @override
  Future<void> saveRetention(CacheRetention value) => _serialize(() async {
    await _prune(await _scan(), value);
    _requireCurrent();
    await (preferences ?? _store).write(_retentionKey, value.name);
  });

  bool _supports(Uri media) =>
      media.hasAuthority &&
      media.userInfo.isEmpty &&
      (media.scheme == 'https' ||
          (media.scheme == 'http' &&
              developmentOrigins.contains(media.origin))) &&
      media.path.toLowerCase().endsWith('.mp4');

  @override
  Future<String?> prepare(Uri media, {required bool Function() active}) async {
    bool canPlay() => active() && current() && !_retired;
    if (!canPlay() || !_supports(media)) return null;
    final version = _revision;
    final key = 'reel-media/${sha256.convert(utf8.encode(media.toString()))}';
    try {
      await _writes;
      if (!canPlay()) return null;
      final cached = await _cached(key);
      if (!canPlay()) return null;
      if (cached != null) return cached;
    } on Exception {
      // A failed or malformed disk read uses the existing network path.
    } on StateError {
      if (!canPlay()) return null;
    }
    final client = HttpClient()..autoUncompress = false;
    try {
      final download = await _download(
        client,
        media,
        canPlay,
      ).timeout(_timeout);
      if (download == null || !canPlay()) return null;
      final encoded = base64Encode(download.bytes);
      try {
        await _serialize(() async {
          if (canPlay() && version == _revision) {
            await _store.write(
              key,
              jsonEncode({
                'bytes': encoded,
                'expires': download.expires.millisecondsSinceEpoch,
              }),
            );
          }
        });
      } on Exception {
        // A failed cache admission does not prevent immediate playback.
      } on StateError {
        if (!canPlay()) return null;
      }
      return canPlay() ? encoded : null;
    } on Exception {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  Future<String?> _cached(String key) async {
    final info = await _store.fileInfo(key);
    if (info == null || info.bytes > (_limit ~/ 3 + 1) * 4 + 128) return null;
    final age = (await readRetention()).age;
    final now = clock.now();
    if (age != null && !now.isBefore(info.modified.add(age))) return null;
    final raw = await _store.read(key);
    if (raw == null) return null;
    final record = jsonDecode(raw);
    if (record case {'bytes': final String bytes, 'expires': final int expires}
        when bytes.isNotEmpty && now.millisecondsSinceEpoch < expires) {
      return bytes;
    }
    return null;
  }

  Future<({Uint8List bytes, DateTime expires})?> _download(
    HttpClient client,
    Uri uri,
    bool Function() active,
  ) async {
    final request = await client.getUrl(uri);
    request.followRedirects = false;
    request.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
    final response = await request.close();
    final length = response.contentLength;
    final encoding = response.headers.value(HttpHeaders.contentEncodingHeader);
    if (!active() ||
        response.statusCode != HttpStatus.ok ||
        length <= 0 ||
        length > _limit ||
        response.headers.contentType?.mimeType != 'video/mp4' ||
        (encoding != null && encoding.toLowerCase() != 'identity')) {
      return null;
    }
    final directives =
        (response.headers[HttpHeaders.cacheControlHeader] ?? const <String>[])
            .join(',')
            .toLowerCase()
            .split(',')
            .map((value) => value.trim());
    if (directives.any(
      (value) => value == 'no-store' || value.startsWith('no-cache'),
    )) {
      return null;
    }
    final vary = (response.headers[HttpHeaders.varyHeader] ?? const <String>[])
        .join(',')
        .toLowerCase()
        .split(',')
        .map((field) => field.trim());
    if (vary.any((field) => field.isNotEmpty && field != 'accept-encoding')) {
      return null;
    }
    final seconds = int.tryParse(
      directives
          .firstWhere(
            (value) => value.startsWith('max-age='),
            orElse: () => 'max-age=0',
          )
          .substring(8),
    );
    final priorAge =
        int.tryParse(response.headers.value(HttpHeaders.ageHeader) ?? '') ?? 0;
    if (seconds == null || priorAge < 0 || seconds <= priorAge) return null;
    final expires = clock.now().add(
      Duration(seconds: (seconds - priorAge).clamp(0, 31536000)),
    );
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in response) {
      if (!active() || bytes.length + chunk.length > length) return null;
      bytes.add(chunk);
    }
    return bytes.length == length
        ? (bytes: bytes.takeBytes(), expires: expires)
        : null;
  }

  Future<Map<String, JsonFileInfo>> _scan() async {
    final result = <String, JsonFileInfo>{};
    for (final key in await _store.keys()) {
      _requireCurrent();
      if (!isCachedReelKey(key)) continue;
      final info = await _store.fileInfo(key);
      if (info != null) {
        result[key] = info;
      }
    }
    _requireCurrent();
    return result;
  }

  Future<void> _prune(
    Map<String, JsonFileInfo> files,
    CacheRetention value,
  ) async {
    final age = value.age;
    if (age == null) return;
    final cutoff = clock.now().subtract(age);
    for (final entry in files.entries.toList()) {
      if (entry.value.modified.isAfter(cutoff)) continue;
      _requireCurrent();
      if (await _store.deleteIfFileUnchanged(entry.key, entry.value)) {
        files.remove(entry.key);
      }
    }
  }

  ManagedCacheInventory _inventory(Map<String, JsonFileInfo> files) =>
      ManagedCacheInventory([
        ManagedCacheUsage(
          category: _category,
          bytes: files.values.fold(0, (sum, info) => sum + info.bytes),
          files: files.length,
        ),
      ]);

  @override
  Future<ManagedCacheInventory> measure() => _serialize(() async {
    final files = await _scan();
    await _prune(files, await readRetention());
    return _inventory(files);
  });

  @override
  Future<ManagedCacheClearResult> clear(Set<ManagedCacheCategory> selected) =>
      _clear(selected);

  Future<ManagedCacheClearResult> _clear(
    Set<ManagedCacheCategory> selected, {
    bool Function()? canRemove,
  }) {
    if (selected.contains(_category)) _revision++;
    return _serialize(() async {
      final files = await _scan();
      var deletedFiles = 0;
      var deletedBytes = 0;
      final issues = <String, ManagedCacheIssue>{};
      if (selected.contains(_category)) {
        for (final entry in files.entries) {
          _requireCurrent();
          if (canRemove?.call() == false) {
            throw StateError('Reel cache account changed');
          }
          final id = entry.key.split('/').last;
          try {
            if (await _store.deleteIfFileUnchanged(entry.key, entry.value)) {
              deletedFiles++;
              deletedBytes += entry.value.bytes;
            } else if (await _store.fileInfo(entry.key) != null) {
              issues[id] = ManagedCacheIssue.changedSinceMeasurement;
            }
          } on Exception {
            issues[id] = ManagedCacheIssue.failed;
          }
        }
      }
      return ManagedCacheClearResult(
        before: _inventory(files),
        after: _inventory(await _scan()),
        deletedFiles: deletedFiles,
        deletedBytes: deletedBytes,
        issues: issues,
        unavailableCategories: selected.difference({_category}),
      );
    });
  }

  Future<void> retire({required bool Function() canRemove}) async {
    if (!canRemove()) throw StateError('Reel cache account changed');
    _retired = true;
    try {
      final result = await _clear({_category}, canRemove: canRemove);
      if (!result.complete) {
        throw StateError('Reel cache retirement incomplete');
      }
    } finally {
      if (!canRemove()) _retired = false;
    }
  }
}
