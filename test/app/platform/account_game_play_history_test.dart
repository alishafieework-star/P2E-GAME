import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/account_game_play_history.dart';
import 'package:mygame_p2e/core/storage/account_json_store.dart';
import 'package:mygame_p2e/core/storage/file_json_store.dart';
import 'package:mygame_p2e/core/storage/json_store.dart';
import 'package:mygame_p2e/core/storage/memory_json_store.dart';
import 'package:mygame_p2e/core/time/clock.dart';

class _Time implements Clock {
  DateTime wall = DateTime(2026, 12, 5, 23, 59, 40);
  Duration monotonic = Duration.zero;

  @override
  DateTime now() => wall;

  void advance(Duration delta) {
    monotonic += delta;
    wall = wall.add(delta);
  }

  AccountGamePlayHistory history(JsonStore store, {bool Function()? current}) =>
      AccountGamePlayHistory(
        store,
        clock: this,
        elapsed: () => monotonic,
        current: current ?? () => true,
      );
}

class _FailWrite implements JsonStore {
  final source = MemoryJsonStore();
  bool fail = true;

  @override
  Future<String?> read(String key) => source.read(key);
  @override
  Future<List<String>> keys() => source.keys();
  @override
  Future<void> delete(String key) => source.delete(key);
  @override
  Future<void> write(String key, String value) async {
    if (fail) throw const FileSystemException('Test write failure');
    await source.write(key, value);
  }
}

void main() {
  test(
    'migrates once to durable storage and survives disposable-cache eviction',
    () async {
      final root = await Directory.systemTemp.createTemp('p2e-game-play-');
      addTearDown(() => root.delete(recursive: true));
      final cacheRoot = Directory('${root.path}/cache');
      final supportRoot = Directory('${root.path}/support');
      final time = _Time();
      final legacy = AccountJsonStore(
        FileJsonStore(Future.value(cacheRoot)),
        'a',
      );
      final old = time.history(legacy);
      final game = old.begin('runner')!;
      time.advance(const Duration(seconds: 9));
      await game.finish();
      final durable = AccountJsonStore(
        FileJsonStore(Future.value(supportRoot)),
        'a',
      );
      final migrated = AccountGamePlayHistory(
        durable,
        legacy: legacy,
        clock: time,
        elapsed: () => time.monotonic,
        current: () => true,
      );
      await migrated.flushForSessionEnd();
      expect(await legacy.read(AccountGamePlayHistory.storageKey), isNull);
      // A stale legacy copy must never replace a newer durable record.
      await legacy.write(AccountGamePlayHistory.storageKey, '{}');
      expect((await migrated.readRecent()).last.games, {
        'runner': const Duration(seconds: 9),
      });
      await cacheRoot.delete(recursive: true);
      final reopened = time.history(
        AccountJsonStore(FileJsonStore(Future.value(supportRoot)), 'a'),
      );
      expect((await reopened.readRecent()).last.games, {
        'runner': const Duration(seconds: 9),
      });
      expect(
        (await time
                .history(
                  AccountJsonStore(
                    FileJsonStore(Future.value(supportRoot)),
                    'b',
                  ),
                )
                .readRecent())
            .last
            .games,
        isEmpty,
      );
      await migrated.clear();
      expect((await reopened.readRecent()).last.games, isEmpty);
    },
  );

  test(
    'persists two game durations across midnight in the verified namespace',
    () async {
      final root = await Directory.systemTemp.createTemp('p2e-game-play-');
      addTearDown(() => root.delete(recursive: true));
      final time = _Time();
      final store = FileJsonStore(Future.value(root));
      final a = AccountJsonStore(store, 'account-a');
      final history = time.history(a);
      final first = history.begin('puzzle')!;
      time.advance(const Duration(seconds: 30));
      final second = history.begin('racing')!;
      time.advance(const Duration(seconds: 15));
      await Future.wait([second.finish(), first.finish(), second.finish()]);
      final reopened = time.history(
        AccountJsonStore(FileJsonStore(Future.value(root)), 'account-a'),
      );
      final records = await reopened.readRecent();
      expect(records, hasLength(14));
      expect(records.first.games, isEmpty);
      expect(records[12].date, DateTime.utc(2026, 12, 5));
      expect(records[12].games, {'puzzle': const Duration(seconds: 20)});
      expect(records.last.games, {
        'puzzle': const Duration(seconds: 10),
        'racing': const Duration(seconds: 15),
      });
      final b = time.history(AccountJsonStore(store, 'account-b'));
      expect((await b.readRecent()).last.games, isEmpty);
      await b.clear();
      expect((await reopened.readRecent()).last.games, records.last.games);
      await reopened.clear();
      expect((await reopened.readRecent()).last.games, isEmpty);
    },
  );

  test('manual wall-clock adjustment cannot increase elapsed play', () async {
    final time = _Time();
    final history = time.history(MemoryJsonStore());
    final game = history.begin('runner')!;
    time.advance(const Duration(seconds: 3));
    time.wall = time.wall.add(const Duration(hours: 6));
    await game.finish();
    final result = await history.readRecent();
    expect(result[12].games, {'runner': const Duration(seconds: 3)});
    expect(result.last.games, isEmpty);
  });

  test(
    'write failure retains the exact delta and retry does not double-count it',
    () async {
      final time = _Time();
      final store = _FailWrite();
      final history = time.history(store);
      final game = history.begin('racing')!;
      time.advance(const Duration(seconds: 12));
      await expectLater(game.finish(), throwsA(isA<FileSystemException>()));
      store.fail = false;
      expect((await history.readRecent()).last.games, {
        'racing': const Duration(seconds: 12),
      });
      expect((await history.readRecent()).last.games, {
        'racing': const Duration(seconds: 12),
      });
      await expectLater(game.finish(), throwsA(isA<FileSystemException>()));
    },
  );

  testWidgets(
    'checkpoint persists completed minutes and retirement stops the timer',
    (tester) async {
      final time = _Time()..wall = DateTime(2026, 12, 5, 11);
      final store = MemoryJsonStore();
      final history = time.history(store);
      final game = history.begin('live')!;
      time.advance(const Duration(minutes: 1));
      await tester.pump(const Duration(minutes: 1));
      expect((await time.history(store).readRecent()).last.games, {
        'live': const Duration(minutes: 1),
      });
      time.advance(const Duration(seconds: 12));
      await history.retire();
      await game.finish();
      expect((await history.readRecent()).last.games, {
        'live': const Duration(seconds: 72),
      });
    },
  );

  test(
    'a replaced account can neither record nor read from the retired scope',
    () async {
      final time = _Time();
      final store = MemoryJsonStore();
      var current = true;
      final history = time.history(store, current: () => current);
      final game = history.begin('pending')!;
      time.advance(const Duration(seconds: 10));
      current = false;
      await game.finish();
      expect(history.begin('late'), isNull);
      await expectLater(history.readRecent(), throwsStateError);
      expect(await store.keys(), isEmpty);
    },
  );
}
