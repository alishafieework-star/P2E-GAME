import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/preferences/device_audio_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class _FailingStore implements DeviceAudioStore {
  bool failNext = true;
  DeviceAudioLevels saved = const DeviceAudioLevels();

  @override
  Future<DeviceAudioLevels> read() async => saved;

  @override
  Future<void> write(DeviceAudioLevels next) async {
    if (failNext) {
      failNext = false;
      throw StateError('Controlled storage failure');
    }
    saved = next;
  }
}

void main() {
  test('a failed write retains the confirmed level and allows Retry', () async {
    final store = _FailingStore();
    final host = ProviderContainer.test(
      overrides: [deviceAudioStoreProvider.overrideWithValue(store)],
    );
    final controller = host.read(deviceAudioLevelsProvider.notifier);
    await expectLater(
      controller.setLevel(AudioVolume.master, 30),
      throwsStateError,
    );
    expect(
      (await host.read(deviceAudioLevelsProvider.future))[AudioVolume.master],
      80,
    );
    await controller.setLevel(AudioVolume.master, 30);
    expect(store.saved[AudioVolume.master], 30);
  });

  test('volume commits serialize, survive a new container and reset', () async {
    SharedPreferences.setMockInitialValues({});
    const store = SharedPrefsDeviceAudioStore();
    ProviderContainer host() => ProviderContainer.test(
      overrides: [deviceAudioStoreProvider.overrideWithValue(store)],
    );
    final first = host();
    final controller = first.read(deviceAudioLevelsProvider.notifier);
    await Future.wait([
      controller.setLevel(AudioVolume.master, 0),
      controller.setLevel(AudioVolume.music, 25),
      controller.setLevel(AudioVolume.effects, 30),
    ]);
    final restarted = host();
    final saved = await restarted.read(deviceAudioLevelsProvider.future);
    expect(saved[AudioVolume.master], 0);
    expect(saved[AudioVolume.music], 25);
    expect(saved[AudioVolume.effects], 30);
    expect(saved[AudioVolume.voice], 70);
    await restarted.read(deviceAudioLevelsProvider.notifier).reset();
    final reset = await store.read();
    for (final channel in AudioVolume.values) {
      expect(reset[channel], channel.defaultLevel);
    }
  });

  test('corrupt persisted fields restore bounded defaults', () async {
    SharedPreferences.setMockInitialValues({
      'pref.audioLevels.v1': '200:invalid:-1:20:30',
    });
    final saved = await const SharedPrefsDeviceAudioStore().read();
    expect(saved[AudioVolume.master], 80);
    expect(saved[AudioVolume.music], 60);
    expect(saved[AudioVolume.effects], 90);
    expect(saved[AudioVolume.voice], 20);
    expect(saved[AudioVolume.menu], 30);
  });
}
