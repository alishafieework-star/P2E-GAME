import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/platform/menu_feedback.dart';
import 'package:mygame_p2e/shared/preferences/device_audio_preferences.dart';

class _Port implements MenuFeedbackPort {
  final gains = <double>[];
  bool fail = false;
  @override
  Future<bool> play(double gain) async {
    gains.add(gain);
    if (fail) throw StateError('native unavailable');
    return true;
  }
}

class _Store implements DeviceAudioStore {
  DeviceAudioLevels levels = const DeviceAudioLevels();
  Completer<DeviceAudioLevels>? pending;
  @override
  Future<DeviceAudioLevels> read() async => pending?.future ?? levels;
  @override
  Future<void> write(DeviceAudioLevels next) async => levels = next;
}

void main() {
  test(
    'Master and Menu combine; both independently mute native playback',
    () async {
      final port = _Port();
      final store = _Store();
      final container = ProviderContainer(
        overrides: [
          menuFeedbackPortProvider.overrideWithValue(port),
          deviceAudioStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(container.dispose);
      await container.read(deviceAudioLevelsProvider.future);
      expect(await container.read(menuFeedbackProvider).activate(), isTrue);
      expect(port.gains.single, closeTo(.32, .0001));
      await container
          .read(deviceAudioLevelsProvider.notifier)
          .setLevel(AudioVolume.menu, 0);
      expect(await container.read(menuFeedbackProvider).activate(), isFalse);
      await container
          .read(deviceAudioLevelsProvider.notifier)
          .setLevel(AudioVolume.menu, 100);
      await container
          .read(deviceAudioLevelsProvider.notifier)
          .setLevel(AudioVolume.master, 0);
      expect(await container.read(menuFeedbackProvider).activate(), isFalse);
      expect(port.gains, hasLength(1));
    },
  );

  test('No sound before restoration, repeated presses are bounded, failure is optional', () async {
    final port = _Port();
    final store = _Store()..pending = Completer();
    final container = ProviderContainer(
      overrides: [
        menuFeedbackPortProvider.overrideWithValue(port),
        deviceAudioStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(container.dispose);
    final feedback = container.read(menuFeedbackProvider);
    expect(await feedback.activate(), isFalse);
    store.pending!.complete(const DeviceAudioLevels());
    await container.read(deviceAudioLevelsProvider.future);
    expect(await feedback.activate(), isTrue);
    expect(await feedback.activate(), isFalse);
    expect(port.gains, hasLength(1));
    await Future<void>.delayed(const Duration(milliseconds: 60));
    port.fail = true;
    expect(await feedback.activate(), isFalse);
    expect(port.gains, hasLength(2));
  });
}
