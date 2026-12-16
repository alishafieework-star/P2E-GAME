import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/account_json_store.dart';
import '../../core/storage/json_store.dart';
import '../../core/time/clock.dart';
import '../../shared/platform/game_play_history.dart';
import '../../shared/session/session.dart';
import 'game_details_store.dart';
import 'game_play_history_store.dart';
import 'native_game_play_adapter.dart';

final accountGamePlayHistoryProvider = Provider<AccountGamePlayHistory?>((ref) {
  final scope = ref.watch(sessionScopeProvider);
  final status = ref.watch(sessionControllerProvider);
  final user = scope.userId;
  if (user == null || status != SessionStatus.signedIn) return null;
  final monotonic = Stopwatch()..start();
  final durable = ref.watch(gamePlayHistoryStoreProvider);
  final legacy = AccountJsonStore(
    ref.watch(gameDetailsCacheStoreProvider),
    user,
  );
  final history = AccountGamePlayHistory(
    durable == null ? legacy : AccountJsonStore(durable, user),
    legacy: durable == null ? null : legacy,
    clock: ref.watch(clockProvider),
    elapsed: () => monotonic.elapsed,
    current: () =>
        ref.mounted &&
        ref.read(sessionScopeProvider) == scope &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn,
  );
  ref.onDispose(() => unawaited(history.retire()));
  return history;
});

/// D-336. This on-device history is an account-scoped observation. It does not
/// read OS app totals, determine payment/rewards, or confirm a server policy.
final class AccountGamePlayHistory implements GamePlayHistory {
  AccountGamePlayHistory(
    this._store, {
    required this._clock,
    required this._elapsed,
    required this._current,
    this._legacy,
  });

  static const storageKey = 'responsible-html5-play';
  static const _retentionDays = 14;
  static const _checkpoint = Duration(minutes: 1);

  final JsonStore _store;
  final JsonStore? _legacy;
  final Clock _clock;
  final Duration Function() _elapsed;
  final bool Function() _current;
  final _pending = <String, Map<String, int>>{};
  Future<void> _tail = Future.value();
  _Recording? _active;

  @override
  ActiveGamePlay? begin(String gameId) {
    if (!_current() || gameId.isEmpty) return null;
    if (_active case final previous?) {
      unawaited(previous.finish().catchError((Object _) {}));
    }
    return _active = _Recording(
      this,
      gameId,
      _clock.now().toLocal(),
      _elapsed(),
    );
  }

  List<DateTime> _dates() {
    final today = _clock.now().toLocal();
    return [
      for (var offset = _retentionDays - 1; offset >= 0; offset--)
        DateTime.utc(today.year, today.month, today.day - offset),
    ];
  }

