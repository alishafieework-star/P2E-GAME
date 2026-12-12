import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/storage/account_json_store.dart';
import '../../core/storage/json_store.dart';
import '../../core/time/clock.dart';
import '../../shared/platform/managed_cache.dart';
import '../../shared/session/session.dart';
import 'game_details_store.dart';
import 'cache_policy_store.dart';

final accountDownloadDirectoryProvider =
    Provider<Future<Directory> Function(String)?>((_) => null);

Future<Directory> systemAccountDownloadDirectory(String accountId) async {
  final parent = await getTemporaryDirectory();
  final id = sha256.convert(utf8.encode(accountId));
  return Directory('${parent.path}/mygame-downloads/$id');
}

Future<void> retireLegacyDownloadArchives() async {
  // PLATFORM(PE-006): only Android could leave an APK installer archive.
  if (kIsWeb || !Platform.isAndroid) return;
  try {
    await AccountDownloadCache.removeLegacyArchives(
      await getTemporaryDirectory(),
    );
  } on MissingPluginException {
    // This runtime has no private temporary directory.
  } on MissingPlatformDirectoryException {
    // The OS did not supply its private temporary directory at startup.
  } on PlatformException {
    // An unavailable platform service can be retried on the next startup.
  } on FileSystemException {
    // Leave filesystem failures for a subsequent startup to retry.
  }
}

final accountDownloadCacheProvider = Provider<AccountDownloadCache?>((ref) {
  final scope = ref.watch(sessionScopeProvider);
  if (scope.userId == null ||
      ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
    return null;
  }
  final directory = ref.watch(accountDownloadDirectoryProvider);
  if (directory == null) return null;
  final cache = AccountDownloadCache(
    () => directory(scope.userId!),
    retentionStore:
        ref.watch(accountCachePolicyStoreProvider) ??
        AccountJsonStore(
          ref.watch(gameDetailsCacheStoreProvider),
          scope.userId!,
        ),
    clock: ref.watch(clockProvider),
    current: () =>
        ref.mounted &&
        ref.read(sessionScopeProvider) == scope &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn,
  );
  final lifecycle = AppLifecycleListener(
    onResume: () => unawaited(cache.pruneExpired().catchError((Object _) {})),
  );
  ref.onDispose(lifecycle.dispose);
  return cache;
});

/// Owns only disposable APK archives. A lease survives download and native
/// installation, preventing Settings cleanup from interrupting either operation.
final class AccountDownloadCache implements ManagedCache, CacheRetentionPort {
  AccountDownloadCache(
    this.directory, {
    required this.current,
    this.retentionStore,
    this.clock = const SystemClock(),
  });
  static const retentionKey = 'preferences/game-download-cache-retention';
  final Future<Directory> Function() directory;
  final bool Function() current;
  final JsonStore? retentionStore;
  final Clock clock;
  static final Set<String> _active = {};
  final Set<String> _leases = {};
  Future<void> _clears = Future.value();

  /// The original downloader created only mygame-apk-XXXXXX/game.apk under
  /// the private temporary directory. These files have no account attribution.
  static Future<void> removeLegacyArchives(Directory root) async {
    if (await FileSystemEntity.type(root.path, followLinks: false) !=
        FileSystemEntityType.directory) {
      return;
    }
    final legacy = RegExp(r'^mygame-apk-[A-Z]{6}$');
    await for (final entry in root.list(followLinks: false)) {
      if (entry is! Directory ||
          !legacy.hasMatch(entry.path.split(Platform.pathSeparator).last)) {
        continue;
      }
      try {
        final entries = await entry.list(followLinks: false).toList();
        if (entries.length == 1 &&
            entries.single is File &&
            entries.single.path.split(Platform.pathSeparator).last ==
                'game.apk') {
          await entries.single.delete();
        } else if (entries.isNotEmpty) {
          continue;
        }
        await entry.delete();
      } on FileSystemException {
        // An independently removed or inaccessible entry can be retried.
      }
    }
  }

  void _requireCurrent() {
    if (!current()) throw StateError('Download cache account changed');
  }

  Future<File> createArchive() async {
    _requireCurrent();
    final root = await directory();
    _requireCurrent();
    if (await FileSystemEntity.type(root.path, followLinks: false) ==
        FileSystemEntityType.link) {
      throw StateError('Download cache root cannot be a symbolic link');
    }
    await root.create(recursive: true);
    _requireCurrent();
    final transfer = await root.createTemp('transfer-');
    final file = File('${transfer.path}/game.apk');
    _active.add(file.path);
    _leases.add(file.path);
    return file;
  }

  Future<void> discard(String path) async {
    // Only the operation that obtained this lease can retire its active file.
    if (!_leases.contains(path)) return;
    try {
      final file = File(path);
      if (await FileSystemEntity.type(path, followLinks: false) ==
          FileSystemEntityType.file) {
        await file.delete();
      }
      if (await file.parent.exists()) await file.parent.delete();
    } finally {
      _active.remove(path);
      _leases.remove(path);
    }
  }

