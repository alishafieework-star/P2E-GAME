import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/storage/file_json_store.dart';
import '../../core/storage/json_store.dart';
import '../../features/shop/shop_lifecycle.dart';

/// Durable references/retry metadata, physically separate from disposable cache.
final sessionRecoveryStoreProvider = Provider<JsonStore>(
  (_) => FileJsonStore(
    getApplicationSupportDirectory().then(
      (root) => Directory('${root.path}/session-recovery'),
    ),
  ),
);
final pendingOperationJournalProvider = Provider<PendingOperationJournal>(
  (ref) => PendingOperationJournal(ref.watch(sessionRecoveryStoreProvider)),
);

final pushUnbindRetryProvider = Provider<PushUnbindRetryStore>(
  (ref) => PushUnbindRetryStore(ref.watch(sessionRecoveryStoreProvider)),
);

final class PushUnbindRetryStore {
  PushUnbindRetryStore(this.store);
  final JsonStore store;
  Future<void> _writes = Future.value();
  Future<Set<String>> _read() async {
    final raw = await store.read('push-unbind-retries');
    return raw == null ? {} : Set<String>.from(jsonDecode(raw) as List);
  }

  Future<bool> contains(String id) async {
    await _writes;
    return (await _read()).contains(id);
  }

  Future<void> set(String id, bool retry) {
    final operation = _writes.then((_) async {
      final ids = await _read();
      retry ? ids.add(id) : ids.remove(id);
      await store.write('push-unbind-retries', jsonEncode(ids.toList()));
    });
    _writes = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }
}