  String _key(DateTime date) => DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).toIso8601String().split('T').first;

  Future<T> _serialize<T>(Future<T> Function() operation) {
    final result = _tail.then((_) => operation());
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  Future<Map<String, Map<String, int>>> _read() async {
    final saved = await _store.read(storageKey);
    final raw = saved ?? await _legacy?.read(storageKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid stored game history');
    }
    final keep = _dates().map(_key).toSet();
    final result = <String, Map<String, int>>{};
    for (final entry in decoded.entries.where(
      (entry) => keep.contains(entry.key),
    )) {
      final games = entry.value;
      if (games is! Map<String, dynamic> ||
          games.entries.any(
            (game) =>
                game.key.isEmpty ||
                game.value is! int ||
                (game.value as int) <= 0,
          )) {
        throw const FormatException('Invalid stored game durations');
      }
      result[entry.key] = Map<String, int>.from(games);
    }
    // Migration shares the history queue with recording, flush and erasure.
    // A surviving legacy file must never replace a newer durable observation.
    if (saved == null && _legacy != null) {
      if (!_current()) throw StateError('Game history account changed');
      await _store.write(storageKey, jsonEncode(result));
      if (!_current()) throw StateError('Game history account changed');
      await _legacy.delete(storageKey);
    }
    return result;
  }

  Future<Map<String, Map<String, int>>> _flush() async {
    final history = await _read();
    if (!_current()) throw StateError('Game history account changed');
    if (_pending.isEmpty) return history;
    final keep = _dates().map(_key).toSet();
    for (final entry in _pending.entries.where(
      (entry) => keep.contains(entry.key),
    )) {
      final games = history.putIfAbsent(entry.key, () => {});
      for (final game in entry.value.entries) {
        games.update(
          game.key,
          (value) => value + game.value,
          ifAbsent: () => game.value,
        );
      }
    }
    await _store.write(storageKey, jsonEncode(history));
    _pending.clear();
    return history;
  }

  Future<void> _add(String id, DateTime from, DateTime to) =>
      _serialize(() async {
        if (!_current()) return;
        final oldest = _dates().first;
        final cutoff = DateTime(oldest.year, oldest.month, oldest.day);
        var cursor = from.isBefore(cutoff) ? cutoff : from;
        while (cursor.isBefore(to)) {
          final midnight = DateTime(cursor.year, cursor.month, cursor.day + 1);
          final end = to.isBefore(midnight) ? to : midnight;
          final microseconds = end.difference(cursor).inMicroseconds;
          final games = _pending.putIfAbsent(_key(cursor), () => {});
          games.update(
            id,
            (total) => total + microseconds,
            ifAbsent: () => microseconds,
          );
          cursor = end;
        }
        await _flush();
      });

  @override
  Future<List<GamePlayDay>> readRecent() async {
    // Include the uncheckpointed part of the one active interval so a daily
    // limit can be evaluated at its boundary rather than a minute later.
    await _active?._capture();
    return _serialize(() async {
      if (!_current()) throw StateError('Game history account changed');
      final history = await _flush();
      if (!_current()) throw StateError('Game history account changed');
      return [
        for (final date in _dates())
          (
            date: date,
            games: Map.unmodifiable(
              (history[_key(date)] ?? const <String, int>{}).map(
                (id, microseconds) =>
                    MapEntry(id, Duration(microseconds: microseconds)),
              ),
            ),
          ),
      ];
    });
  }

  /// D-375: persist before normal logout/switch; only confirmed deletion erases.
  Future<void> flushForSessionEnd() async {
    await _active?.finish();
    await _serialize(() async {
      if (!_current()) throw StateError('Game history account changed');
      await _flush();
    });
  }

  /// Called only after confirmed account deletion, after Stage shutdown.
  Future<void> clear() async {
    await _active?.finish();
    await _serialize(() async {
      if (!_current()) return;
      _pending.clear();
      await _store.delete(storageKey);
      await _store.delete(NativeGamePlay.storageKey);
      if (!_current()) throw StateError('Game history account changed');
      await _legacy?.delete(storageKey);
    });
  }

  Future<void> retire() async {
    try {
      await _active?.finish();
    } on Object {
      // A retired account's write cannot prevent session teardown.
    }
  }
}

final class _Recording implements ActiveGamePlay {
  _Recording(this.history, this.id, this.start, this._position)
    : _origin = _position {
    _timer = Timer.periodic(AccountGamePlayHistory._checkpoint, (_) {
      unawaited(_capture().catchError((Object _) {}));
    });
  }

  final AccountGamePlayHistory history;
  final String id;
  final DateTime start;
  final Duration _origin;
  Duration _position;
  late final Timer _timer;
  Future<void>? _finished;
  Future<void> _lastWrite = Future.value();

  Future<void> _capture() {
    final end = history._elapsed();
    final from = _position;
    if (end <= from) return _lastWrite;
    _position = end;
    return _lastWrite = history._add(
      id,
      start.add(from - _origin),
      start.add(end - _origin),
    );
  }

  @override
  Future<void> finish() {
    _timer.cancel();
    if (identical(history._active, this)) history._active = null;
    return _finished ??= _capture();
  }
}