  Future<Map<String, int>> _scan() async {
    _requireCurrent();
    final root = await directory();
    _requireCurrent();
    final kind = await FileSystemEntity.type(root.path, followLinks: false);
    if (kind == FileSystemEntityType.notFound) return {};
    if (kind != FileSystemEntityType.directory) {
      throw StateError('Unsafe download cache root');
    }
    final files = <String, int>{};
    await for (final entry in root.list(followLinks: false)) {
      _requireCurrent();
      if (entry is! Directory ||
          !entry.path
              .split(Platform.pathSeparator)
              .last
              .startsWith('transfer-')) {
        continue;
      }
      final file = File('${entry.path}/game.apk');
      if (await FileSystemEntity.type(file.path, followLinks: false) !=
          FileSystemEntityType.file) {
        continue;
      }
      files[file.path] = await file.length();
    }
    _requireCurrent();
    return files;
  }

  ManagedCacheInventory _inventory(Map<String, int> files) =>
      ManagedCacheInventory([
        ManagedCacheUsage(
          category: ManagedCacheCategory.gamesData,
          bytes: files.values.fold(0, (total, size) => total + size),
          files: files.length,
        ),
      ]);

  @override
  Future<ManagedCacheInventory> measure() async {
    await pruneExpired();
    return _inventory(await _scan());
  }

  @override
  Future<CacheRetention> readRetention() async {
    _requireCurrent();
    final value = await retentionStore?.read(retentionKey);
    _requireCurrent();
    return CacheRetention.fromStored(value);
  }

  @override
  Future<void> saveRetention(CacheRetention value) async {
    final store = retentionStore;
    if (store == null) throw StateError('Download retention unavailable');
    await _serialize(() async {
      _requireCurrent();
      await store.write(retentionKey, value.name);
      _requireCurrent();
    });
    await pruneExpired();
  }

  Future<void> pruneExpired() async {
    if (retentionStore == null) {
      await _clears;
      return;
    }
    final result = await _clear({
      ManagedCacheCategory.gamesData,
    }, expiredOnly: true);
    if (result?.complete == false) {
      throw const FileSystemException('Download retention cleanup incomplete');
    }
  }

  @override
  Future<ManagedCacheClearResult> clear(
    Set<ManagedCacheCategory> selected,
  ) async => (await _clear(selected))!;

  /// Retire inactive archives after session teardown. The installer still owns
  /// any live lease and discards it when the native operation completes.
  Future<void> retireInactive(Future<bool> Function() canRemove) async {
    ManagedCacheClearResult result;
    try {
      result = (await _clear({
        ManagedCacheCategory.gamesData,
      }, canRemove: canRemove))!;
    } on MissingPluginException {
      // A runtime without a temporary directory port cannot own these files.
      return;
    }
    if (!result.complete) throw StateError('Download cache cleanup incomplete');
  }

  Future<T> _serialize<T>(Future<T> Function() action) {
    final operation = _clears.then((_) => action());
    _clears = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }

  Future<ManagedCacheClearResult?> _clear(
    Set<ManagedCacheCategory> selected, {
    Future<bool> Function()? canRemove,
    bool expiredOnly = false,
  }) {
    return _serialize(() async {
      final age = expiredOnly ? (await readRetention()).age : null;
      if (expiredOnly && age == null) return null;
      final cutoff = age == null ? null : clock.now().subtract(age);
      final before = await _scan();
      final issues = <String, ManagedCacheIssue>{};
      var files = 0;
      var bytes = 0;
      if (selected.contains(ManagedCacheCategory.gamesData)) {
        for (final entry in before.entries) {
          _requireCurrent();
          final id = sha256.convert(utf8.encode(entry.key)).toString();
          if (_active.contains(entry.key)) {
            if (canRemove == null && !expiredOnly) {
              issues[id] = ManagedCacheIssue.unavailable;
            }
            continue;
          }
          try {
            final file = File(entry.key);
            if (await FileSystemEntity.type(file.path, followLinks: false) !=
                FileSystemEntityType.file) {
              continue;
            }
            if (cutoff != null && (await file.lastModified()).isAfter(cutoff)) {
              continue;
            }
            if (await file.length() != entry.value) {
              issues[id] = ManagedCacheIssue.changedSinceMeasurement;
              continue;
            }
            if (canRemove != null && !await canRemove()) {
              throw StateError('Download cache account changed');
            }
            _requireCurrent();
            await file.delete();
            files++;
            bytes += entry.value;
            try {
              await file.parent.delete();
            } on FileSystemException {
              /* Only remove an empty owner directory. */
            }
          } on FileSystemException {
            issues[id] = ManagedCacheIssue.failed;
          }
        }
      }
      return ManagedCacheClearResult(
        before: _inventory(before),
        after: _inventory(await _scan()),
        deletedFiles: files,
        deletedBytes: bytes,
        issues: issues,
        unavailableCategories: selected.difference({
          ManagedCacheCategory.gamesData,
        }),
      );
    });
  }
}
