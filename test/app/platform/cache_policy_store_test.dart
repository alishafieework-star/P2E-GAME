import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/cache_policy_store.dart';
import 'package:mygame_p2e/core/storage/account_json_store.dart';
import 'package:mygame_p2e/core/storage/file_json_store.dart';
import 'package:mygame_p2e/core/storage/memory_json_store.dart';

void main() {
  test(
    'migration cannot overwrite a queued Save or enter a retired account',
    () async {
      final old = MemoryJsonStore();
      final durable = MemoryJsonStore();
      const key = 'preferences/reel-cache-retention';
      await old.write(key, 'week');
      var current = true;
      final policies = MigratingCachePolicyStore(
        durable,
        old,
        current: () => current,
      );
      await Future.wait<Object?>([
        policies.read(key),
        policies.write(key, 'month'),
      ]);
      expect(await durable.read(key), 'month');
      current = false;
      await expectLater(policies.write(key, 'never'), throwsStateError);
      expect(await durable.read(key), 'month');
    },
  );
  test(
    'account policies migrate and survive disposal of the cache directory',
    () async {
      final root = await Directory.systemTemp.createTemp('cache-policy-test-');
      addTearDown(() => root.delete(recursive: true));
      final cache = Directory('${root.path}/cache');
      final durable = Directory('${root.path}/support');
      JsonStorePair stores(String id) => (
        store: AccountJsonStore(FileJsonStore(Future.value(durable)), id),
        legacy: AccountJsonStore(FileJsonStore(Future.value(cache)), id),
      );
      final first = stores('account-a');
      final other = stores('account-b');
      const key = 'preferences/image-cache-retention';
      await first.legacy.write(key, 'week');
      await other.store.write(key, 'never');
      final policies = MigratingCachePolicyStore(
        first.store,
        first.legacy,
        current: () => true,
      );
      expect(await policies.read(key), 'week');
      await policies.write(key, 'month');
      await cache.delete(recursive: true);

      final restarted = stores('account-a');
      final afterRestart = MigratingCachePolicyStore(
        restarted.store,
        restarted.legacy,
        current: () => true,
      );
      expect(await afterRestart.read(key), 'month');
      expect(await other.store.read(key), 'never');
      expect(await restarted.legacy.read(key), isNull);
    },
  );
}

typedef JsonStorePair = ({AccountJsonStore store, AccountJsonStore legacy});
