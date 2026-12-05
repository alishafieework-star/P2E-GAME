import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// D-266: device-local processing choices; Mono and Spatial are exclusive.
final class DeviceAudioProcessing {
  const DeviceAudioProcessing({this.mono = false, this.spatial = true})
    : assert(!mono || !spatial);
  final bool mono, spatial;
  DeviceAudioProcessing withMono(bool value) =>
      DeviceAudioProcessing(mono: value, spatial: value ? false : spatial);
  DeviceAudioProcessing withSpatial(bool value) =>
      DeviceAudioProcessing(mono: value ? false : mono, spatial: value);
}

abstract interface class DeviceAudioProcessingStore {
  Future<DeviceAudioProcessing> read();
  Future<void> write(DeviceAudioProcessing settings);
}

final class SharedPrefsAudioProcessingStore
    implements DeviceAudioProcessingStore {
  const SharedPrefsAudioProcessingStore();
  static const _key = 'pref.audioProcessing.v1';
  @override
  Future<DeviceAudioProcessing> read() async {
    final prefs = await SharedPreferences.getInstance();
    final bits = prefs.getString(_key)?.split(':');
    if (bits == null ||
        bits.length != 2 ||
        bits.any((bit) => bit != '0' && bit != '1')) {
      return const DeviceAudioProcessing();
    }
    final mono = bits[0] == '1';
    return DeviceAudioProcessing(mono: mono, spatial: !mono && bits[1] == '1');
  }

  @override
  Future<void> write(DeviceAudioProcessing settings) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(
      _key,
      '${settings.mono ? 1 : 0}:${settings.spatial ? 1 : 0}',
    )) {
      await prefs.reload();
      throw StateError('Audio processing choice could not be saved');
    }
  }
}

final class _EphemeralProcessingStore implements DeviceAudioProcessingStore {
  var _value = const DeviceAudioProcessing();
  @override
  Future<DeviceAudioProcessing> read() async => _value;
  @override
  Future<void> write(DeviceAudioProcessing settings) async => _value = settings;
}

final deviceAudioProcessingStoreProvider = Provider<DeviceAudioProcessingStore>(
  (_) => _EphemeralProcessingStore(),
);
final deviceAudioProcessingProvider =
    AsyncNotifierProvider<AudioProcessingController, DeviceAudioProcessing>(
      AudioProcessingController.new,
    );

class AudioProcessingController extends AsyncNotifier<DeviceAudioProcessing> {
  Future<void> _writes = Future.value();
  @override
  Future<DeviceAudioProcessing> build() =>
      ref.watch(deviceAudioProcessingStoreProvider).read();
  Future<void> setMono(bool value) =>
      _commit((settings) => settings.withMono(value));
  Future<void> setSpatial(bool value) =>
      _commit((settings) => settings.withSpatial(value));
  Future<void> reset() => _commit((_) => const DeviceAudioProcessing());
  Future<void> _commit(
    DeviceAudioProcessing Function(DeviceAudioProcessing) change,
  ) {
    final operation = _writes.then((_) async {
      if (!ref.mounted) return;
      final current = await future;
      if (!ref.mounted) return;
      final store = ref.read(deviceAudioProcessingStoreProvider);
      final next = change(current);
      await store.write(next);
      if (ref.mounted &&
          identical(ref.read(deviceAudioProcessingStoreProvider), store)) {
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
