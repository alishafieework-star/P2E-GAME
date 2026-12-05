import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/preferences/device_audio_processing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingStore implements DeviceAudioProcessingStore {
  var value = const DeviceAudioProcessing();
  bool fail = true;
  @override
  Future<DeviceAudioProcessing> read() async => value;
  @override
  Future<void> write(DeviceAudioProcessing next) async {
    if (fail) {
      fail = false;
      throw StateError('test failure');
    }
    value = next;
  }
}

void main() {
  test(
    'Mono/Spatial commit together, persist across containers and reset',
    () async {
      SharedPreferences.setMockInitialValues({});
      const store = SharedPrefsAudioProcessingStore();
      ProviderContainer host() => ProviderContainer.test(
        overrides: [
          deviceAudioProcessingStoreProvider.overrideWithValue(store),
        ],
      );
      final first = host();
      final controller = first.read(deviceAudioProcessingProvider.notifier);
      await controller.setMono(true);
      expect((await store.read()).spatial, isFalse);
      final restored = await host().read(deviceAudioProcessingProvider.future);
      expect(restored.mono, isTrue);
      expect(restored.spatial, isFalse);
      await Future.wait([
        controller.setSpatial(true),
        controller.setMono(false),
      ]);
      expect((await store.read()).spatial, isTrue);
      expect((await store.read()).mono, isFalse);
      await controller.setSpatial(false);
      expect((await store.read()).mono, isFalse);
      await controller.reset();
      expect((await store.read()).spatial, isTrue);
    },
  );
  test('Failed persistence keeps confirmed choices and Retry works', () async {
    final store = _FailingStore();
    final container = ProviderContainer.test(
      overrides: [deviceAudioProcessingStoreProvider.overrideWithValue(store)],
    );
    final controller = container.read(deviceAudioProcessingProvider.notifier);
    await expectLater(controller.setMono(true), throwsStateError);
    final old = await container.read(deviceAudioProcessingProvider.future);
    expect(old.mono, isFalse);
    expect(old.spatial, isTrue);
    await controller.setMono(true);
    expect(store.value.mono, isTrue);
    expect(store.value.spatial, isFalse);
  });
  test(
    'Corrupt settings are bounded and Mono wins inconsistent stored flags',
    () async {
      const store = SharedPrefsAudioProcessingStore();
      for (final raw in ['bad', '1:2', '0:1:0']) {
        SharedPreferences.setMockInitialValues({
          'pref.audioProcessing.v1': raw,
        });
        expect((await store.read()).spatial, isTrue);
      }
      SharedPreferences.setMockInitialValues({
        'pref.audioProcessing.v1': '1:1',
      });
      expect((await store.read()).mono, isTrue);
      expect((await store.read()).spatial, isFalse);
    },
  );
}
