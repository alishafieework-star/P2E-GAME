import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'device_audio_preferences.dart';

/// D-284: game-specific multipliers can attenuate, never bypass a global mute.
final class GameAudioMultipliers {
  const GameAudioMultipliers() : _values = const {};
  GameAudioMultipliers.fromValues(Map<AudioVolume, int> values)
    : _values = Map.unmodifiable(values) {
    if (values.entries.any(
      (e) => !channels.contains(e.key) || !e.key.accepts(e.value),
    )) {
      throw const FormatException('Invalid game audio multiplier');
    }
  }
  static const channels = [
    AudioVolume.master,
    AudioVolume.music,
    AudioVolume.effects,
    AudioVolume.voice,
  ];
  final Map<AudioVolume, int> _values;
  int operator [](AudioVolume channel) => _values[channel] ?? 100;
  bool get isGlobal => channels.every((c) => this[c] == 100);
  GameAudioMultipliers withLevel(AudioVolume channel, int level) =>
      GameAudioMultipliers.fromValues({..._values, channel: level});
  DeviceAudioLevels apply(DeviceAudioLevels global) =>
      DeviceAudioLevels.fromValues({
        for (final channel in AudioVolume.values)
          channel: channel == AudioVolume.menu
              ? global[channel]
              : (global[channel] * this[channel] / 100).round(),
      });
  List<int> toList() => [for (final channel in channels) this[channel]];
}

typedef GameAudioOverrides = Map<String, GameAudioMultipliers>;

bool _validId(String id) =>
    id.isNotEmpty && id.length <= 200 && !id.runes.any((r) => r < 32);

abstract interface class GameAudioStore {
  Future<GameAudioOverrides> read();
  Future<void> write(GameAudioOverrides overrides);
}

final class SharedPrefsGameAudioStore implements GameAudioStore {
  const SharedPrefsGameAudioStore();
  static const key = 'pref.gameAudio.v1';
  @override
  Future<GameAudioOverrides> read() async {
    final raw = (await SharedPreferences.getInstance()).getString(key);
    if (raw == null || raw.length > 200000) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map || decoded.length > 500) return const {};
      final result = <String, GameAudioMultipliers>{};
      for (final entry in decoded.entries) {
        if (entry.key is! String ||
            !_validId(entry.key as String) ||
            entry.value is! List) {
          continue;
        }
        final levels = entry.value as List;
        if (levels.length != 4 ||
            levels.any((v) => v is! int || v < 0 || v > 100)) {
          continue;
        }
        final value = GameAudioMultipliers.fromValues({
          for (final (index, channel) in GameAudioMultipliers.channels.indexed)
            channel: levels[index] as int,
        });
        if (!value.isGlobal) result[entry.key as String] = value;
      }
      return Map.unmodifiable(result);
    } on FormatException {
      return const {};
    }
  }

  @override
  Future<void> write(GameAudioOverrides overrides) async {
    if (overrides.length > 500 || overrides.keys.any((id) => !_validId(id))) {
      throw const FormatException('Invalid game audio preferences');
    }
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode({
      for (final entry in overrides.entries) entry.key: entry.value.toList(),
    });
    if (!await prefs.setString(key, encoded)) {
      await prefs.reload();
      throw StateError('Game audio preferences could not be saved');
    }
  }
}

final class _MemoryGameAudioStore implements GameAudioStore {
  GameAudioOverrides value = const {};
  @override
  Future<GameAudioOverrides> read() async => value;
  @override
  Future<void> write(GameAudioOverrides overrides) async =>
      value = Map.unmodifiable(overrides);
}

final deviceGameAudioStoreProvider = Provider<GameAudioStore>(
  (_) => _MemoryGameAudioStore(),
);
final deviceGameAudioOverridesProvider =
    AsyncNotifierProvider<GameAudioController, GameAudioOverrides>(
      GameAudioController.new,
    );

class GameAudioController extends AsyncNotifier<GameAudioOverrides> {
  Future<void> _writes = Future.value();
  @override
  Future<GameAudioOverrides> build() =>
      ref.watch(deviceGameAudioStoreProvider).read();
  Future<void> set(String gameId, GameAudioMultipliers? value) {
    if (!_validId(gameId)) throw const FormatException('Invalid game ID');
    return _commit(
      (current) => {
        for (final entry in current.entries)
          if (entry.key != gameId) entry.key: entry.value,
        if (value != null && !value.isGlobal) gameId: value,
      },
    );
  }

  Future<void> reset() => _commit((_) => const {});
  Future<void> _commit(GameAudioOverrides Function(GameAudioOverrides) change) {
    final operation = _writes.then((_) async {
      if (!ref.mounted) return;
      final current = await future;
      if (!ref.mounted) return;
      final store = ref.read(deviceGameAudioStoreProvider),
          next = Map<String, GameAudioMultipliers>.unmodifiable(
            change(current),
          );
      await store.write(next);
      if (ref.mounted &&
          identical(store, ref.read(deviceGameAudioStoreProvider))) {
        state = AsyncData(next);
      }
    });
    _writes = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }
}

/// Unrestored/failed preferences never start game output at an assumed gain.
final gameAudioLevelsProvider = Provider.autoDispose
    .family<AsyncValue<DeviceAudioLevels>, String>((ref, gameId) {
      final global = ref.watch(deviceAudioLevelsProvider),
          games = ref.watch(deviceGameAudioOverridesProvider);
      if (global.hasError) return AsyncError(global.error!, global.stackTrace!);
      if (games.hasError) return AsyncError(games.error!, games.stackTrace!);
      if (global.isLoading ||
          games.isLoading ||
          global.value == null ||
          games.value == null) {
        return const AsyncLoading();
      }
      return AsyncData(
        (games.value![gameId] ?? const GameAudioMultipliers()).apply(
          global.value!,
        ),
      );
    });
