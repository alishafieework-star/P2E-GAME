import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// D-267: device-local playback policy, independent of channel gain.
final class DeviceAudioPlayback {
  const DeviceAudioPlayback({
    this.background = false,
    this.muteWhenSilent = true,
  });
  final bool background, muteWhenSilent;

  DeviceAudioPlayback copyWith({bool? background, bool? muteWhenSilent}) =>
      DeviceAudioPlayback(
        background: background ?? this.background,
        muteWhenSilent: muteWhenSilent ?? this.muteWhenSilent,
      );

  int master(int requested, {required bool foreground, required bool silent}) =>
      (!background && !foreground) || (muteWhenSilent && silent)
      ? 0
      : requested;
}

abstract interface class DeviceAudioPlaybackStore {
  Future<DeviceAudioPlayback> read();
  Future<void> write(DeviceAudioPlayback settings);
}

final class SharedPrefsAudioPlaybackStore implements DeviceAudioPlaybackStore {
  const SharedPrefsAudioPlaybackStore();
  static const _key = 'pref.audioPlayback.v1';
  @override
  Future<DeviceAudioPlayback> read() async {
    final bits = (await SharedPreferences.getInstance())
        .getString(_key)
        ?.split(':');
    if (bits == null ||
        bits.length != 2 ||
        bits.any((v) => v != '0' && v != '1')) {
      return const DeviceAudioPlayback();
    }
    return DeviceAudioPlayback(
      background: bits[0] == '1',
      muteWhenSilent: bits[1] == '1',
    );
  }

  @override
  Future<void> write(DeviceAudioPlayback settings) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(
      _key,
      '${settings.background ? 1 : 0}:${settings.muteWhenSilent ? 1 : 0}',
    )) {
      await prefs.reload();
      throw StateError('Audio playback policy could not be saved');
    }
  }
}

final class _MemoryPlaybackStore implements DeviceAudioPlaybackStore {
  var _value = const DeviceAudioPlayback();
  @override
  Future<DeviceAudioPlayback> read() async => _value;
  @override
  Future<void> write(DeviceAudioPlayback settings) async => _value = settings;
}

final deviceAudioPlaybackStoreProvider = Provider<DeviceAudioPlaybackStore>(
  (_) => _MemoryPlaybackStore(),
);
final deviceAudioPlaybackProvider =
    AsyncNotifierProvider<AudioPlaybackController, DeviceAudioPlayback>(
      AudioPlaybackController.new,
    );

class AudioPlaybackController extends AsyncNotifier<DeviceAudioPlayback> {
  Future<void> _writes = Future.value();
  @override
  Future<DeviceAudioPlayback> build() =>
      ref.watch(deviceAudioPlaybackStoreProvider).read();

  Future<void> setSettings({bool? background, bool? muteWhenSilent}) => _commit(
    (current) => current.copyWith(
      background: background,
      muteWhenSilent: muteWhenSilent,
    ),
  );
  Future<void> reset() => _commit((_) => const DeviceAudioPlayback());

  Future<void> _commit(
    DeviceAudioPlayback Function(DeviceAudioPlayback) change,
  ) {
    final operation = _writes.then((_) async {
      if (!ref.mounted) return;
      final current = await future;
      if (!ref.mounted) return;
      final store = ref.read(deviceAudioPlaybackStoreProvider);
      final next = change(current);
      await store.write(next);
      if (ref.mounted &&
          identical(store, ref.read(deviceAudioPlaybackStoreProvider))) {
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
