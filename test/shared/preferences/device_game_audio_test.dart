import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/preferences/device_audio_preferences.dart';
import 'package:mygame_p2e/shared/preferences/device_game_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Store implements GameAudioStore {
  GameAudioOverrides values = const {};
  bool fail = false;
  Completer<GameAudioOverrides>? pending;
  @override
  Future<GameAudioOverrides> read() async =>
      pending == null ? values : pending!.future;
  @override
  Future<void> write(GameAudioOverrides next) async {
    if (fail) {
      fail = false;
      throw StateError('Storage unavailable');
    }
    values = next;
  }
}

class _BrokenRead extends _Store {
  @override
  Future<GameAudioOverrides> read() =>
      Future.error(StateError('Read unavailable'));
}

void main() {
  test('failed restoration never exposes a guessed effective gain', () async {
    final host = ProviderContainer.test(
      overrides: [
        deviceGameAudioStoreProvider.overrideWithValue(_BrokenRead()),
      ],
      retry: (_, _) => null,
    );
    final listen = host.listen(gameAudioLevelsProvider('a'), (_, _) {});
    await expectLater(
      host.read(deviceGameAudioOverridesProvider.future),
      throwsStateError,
    );
    await host.read(deviceAudioLevelsProvider.future);
    await host.pump();
    expect(listen.read().hasError, isTrue);
    expect(listen.read().value, isNull);
    listen.close();
  });
  test('per-game gain never bypasses global mute or changes Menu', () {
    final custom = GameAudioMultipliers.fromValues({
      AudioVolume.master: 50,
      AudioVolume.music: 25,
      AudioVolume.effects: 0,
    });
    final effective = custom.apply(const DeviceAudioLevels());
    expect(effective[AudioVolume.master], 40);
    expect(effective[AudioVolume.music], 15);
    expect(effective[AudioVolume.effects], 0);
    expect(effective[AudioVolume.voice], 70);
    expect(effective[AudioVolume.menu], 40);
    expect(
      custom.apply(
        const DeviceAudioLevels().withLevel(AudioVolume.master, 0),
      )[AudioVolume.master],
      0,
    );
    expect(
      () => GameAudioMultipliers.fromValues({AudioVolume.menu: 50}),
      throwsFormatException,
    );
    expect(
      () => custom.withLevel(AudioVolume.master, 101),
      throwsFormatException,
    );
  });
  test('serialized updates persist separately and use-global removes only selected game', () async {
    SharedPreferences.setMockInitialValues({});
    const store = SharedPrefsGameAudioStore();
    final host = ProviderContainer.test(
      overrides: [deviceGameAudioStoreProvider.overrideWithValue(store)],
    );
    final controller = host.read(deviceGameAudioOverridesProvider.notifier);
    await Future.wait([
      controller.set(
        'a',
        GameAudioMultipliers.fromValues({AudioVolume.master: 20}),
      ),
      controller.set(
        'b',
        GameAudioMultipliers.fromValues({AudioVolume.music: 10}),
      ),
    ]);
    final restored = ProviderContainer.test(
      overrides: [deviceGameAudioStoreProvider.overrideWithValue(store)],
    );
    expect(
      (await restored.read(
        deviceGameAudioOverridesProvider.future,
      ))['a']![AudioVolume.master],
      20,
    );
    await controller.set('a', null);
    expect((await store.read()).keys, ['b']);
    await controller.set('b', const GameAudioMultipliers());
    expect(await store.read(), isEmpty);
    await controller.set(
      'c',
      GameAudioMultipliers.fromValues({AudioVolume.master: 0}),
    );
    await controller.reset();
    expect(await store.read(), isEmpty);
  });
  test(
    'write failure retains confirmed state and unchanged Retry works',
    () async {
      final store = _Store()..fail = true;
      final host = ProviderContainer.test(
        overrides: [deviceGameAudioStoreProvider.overrideWithValue(store)],
      );
      final controller = host.read(deviceGameAudioOverridesProvider.notifier);
      final next = GameAudioMultipliers.fromValues({AudioVolume.master: 0});
      await expectLater(controller.set('a', next), throwsStateError);
      expect(await host.read(deviceGameAudioOverridesProvider.future), isEmpty);
      await controller.set('a', next);
      expect(store.values['a']![AudioVolume.master], 0);
    },
  );
  test(
    'corrupt saved entries are rejected without corrupting valid game settings',
    () async {
      SharedPreferences.setMockInitialValues({
        SharedPrefsGameAudioStore.key:
            '{"a":[10,20,30,40],"b":[101,20,30,40],"c":[0,0],"d":[0,0,0,"x"]}',
      });
      final values = await const SharedPrefsGameAudioStore().read();
      expect(values.keys, ['a']);
      expect(values['a']![AudioVolume.voice], 40);
      SharedPreferences.setMockInitialValues({
        SharedPrefsGameAudioStore.key: 'not-json',
      });
      expect(await const SharedPrefsGameAudioStore().read(), isEmpty);
    },
  );
  test('effective output waits for restoration, updates only selected ID and stays device-local', () async {
    final pending = Completer<GameAudioOverrides>();
    final store = _Store()..pending = pending;
    final host = ProviderContainer.test(
      overrides: [deviceGameAudioStoreProvider.overrideWithValue(store)],
    );
    final subscription = host.listen(gameAudioLevelsProvider('a'), (_, _) {});
    final other = host.listen(gameAudioLevelsProvider('b'), (_, _) {});
    expect(subscription.read().isLoading, isTrue);
    pending.complete({
      'a': GameAudioMultipliers.fromValues({AudioVolume.master: 50}),
    });
    await host.read(deviceGameAudioOverridesProvider.future);
    await host.read(deviceAudioLevelsProvider.future);
    await host.pump();
    expect(subscription.read().value![AudioVolume.master], 40);
    expect(other.read().value![AudioVolume.master], 80);
    await host
        .read(deviceAudioLevelsProvider.notifier)
        .setLevel(AudioVolume.master, 0);
    expect(subscription.read().value![AudioVolume.master], 0);
    expect(other.read().value![AudioVolume.master], 0);
    subscription.close();
    other.close();
  });
}
