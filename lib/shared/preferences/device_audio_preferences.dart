import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AudioVolume {
  master(80),
  music(60),
  effects(90),
  voice(70),
  menu(40);

  const AudioVolume(this.defaultLevel);
  final int defaultLevel;

  bool accepts(int level) => level >= 0 && level <= 100;
}

/// D-258: local volume levels for this installation of My Game.
final class DeviceAudioLevels {
  const DeviceAudioLevels() : _values = const {};
  DeviceAudioLevels.fromValues(Map<AudioVolume, int> values)
    : _values = Map.unmodifiable({
        for (final entry in values.entries)
          if (entry.key.accepts(entry.value)) entry.key: entry.value,
      });

  final Map<AudioVolume, int> _values;

  int operator [](AudioVolume channel) =>
      _values[channel] ?? channel.defaultLevel;

  DeviceAudioLevels withLevel(AudioVolume channel, int level) {
    if (!channel.accepts(level)) throw RangeError.range(level, 0, 100);
    return DeviceAudioLevels.fromValues({..._values, channel: level});
  }
}

abstract interface class DeviceAudioStore {
  Future<DeviceAudioLevels> read();
  Future<void> write(DeviceAudioLevels levels);
}

final class SharedPrefsDeviceAudioStore implements DeviceAudioStore {
  const SharedPrefsDeviceAudioStore();
  static const _key = 'pref.audioLevels.v1';

  @override
  Future<DeviceAudioLevels> read() async {
    final prefs = await SharedPreferences.getInstance();
    final parts = prefs.getString(_key)?.split(':');
    if (parts == null || parts.length != AudioVolume.values.length) {
      return const DeviceAudioLevels();
    }
    return DeviceAudioLevels.fromValues({
      for (final (index, channel) in AudioVolume.values.indexed)
        channel: int.tryParse(parts[index]) ?? channel.defaultLevel,
    });
  }

  @override
  Future<void> write(DeviceAudioLevels levels) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = AudioVolume.values
        .map((channel) => levels[channel])
        .join(':');
    if (!await prefs.setString(_key, encoded)) {
      await prefs.reload();
      throw StateError('Device audio defaults could not be saved');
    }
  }
}

final class _EphemeralDeviceAudioStore implements DeviceAudioStore {
  var _levels = const DeviceAudioLevels();

  @override
  Future<DeviceAudioLevels> read() async => _levels;

  @override
  Future<void> write(DeviceAudioLevels levels) async => _levels = levels;
}

final deviceAudioStoreProvider = Provider<DeviceAudioStore>(
  (_) => _EphemeralDeviceAudioStore(),
);

final deviceAudioLevelsProvider =
    AsyncNotifierProvider<DeviceAudioController, DeviceAudioLevels>(
      DeviceAudioController.new,
    );

class DeviceAudioController extends AsyncNotifier<DeviceAudioLevels> {
  Future<void> _writes = Future.value();

  @override
  Future<DeviceAudioLevels> build() =>
      ref.watch(deviceAudioStoreProvider).read();

  Future<void> setLevel(AudioVolume channel, int level) =>
      _commit((levels) => levels.withLevel(channel, level));

  Future<void> reset() => _commit((_) => const DeviceAudioLevels());

  Future<void> _commit(DeviceAudioLevels Function(DeviceAudioLevels) update) {
    final operation = _writes.then((_) async {
      if (!ref.mounted) return;
      final levels = await future;
      if (!ref.mounted) return;
      final store = ref.read(deviceAudioStoreProvider);
      final next = update(levels);
      await store.write(next);
      if (ref.mounted && identical(ref.read(deviceAudioStoreProvider), store)) {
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
