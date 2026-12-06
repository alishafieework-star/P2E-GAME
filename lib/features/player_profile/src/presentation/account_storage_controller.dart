import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/platform/device_storage.dart';
import '../../../../shared/platform/managed_cache.dart';
import '../../../../shared/session/session.dart';

final accountStoragePortProvider = Provider<ManagedCache?>((_) => null);
final imageCacheRetentionPortProvider = Provider<CacheRetentionPort?>(
  (_) => null,
);
final downloadCacheRetentionPortProvider = Provider<CacheRetentionPort?>(
  (_) => null,
);
final reelCacheRetentionPortProvider = Provider<CacheRetentionPort?>(
  (_) => null,
);
final cacheRetentionProvider = FutureProvider.autoDispose
    .family<CacheRetention?, Provider<CacheRetentionPort?>>((ref, provider) {
      ref.watch(sessionScopeProvider);
      if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
        return null;
      }
      return ref.watch(provider)?.readRetention();
    });
final deviceStoragePortProvider = Provider<DeviceStoragePort?>((_) => null);
final cacheSizeLimitPortProvider = Provider<CacheSizeLimitPort?>((_) => null);
final cacheSizeLimitProvider = FutureProvider.autoDispose<CacheSizeLimit?>((
  ref,
) {
  ref.watch(sessionScopeProvider);
  if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
    return null;
  }
  return ref.watch(cacheSizeLimitPortProvider)?.readLimit();
});

final accountDeviceStorageProvider =
    FutureProvider.autoDispose<DeviceStorageUsage?>((ref) async {
      ref.watch(sessionScopeProvider);
      if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
        return null;
      }
      return ref.watch(deviceStoragePortProvider)?.readUsage();
    });

enum StorageProblem { unavailable, measurement, partialCleanup, cleanup }

final class AccountStorageState {
  AccountStorageState({
    this.inventory,
    Set<ManagedCacheCategory>? selected,
    this.loading = false,
    this.clearing = false,
    this.problem,
  }) : selected = Set.unmodifiable(selected ?? const {}),
       hasSelection = selected != null;

  final ManagedCacheInventory? inventory;
  final Set<ManagedCacheCategory> selected;
  final bool hasSelection;
  final bool loading, clearing;
  final StorageProblem? problem;
  bool get busy => loading || clearing;
  int get selectedBytes {
    var result = 0;
    for (final entry in inventory?.categories ?? const <ManagedCacheUsage>[]) {
      if (selected.contains(entry.category)) result += entry.bytes;
    }
    return result;
  }
}

final accountStorageControllerProvider =
    NotifierProvider.autoDispose<AccountStorageController, AccountStorageState>(
      AccountStorageController.new,
    );

/// P-07: only the injected app-owned cache port can measure/delete. Generation
/// and account guards prevent late measurement/clear results crossing sessions.
class AccountStorageController extends Notifier<AccountStorageState> {
  int _generation = 0;

  @override
  AccountStorageState build() {
    ref.watch(sessionScopeProvider);
    final signedIn =
        ref.watch(sessionControllerProvider) == SessionStatus.signedIn;
    final port = ref.watch(accountStoragePortProvider);
    _generation++;
    if (!signedIn || port == null) {
      return AccountStorageState(problem: StorageProblem.unavailable);
    }
    final generation = _generation;
    scheduleMicrotask(() {
      if (ref.mounted && _generation == generation) unawaited(refresh());
    });
    return AccountStorageState(loading: true);
  }

  bool _current(int generation, SessionScope scope, ManagedCache port) =>
      ref.mounted &&
      _generation == generation &&
      ref.read(sessionScopeProvider) == scope &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn &&
      identical(ref.read(accountStoragePortProvider), port);

  void toggle(ManagedCacheCategory category) {
    if (state.busy ||
        !(state.inventory?.measuredCategories.contains(category) ?? false)) {
      return;
    }
    final selected = {...state.selected};
    if (!selected.remove(category)) selected.add(category);
    state = AccountStorageState(
      inventory: state.inventory,
      selected: selected,
      problem: state.problem,
    );
  }

  Future<void> refresh() async {
    if (state.clearing) return;
    final port = ref.read(accountStoragePortProvider);
    final scope = ref.read(sessionScopeProvider);
    if (port == null ||
        ref.read(sessionControllerProvider) != SessionStatus.signedIn) {
      return;
    }
    final generation = ++_generation;
    final previous = state;
    state = AccountStorageState(
      inventory: previous.inventory,
      selected: previous.hasSelection ? previous.selected : null,
      loading: true,
    );
    try {
      final inventory = await port.measure();
      if (!_current(generation, scope, port)) return;
      state = AccountStorageState(
        inventory: inventory,
        selected: !previous.hasSelection
            ? inventory.measuredCategories
            : previous.selected.intersection(inventory.measuredCategories),
      );
    } on Object {
      if (!_current(generation, scope, port)) return;
      state = AccountStorageState(
        selected: previous.hasSelection ? previous.selected : null,
        problem: StorageProblem.measurement,
      );
    }
  }

  Future<void> clearSelected() async {
    if (state.busy || state.selectedBytes == 0) return;
    final port = ref.read(accountStoragePortProvider);
    final scope = ref.read(sessionScopeProvider);
    if (port == null ||
        ref.read(sessionControllerProvider) != SessionStatus.signedIn) {
      return;
    }
    final generation = ++_generation;
    final previous = state;
    state = AccountStorageState(
      inventory: previous.inventory,
      selected: previous.selected,
      clearing: true,
    );
    try {
      final result = await port.clear(previous.selected);
      if (!_current(generation, scope, port)) return;
      state = AccountStorageState(
        inventory: result.after,
        selected: previous.selected.intersection(
          result.after.measuredCategories,
        ),
        problem: result.complete ? null : StorageProblem.partialCleanup,
      );
    } on Object {
      if (!_current(generation, scope, port)) return;
      // The port may have removed a subset before failing. Never retain the old
      // inventory as a claimed current measurement. Retry measures afresh.
      state = AccountStorageState(
        selected: previous.selected,
        problem: StorageProblem.cleanup,
      );
    } finally {
      if (_current(generation, scope, port)) {
        ref.invalidate(accountDeviceStorageProvider);
      }
    }
  }
}
