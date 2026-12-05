import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/preferences/device_audio_playback.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingStore implements DeviceAudioPlaybackStore {
  var value = const DeviceAudioPlayback();
  bool fail = true;
  @override
  Future<DeviceAudioPlayback> read() async => value;
  @override
  Future<void> write(DeviceAudioPlayback next) async {
    if (fail) {
      fail = false;
      throw StateError('fixture write failed');
    }
    value = next;
  }
}

void main() {
  test('Playback policy gates output independently of the saved volume', () {
    for (final background in [false, true]) {
      for (final mute in [false, true]) {
        final policy = DeviceAudioPlayback(
          background: background,
          muteWhenSilent: mute,
        );
        for (final foreground in [false, true]) {
          for (final silent in [false, true]) {
            expect(
              policy.master(80, foreground: foreground, silent: silent),
              ((!background && !foreground) || (mute && silent)) ? 0 : 80,
            );
          }
        }
      }
    }
  });

  test(
    'Playback settings serialize, restore across containers and Reset',
    () async {
      SharedPreferences.setMockInitialValues({});
      const store = SharedPrefsAudioPlaybackStore();
      final first = ProviderContainer.test(
        overrides: [deviceAudioPlaybackStoreProvider.overrideWithValue(store)],
      );
      final controller = first.read(deviceAudioPlaybackProvider.notifier);
      await Future.wait([
        controller.setSettings(background: true),
        controller.setSettings(muteWhenSilent: false),
      ]);
      final next = ProviderContainer.test(
        overrides: [deviceAudioPlaybackStoreProvider.overrideWithValue(store)],
      );
      final restored = await next.read(deviceAudioPlaybackProvider.future);
      expect(restored.background, isTrue);
      expect(restored.muteWhenSilent, isFalse);
      await controller.reset();
      expect((await store.read()).background, isFalse);
      expect((await store.read()).muteWhenSilent, isTrue);
      SharedPreferences.setMockInitialValues({
        'pref.audioPlayback.v1': '2:broken',
      });
      expect((await store.read()).background, isFalse);
      expect((await store.read()).muteWhenSilent, isTrue);
    },
  );

  test('Write failure retains confirmed policy and allows Retry', () async {
    final store = _FailingStore();
    final container = ProviderContainer.test(
      overrides: [deviceAudioPlaybackStoreProvider.overrideWithValue(store)],
    );
    final controller = container.read(deviceAudioPlaybackProvider.notifier);
    await expectLater(
      controller.setSettings(background: true),
      throwsStateError,
    );
    expect(
      (await container.read(deviceAudioPlaybackProvider.future)).background,
      isFalse,
    );
    await controller.setSettings(background: true);
    expect(store.value.background, isTrue);
  });
}
