import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/account_managed_cache.dart';
import 'package:mygame_p2e/core/storage/account_json_store.dart';
import 'package:mygame_p2e/core/storage/file_json_store.dart';
import 'package:mygame_p2e/core/storage/json_store.dart';
import 'package:mygame_p2e/core/storage/memory_json_store.dart';
import 'package:mygame_p2e/shared/platform/managed_cache.dart';

class _Controlled implements ConditionalJsonStore {
  _Controlled(this.inner);
  final JsonStore inner;
  String? failKey, replaceKey, removeKey;
  Future<void> Function()? beforeKeys;
  Future<void> Function(String)? afterRead;
  @override
  Future<List<String>> keys() async {
    await beforeKeys?.call();
    return inner.keys();
  }

  @override
  Future<String?> read(String key) async {
    final value = await inner.read(key);
    await afterRead?.call(key);
    return value;
  }

  @override
  Future<void> write(String key, String value) => inner.write(key, value);
  @override
  Future<void> delete(String key) => inner.delete(key);
  @override
  Future<bool> deleteIfUnchanged(String key, String expected) async {
    if (key == failKey) {
      throw FileSystemException('Controlled category failure');
    }
    if (key == replaceKey) {
      await inner.write(key, 'new-server-cache');
      return false;
    }
    if (key == removeKey) {
      await inner.delete(key);
      return false;
    }
    if (await inner.read(key) != expected) return false;
    await inner.delete(key);
    return true;
  }
}

Future<Directory> _ownedRoot() async {
  final directory = await Directory.systemTemp.createTemp(
    'settings-managed-cache-',
  );
  addTearDown(() async {
    final resolved = await directory.resolveSymbolicLinks();
    final temp = await Directory.systemTemp.resolveSymbolicLinks();
    if (Directory(resolved).parent.path != temp ||
        !directory.uri.pathSegments
            .where((s) => s.isNotEmpty)
            .last
            .startsWith('settings-managed-cache-')) {
      throw StateError('Refusing cleanup outside exact owned test directory');
    }
    await Directory(resolved).delete(recursive: true);
  });
  return directory;
}

