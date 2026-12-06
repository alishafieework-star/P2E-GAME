import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_storage_controller.dart';
import 'package:mygame_p2e/shared/platform/managed_cache.dart';
import 'package:mygame_p2e/shared/session/session.dart';

ManagedCacheInventory inventory(Map<ManagedCacheCategory, int> sizes) =>
    ManagedCacheInventory([
      for (final entry in sizes.entries)
        ManagedCacheUsage(category: entry.key, bytes: entry.value, files: 1),
    ]);

class ControlledCache implements ManagedCache {
  ControlledCache(this.data);
  ManagedCacheInventory data;
  Completer<ManagedCacheInventory>? delayed;
  Completer<void>? clearing;
  bool failMeasure = false, failClear = false, partial = false;
  int clears = 0;
  Set<ManagedCacheCategory>? selected;

  @override
  Future<ManagedCacheInventory> measure() async {
    if (failMeasure) throw StateError('measurement failed');
    return delayed?.future ?? data;
  }

  @override
  Future<ManagedCacheClearResult> clear(
    Set<ManagedCacheCategory> selected,
  ) async {
    clears++;
    this.selected = {...selected};
    await clearing?.future;
    if (failClear) throw StateError('clear failed');
    final before = data;
    data = inventory({
      for (final entry in data.categories)
        entry.category: selected.contains(entry.category)
            ? partial
                  ? entry.bytes ~/ 2
                  : 0
            : entry.bytes,
    });
    return ManagedCacheClearResult(
      before: before,
      after: data,
      deletedFiles: 1,
      deletedBytes: before.measuredBytes - data.measuredBytes,
      issues: partial ? {'opaque-entry': ManagedCacheIssue.failed} : {},
    );
  }
}

Future<ProviderContainer> start(ManagedCache port) async {
  final container = ProviderContainer(
    overrides: [accountStoragePortProvider.overrideWithValue(port)],
  );
  addTearDown(container.dispose);
  container.read(sessionScopeProvider.notifier).advance('account-a');
  container
      .read(sessionControllerProvider.notifier)
      .update(SessionStatus.signedIn);
  container.listen(accountStorageControllerProvider, (_, _) {});
  await Future<void>.delayed(Duration.zero);
  return container;
}

