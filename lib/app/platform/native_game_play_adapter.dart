import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/account_json_store.dart';
import '../../core/storage/json_store.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/platform/daily_play_limit.dart';
import '../../shared/platform/game_play_history.dart';
import '../../shared/preferences/device_locale_preference.dart';
import '../../shared/session/session.dart';
import 'game_play_history_store.dart';

// PLATFORM(PE-023): only Android can measure another app's foreground time.
// Other platforms have no handler; every call then reports nothing.

final nativeGamePlayProvider = Provider<NativeGamePlay?>((ref) {
  final scope = ref.watch(sessionScopeProvider);
  final status = ref.watch(sessionControllerProvider);
  final user = scope.userId;
  final durable = ref.watch(gamePlayHistoryStoreProvider);
  if (user == null || durable == null || status != SessionStatus.signedIn) {
    return null;
  }
  return NativeGamePlay(
    AccountJsonStore(durable, user),
    current: () =>
        ref.mounted &&
        ref.read(sessionScopeProvider) == scope &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn,
    readLimit: () async {
      final read = ref.read(readDailyPlayLimitProvider);
      return ref.read(dailyPlayLimitProvider) ?? await read?.call();
    },
    readHtml5Today: () => readTodayGamePlay(ref.read(gamePlayHistoryProvider)),
    strings: () => lookupAppLocalizations(
      Locale(ref.read(deviceLocalePreferenceProvider)),
    ),
  );
});

/// Installed games the account has opened through MyGame, their measured play
/// today, and the in-game reminder for the daily limit.
final class NativeGamePlay {
  NativeGamePlay(
    this._store, {
    required this._current,
    required this._readLimit,
    required this._readHtml5Today,
    required this._strings,
  });

  static const storageKey = 'responsible-native-games';
  static const channel = MethodChannel('ir.mci.mygame.p2e/responsible_usage');

  final JsonStore _store;
  final bool Function() _current;
  final Future<DailyPlayLimit?> Function() _readLimit;
  final Future<Duration?> Function() _readHtml5Today;
  final AppLocalizations Function() _strings;

  Future<List<String>> packages() async {
    final raw = await _store.read(storageKey);
    if (raw == null) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return [
      for (final value in decoded)
        if (value is String && value.isNotEmpty) value,
    ];
  }

  Future<Duration> today() async {
    if (!_current()) return Duration.zero;
    final tracked = await packages();
    if (tracked.isEmpty || !_current()) return Duration.zero;
    try {
      final milliseconds = await channel.invokeMethod<Object?>('readToday', {
        'packages': tracked,
      });
      if (!_current() || milliseconds is! int || milliseconds <= 0) {
        return Duration.zero;
      }
      return Duration(milliseconds: milliseconds);
    } on PlatformException {
      return Duration.zero;
    } on MissingPluginException {
      return Duration.zero;
    }
  }

  /// Call while MyGame is still in the foreground, right before [package]
  /// opens. It never prevents the game from opening.
  Future<void> willLaunch(String package) async {
    if (package.isEmpty || !_current()) return;
    try {
      final tracked = await packages();
      if (!tracked.contains(package)) {
        if (!_current()) return;
        await _store.write(storageKey, jsonEncode([...tracked, package]));
      }
      final limit = await _readLimit();
      if (limit == null || limit.duration <= Duration.zero) return;
      final html5 = await _readHtml5Today() ?? Duration.zero;
      if (!_current()) return;
      final s = _strings();
      await channel.invokeMethod<void>('watchLimit', {
        'packages': await packages(),
        'otherMilliseconds': html5.inMilliseconds,
        'limitMilliseconds': limit.duration.inMilliseconds,
        'runningTitle': s.responsibleNativeWatchTitle,
        'runningBody': s.responsibleNativeWatchBody,
        'reachedTitle': s.accountResponsibleReached,
        'reachedBody': limit.action == DailyPlayLimitAction.lock
            ? s.responsibleNativeReachedLocked
            : s.responsibleNativeReachedReminder,
      });
    } on Object {
      // Measuring and reminding are best effort; launching is not.
    }
  }
}
