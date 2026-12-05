import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum HapticStrength { low, medium, high }

final class DeviceHapticSettings {
  const DeviceHapticSettings({
    this.vibration = true,
    this.game = true,
    this.keyboard = false,
    this.strength = HapticStrength.medium,
  });

  final bool vibration, game, keyboard;
  final HapticStrength strength;

  DeviceHapticSettings copyWith({
    bool? vibration,
    bool? game,
    bool? keyboard,
    HapticStrength? strength,
  }) => DeviceHapticSettings(
    vibration: vibration ?? this.vibration,
    game: game ?? this.game,
    keyboard: keyboard ?? this.keyboard,
    strength: strength ?? this.strength,
  );
}

abstract interface class DeviceHapticStore {
  Future<DeviceHapticSettings> read();
  Future<void> write(DeviceHapticSettings settings);
}

final class SharedPrefsDeviceHapticStore implements DeviceHapticStore {
  const SharedPrefsDeviceHapticStore();
  static const _key = 'pref.haptics.v1';

  @override
  Future<DeviceHapticSettings> read() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_key);
    if (stored == null || stored.length != 4) {
      return const DeviceHapticSettings();
    }
    return DeviceHapticSettings(
      vibration: stored[0] != 'off',
      game: stored[1] != 'off',
      keyboard: stored[2] == 'on',
      strength: HapticStrength.values.firstWhere(
        (strength) => strength.name == stored[3],
        orElse: () => HapticStrength.medium,
      ),
    );
  }

  @override
  Future<void> write(DeviceHapticSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setStringList(_key, [
      settings.vibration ? 'on' : 'off',
      settings.game ? 'on' : 'off',
      settings.keyboard ? 'on' : 'off',
      settings.strength.name,
    ]);
    if (!saved) {
      await prefs.reload();
      throw StateError('Haptic settings were not saved');
    }
  }
}

final class _EphemeralHapticStore implements DeviceHapticStore {
  DeviceHapticSettings _settings = const DeviceHapticSettings();

  @override
  Future<DeviceHapticSettings> read() async => _settings;

  @override
  Future<void> write(DeviceHapticSettings settings) async =>
      _settings = settings;
}

final deviceHapticStoreProvider = Provider<DeviceHapticStore>(
  (_) => _EphemeralHapticStore(),
);
final deviceHapticSettingsProvider =
    AsyncNotifierProvider<DeviceHapticController, DeviceHapticSettings>(
      DeviceHapticController.new,
    );

class DeviceHapticController extends AsyncNotifier<DeviceHapticSettings> {
  Future<void> _writes = Future.value();

  @override
  Future<DeviceHapticSettings> build() =>
      ref.watch(deviceHapticStoreProvider).read();

  Future<void> setSettings({
    bool? vibration,
    bool? game,
    bool? keyboard,
    HapticStrength? strength,
  }) => _commit(
    (settings) => settings.copyWith(
      vibration: vibration,
      game: game,
      keyboard: keyboard,
      strength: strength,
    ),
  );

  Future<void> reset() => _commit((_) => const DeviceHapticSettings());

  Future<void> _commit(
    DeviceHapticSettings Function(DeviceHapticSettings) change,
  ) {
    final operation = _writes.then((_) async {
      if (!ref.mounted) return;
      final current = await future;
      if (!ref.mounted) return;
      final store = ref.read(deviceHapticStoreProvider);
      final next = change(current);
      await store.write(next);
      if (ref.mounted &&
          identical(ref.read(deviceHapticStoreProvider), store)) {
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