void main() {
  test(
    'partial measurement selects only known categories; unknown is not zero',
    () async {
      final port = ControlledCache(
        inventory({ManagedCacheCategory.cache: 321}),
      );
      final container = await start(port);
      final state = container.read(accountStorageControllerProvider);
      expect(state.inventory!.measuredCategories, {ManagedCacheCategory.cache});
      expect(state.selected, {ManagedCacheCategory.cache});
      expect(state.selectedBytes, 321);
      final actions = container.read(accountStorageControllerProvider.notifier);
      actions.toggle(ManagedCacheCategory.images);
      expect(
        container.read(accountStorageControllerProvider).selected,
        state.selected,
      );
      actions.toggle(ManagedCacheCategory.cache);
      await actions.clearSelected();
      expect(port.clears, 0);
    },
  );

  test(
    'selected cleanup is single-flight; partial remaining bytes retry to zero',
    () async {
      final port = ControlledCache(
        inventory({
          ManagedCacheCategory.cache: 100,
          ManagedCacheCategory.images: 90,
        }),
      )..partial = true;
      final container = await start(port);
      final actions = container.read(accountStorageControllerProvider.notifier);
      actions.toggle(ManagedCacheCategory.images);
      port.clearing = Completer<void>();
      final pending = actions.clearSelected();
      await actions.clearSelected();
      expect(port.clears, 1);
      actions.toggle(ManagedCacheCategory.images);
      expect(port.selected, {ManagedCacheCategory.cache});
      port.clearing!.complete();
      await pending;
      final after = container.read(accountStorageControllerProvider);
      expect(after.problem, StorageProblem.partialCleanup);
      expect(after.selectedBytes, 50);
      expect(after.inventory!.measuredBytes, 140);
      port.partial = false;
      await actions.clearSelected();
      expect(container.read(accountStorageControllerProvider).selectedBytes, 0);
      expect(port.data.measuredBytes, 90);
      expect(container.read(accountStorageControllerProvider).problem, isNull);
    },
  );

  test(
    'failed cleanup and remeasurement preserve only the original selection',
    () async {
      final port = ControlledCache(
        inventory({
          ManagedCacheCategory.cache: 100,
          ManagedCacheCategory.images: 40,
        }),
      )..failClear = true;
      final container = await start(port);
      final actions = container.read(accountStorageControllerProvider.notifier);
      actions.toggle(ManagedCacheCategory.images);
      await actions.clearSelected();
      expect(
        container.read(accountStorageControllerProvider).inventory,
        isNull,
      );
      expect(
        container.read(accountStorageControllerProvider).problem,
        StorageProblem.cleanup,
      );
      port.failClear = false;
      port.failMeasure = true;
      await actions.refresh();
      port.failMeasure = false;
      await actions.refresh();
      expect(
        container.read(accountStorageControllerProvider).selectedBytes,
        100,
      );
      expect(container.read(accountStorageControllerProvider).selected, {
        ManagedCacheCategory.cache,
      });
    },
  );

  test(
    'measurement error is unavailable, explicit Retry does not fabricate zero',
    () async {
      final port = ControlledCache(inventory({ManagedCacheCategory.cache: 4}))
        ..failMeasure = true;
      final container = await start(port);
      expect(
        container.read(accountStorageControllerProvider).problem,
        StorageProblem.measurement,
      );
      expect(
        container.read(accountStorageControllerProvider).inventory,
        isNull,
      );
      port.failMeasure = false;
      await container.read(accountStorageControllerProvider.notifier).refresh();
      expect(container.read(accountStorageControllerProvider).selectedBytes, 4);
    },
  );

  test('late account-A measurement and cleanup never publish into signed-out scope', () async {
    final port = ControlledCache(inventory({ManagedCacheCategory.cache: 100}));
    final container = await start(port);
    final actions = container.read(accountStorageControllerProvider.notifier);
    port.delayed = Completer<ManagedCacheInventory>();
    final refresh = actions.refresh();
    container.read(sessionScopeProvider.notifier).advance(null);
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedOut);
    expect(
      container.read(accountStorageControllerProvider).problem,
      StorageProblem.unavailable,
    );
    port.delayed!.complete(inventory({ManagedCacheCategory.cache: 999}));
    await refresh;
    expect(container.read(accountStorageControllerProvider).inventory, isNull);
    port.delayed = null;
    container.read(sessionScopeProvider.notifier).advance('account-a');
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
    container.read(accountStorageControllerProvider);
    await Future<void>.delayed(Duration.zero);
    port.clearing = Completer<void>();
    final clear = container
        .read(accountStorageControllerProvider.notifier)
        .clearSelected();
    container.read(sessionScopeProvider.notifier).advance('account-b');
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedOut);
    expect(container.read(accountStorageControllerProvider).inventory, isNull);
    port.clearing!.complete();
    await clear;
    expect(container.read(accountStorageControllerProvider).inventory, isNull);
  });

  test('inventory rejects duplicate and negative measurements', () {
    expect(
      () => ManagedCacheInventory([
        const ManagedCacheUsage(
          category: ManagedCacheCategory.cache,
          bytes: -1,
          files: 0,
        ),
      ]),
      throwsFormatException,
    );
    expect(
      () => ManagedCacheInventory([
        const ManagedCacheUsage(
          category: ManagedCacheCategory.cache,
          bytes: 1,
          files: 1,
        ),
        const ManagedCacheUsage(
          category: ManagedCacheCategory.cache,
          bytes: 2,
          files: 1,
        ),
      ]),
      throwsFormatException,
    );
  });
}
