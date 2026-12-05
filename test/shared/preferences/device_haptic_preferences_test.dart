import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/platform/app_haptics.dart';
import 'package:mygame_p2e/shared/preferences/device_haptic_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class _HapticPort implements AppHapticPort {
  final impacts = <HapticStrength>[];
  bool fail = false;

  @override
  Future<void> impact(HapticStrength strength) async {
    if (fail) throw StateError('Controlled native failure');
    impacts.add(strength);
  }
}

void main() {
  test(
    'saved haptic choices persist together and reset to source defaults',
    () async {
      SharedPreferences.setMockInitialValues({});
      const store = SharedPrefsDeviceHapticStore();
      final container = ProviderContainer.test(
        overrides: [deviceHapticStoreProvider.overrideWithValue(store)],
      );
      final controller = container.read(deviceHapticSettingsProvider.notifier);
      await Future.wait([
        controller.setSettings(vibration: false),
        controller.setSettings(game: false, keyboard: true),
        controller.setSettings(strength: HapticStrength.high),
      ]);
      final saved = await store.read();
      expect(saved.vibration, isFalse);
      expect(saved.game, isFalse);
      expect(saved.keyboard, isTrue);
      expect(saved.strength, HapticStrength.high);
      await controller.reset();
      final restored = await store.read();
      expect(restored.vibration, isTrue);
      expect(restored.game, isTrue);
      expect(restored.keyboard, isFalse);
      expect(restored.strength, HapticStrength.medium);
    },
  );

  test('native requests obey the master, keyboard and game gates and tolerate failure', () async {
    final port = _HapticPort();
    final container = ProviderContainer.test(
      overrides: [appHapticPortProvider.overrideWithValue(port)],
    );
    await container.read(deviceHapticSettingsProvider.future);
    final service = container.read(appHapticsProvider);
    final settings = container.read(deviceHapticSettingsProvider.notifier);
    await service.emit(HapticEvent.activation);
    await service.emit(HapticEvent.textEdit);
    expect(port.impacts, [HapticStrength.medium]);
    await settings.setSettings(
      game: false,
      keyboard: true,
      strength: HapticStrength.high,
    );
    await service.emit(HapticEvent.game);
    await service.emit(HapticEvent.textEdit);
    expect(port.impacts, [HapticStrength.medium, HapticStrength.high]);
    await settings.setSettings(vibration: false);
    await service.emit(HapticEvent.activation);
    await service.emit(HapticEvent.textEdit);
    expect(port.impacts, hasLength(2));
    await settings.setSettings(vibration: true);
    port.fail = true;
    await service.emit(HapticEvent.activation);
    expect(port.impacts, hasLength(2));
  });
}