void main() {
  test('actual files measure UTF8 and selected clear preserves bookmarks, other accounts and recovery', () async {
    final root = await _ownedRoot();
    final disk = FileJsonStore(Future.value(Directory('${root.path}/cache')));
    final recovery = FileJsonStore(
      Future.value(Directory('${root.path}/support')),
    );
    final first = AccountJsonStore(disk, 'account-a');
    final second = AccountJsonStore(disk, 'account-b');
    const payload = '{"body":"سلام 🎮"}';
    await first.write('game/en/sifu', payload);
    await first.write('game/fa/chess', 'abcdef');
    await first.write('bookmarks', '["sifu"]');
    await first.write('game/save/progress/level', 'essential-saved-progress');
    await first.write('wallet', 'server-balance-cache-not-registered');
    await second.write('game/en/sifu', 'other-account');
    await recovery.write('session-cookies', 'protected-session-fixture');
    await recovery.write('pending-operations', 'protected-correlation-fixture');
    var invalidations = 0;
    final manager = AccountManagedJsonCache(
      first,
      current: () => true,
      onCleared: () => invalidations++,
    );
    final initial = await manager.measure();
    expect(initial.measuredBytes, utf8.encode(payload).length + 6);
    expect(initial.categories.single.files, 2);
    expect(initial.measuredCategories, {ManagedCacheCategory.cache});
    final result = await manager.clear({ManagedCacheCategory.cache});
    expect(result.complete, isTrue);
    expect(result.deletedBytes, initial.measuredBytes);
    expect(result.deletedFiles, 2);
    expect(result.after.measuredBytes, 0);
    expect(invalidations, 1);
    await manager.clear({ManagedCacheCategory.cache});
    expect(
      invalidations,
      1,
      reason: 'empty cleanup does not invalidate read caches',
    );
    expect(await first.read('bookmarks'), '["sifu"]');
    expect(
      await first.read('game/save/progress/level'),
      'essential-saved-progress',
    );
    expect(await first.read('wallet'), 'server-balance-cache-not-registered');
    expect(await second.read('game/en/sifu'), 'other-account');
    expect(await recovery.read('session-cookies'), 'protected-session-fixture');
    expect(
      await recovery.read('pending-operations'),
      'protected-correlation-fixture',
    );
    // The existing repository may download the same payload again after clear.
    await first.write('game/en/sifu', payload);
    expect(
      (await manager.measure()).measuredBytes,
      utf8.encode(payload).length,
    );
  });

  test('unselected and unregistered categories do not delete or pretend to be measured zero', () async {
    final store = _Controlled(MemoryJsonStore());
    await store.write('game/en/game', 'keep');
    final manager = AccountManagedJsonCache(store, current: () => true);
    final result = await manager.clear({ManagedCacheCategory.images});
    expect(result.deletedFiles, 0);
    expect(result.complete, isFalse);
    expect(result.unavailableCategories, {ManagedCacheCategory.images});
    expect(
      result.after.measuredCategories.contains(ManagedCacheCategory.images),
      isFalse,
    );
    expect(await store.read('game/en/game'), 'keep');
  });

  test(
    'changed payload is skipped, with an opaque issue and actual after size',
    () async {
      final store = _Controlled(MemoryJsonStore())..replaceKey = 'game/en/game';
      await store.write('game/en/game', 'old');
      final result = await AccountManagedJsonCache(
        store,
        current: () => true,
      ).clear({ManagedCacheCategory.cache});
      expect(result.deletedFiles, 0);
      expect(result.issues.values, [ManagedCacheIssue.changedSinceMeasurement]);
      expect(result.issues.keys.single, matches(RegExp(r'^[a-f0-9]{64}$')));
      expect(
        result.after.measuredBytes,
        utf8.encode('new-server-cache').length,
      );
    },
  );

  test(
    'failed after-scan releases fenced readers and a later measure recovers',
    () async {
      final store = _Controlled(MemoryJsonStore());
      await store.write('game/en/game', 'old');
      var scans = 0;
      var resumed = false;
      store.beforeKeys = () async {
        scans++;
        if (scans == 2) {
          expect(resumed, isFalse);
          throw StateError('Cannot measure after cleanup');
        }
      };
      final cache = AccountManagedJsonCache(
        store,
        current: () => true,
        beforeClear: () async {},
        onCleared: () => resumed = true,
      );
      await expectLater(
        cache.clear({ManagedCacheCategory.cache}),
        throwsStateError,
      );
      expect(resumed, isTrue);
      expect((await cache.measure()).measuredBytes, 0);
    },
  );

  test('concurrent removal completes without claiming its bytes', () async {
    final store = _Controlled(MemoryJsonStore())..removeKey = 'game/en/game';
    await store.write('game/en/game', 'old');
    final result = await AccountManagedJsonCache(
      store,
      current: () => true,
    ).clear({ManagedCacheCategory.cache});
    expect(result.complete, isTrue);
    expect(result.before.measuredBytes, 3);
    expect(result.after.measuredBytes, 0);
    expect(result.deletedBytes, 0);
  });

  test('partial failure retains the failed file; explicit retry clears its real remaining bytes', () async {
    final store = _Controlled(MemoryJsonStore())..failKey = 'game/en/fail';
    await store.write('game/en/fail', 'failed');
    await store.write('game/en/success', 'success');
    final manager = AccountManagedJsonCache(store, current: () => true);
    final first = await manager.clear({ManagedCacheCategory.cache});
    expect(first.complete, isFalse);
    expect(first.deletedFiles, 1);
    expect(first.after.measuredBytes, 6);
    expect(await store.read('game/en/fail'), 'failed');
    store.failKey = null;
    final retried = await manager.clear({ManagedCacheCategory.cache});
    expect(retried.complete, isTrue);
    expect(retried.deletedBytes, 6);
    expect(retried.after.measuredBytes, 0);
  });

  test('account replacement during enumeration rejects stale inventory and performs no delete', () async {
    var current = true;
    final store = _Controlled(MemoryJsonStore());
    await store.write('game/en/private', 'keep');
    store.afterRead = (_) async {
      current = false;
    };
    final manager = AccountManagedJsonCache(store, current: () => current);
    await expectLater(
      manager.clear({ManagedCacheCategory.cache}),
      throwsStateError,
    );
    expect(await store.inner.read('game/en/private'), 'keep');
  });

  test('store without atomic conditional removal is not cleared', () async {
    final store = MemoryJsonStore();
    await store.write('game/en/private', 'keep');
    final result = await AccountManagedJsonCache(
      store,
      current: () => true,
    ).clear({ManagedCacheCategory.cache});
    expect(result.complete, isFalse);
    expect(result.issues.values, [ManagedCacheIssue.unavailable]);
    expect(await store.read('game/en/private'), 'keep');
  });

  test('account wrapper on an unsupported store reports unavailable without deleting', () async {
    final store = AccountJsonStore(MemoryJsonStore(), 'supported-reader-only');
    await store.write('game/en/private', 'keep');
    final result = await AccountManagedJsonCache(
      store,
      current: () => true,
    ).clear({ManagedCacheCategory.cache});
    expect(result.issues.values, [ManagedCacheIssue.unavailable]);
    expect(await store.read('game/en/private'), 'keep');
  });

  test(
    'disk directory resolution is lazy and can recover after an error',
    () async {
      final root = await _ownedRoot();
      var opens = 0;
      final disk = FileJsonStore.lazy(() async {
        if (++opens == 1) throw StateError('Path temporarily unavailable');
        return root;
      });
      expect(opens, 0);
      await expectLater(disk.read('game/en/demo'), throwsStateError);
      await disk.write('game/en/demo', 'restored');
      expect(await disk.read('game/en/demo'), 'restored');
      expect(opens, 2);
    },
  );

  test('reads wait for earlier writes and deletions on disk', () async {
    final root = await Directory.systemTemp.createTemp('p2e-cache-read-');
    addTearDown(() => root.delete(recursive: true));
    final store = FileJsonStore(Future.value(root));
    await store.write('game/en/demo', 'old');
    final update = store.write('game/en/demo', 'new');
    final afterWrite = store.read('game/en/demo');
    final removal = store.delete('game/en/demo');
    final afterDelete = store.read('game/en/demo');
    await update;
    await removal;
    expect(await afterWrite, 'new');
    expect(await afterDelete, isNull);
  });

  test('real per-key queue preserves new data whether write precedes or follows conditional delete', () async {
    final root = await _ownedRoot();
    final store = FileJsonStore(Future.value(root));
    await store.write('game/en/game', 'old');
    final writeFirst = store.write('game/en/game', 'new');
    final staleDelete = store.deleteIfUnchanged('game/en/game', 'old');
    await writeFirst;
    expect(await staleDelete, isFalse);
    expect(await store.read('game/en/game'), 'new');
    final deleteFirst = store.deleteIfUnchanged('game/en/game', 'new');
    final writeNext = store.write('game/en/game', 'latest');
    expect(await deleteFirst, isTrue);
    await writeNext;
    expect(await store.read('game/en/game'), 'latest');
  });
}
