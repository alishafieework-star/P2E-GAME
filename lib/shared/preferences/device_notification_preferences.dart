import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Notification sounds offered by Notification settings (Master `20689:198372`).
enum NotificationSound { chime, coinDrop, levelUp, softPop, none }

/// Vibration patterns offered by Notification settings (Master `20689:198558`).
enum NotificationVibration { off, short, long, heartbeat }

/// Device-only notification preferences (D-455). They never leave the phone and
/// are not account-scoped; account preferences live with the server.
final class DeviceNotificationSettings {
  const DeviceNotificationSettings({
    this.sound = NotificationSound.chime,
    this.vibration = NotificationVibration.short,
    this.bannersWhilePlaying = true,
    this.badge = true,
  });

  final NotificationSound sound;
  final NotificationVibration vibration;
  final bool bannersWhilePlaying, badge;

  DeviceNotificationSettings copyWith({
    NotificationSound? sound,
    NotificationVibration? vibration,
    bool? bannersWhilePlaying,
    bool? badge,
  }) => DeviceNotificationSettings(
    sound: sound ?? this.sound,
    vibration: vibration ?? this.vibration,
    bannersWhilePlaying: bannersWhilePlaying ?? this.bannersWhilePlaying,
    badge: badge ?? this.badge,
  );

  @override
  bool operator ==(Object other) =>
      other is DeviceNotificationSettings &&
      other.sound == sound &&
      other.vibration == vibration &&
      other.bannersWhilePlaying == bannersWhilePlaying &&
      other.badge == badge;

  @override
  int get hashCode => Object.hash(sound, vibration, bannersWhilePlaying, badge);
}

abstract interface class DeviceNotificationStore {
  Future<DeviceNotificationSettings> read();
  Future<void> write(DeviceNotificationSettings settings);
}

final class SharedPrefsDeviceNotificationStore
    implements DeviceNotificationStore {
  const SharedPrefsDeviceNotificationStore();
  static const _key = 'pref.notifications.v1';

  @override
  Future<DeviceNotificationSettings> read() async {
    final stored = (await SharedPreferences.getInstance()).getStringList(_key);
    if (stored == null || stored.length != 4) {
      return const DeviceNotificationSettings();
    }
    return DeviceNotificationSettings(
      sound: NotificationSound.values.firstWhere(
        (value) => value.name == stored[0],
        orElse: () => NotificationSound.chime,
      ),
      vibration: NotificationVibration.values.firstWhere(
        (value) => value.name == stored[1],
        orElse: () => NotificationVibration.short,
      ),
      bannersWhilePlaying: stored[2] != 'off',
      badge: stored[3] != 'off',
    );
  }

  @override
  Future<void> write(DeviceNotificationSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setStringList(_key, [
      settings.sound.name,
      settings.vibration.name,
      settings.bannersWhilePlaying ? 'on' : 'off',
      settings.badge ? 'on' : 'off',
    ]);
    if (!saved) {
      await prefs.reload();
      throw StateError('Notification settings were not saved');
    }
  }
}

final class _EphemeralNotificationStore implements DeviceNotificationStore {
  DeviceNotificationSettings _settings = const DeviceNotificationSettings();

  @override
  Future<DeviceNotificationSettings> read() async => _settings;

  @override
  Future<void> write(DeviceNotificationSettings settings) async =>
      _settings = settings;
}

final deviceNotificationStoreProvider = Provider<DeviceNotificationStore>(
  (_) => _EphemeralNotificationStore(),
);

final deviceNotificationSettingsProvider =
    AsyncNotifierProvider<
      DeviceNotificationController,
      DeviceNotificationSettings
    >(DeviceNotificationController.new);

class DeviceNotificationController
    extends AsyncNotifier<DeviceNotificationSettings> {
  Future<void> _writes = Future.value();

  @override
  Future<DeviceNotificationSettings> build() =>
      ref.watch(deviceNotificationStoreProvider).read();

  Future<void> setSettings({
    NotificationSound? sound,
    NotificationVibration? vibration,
    bool? bannersWhilePlaying,
    bool? badge,
  }) {
    final operation = _writes.then((_) async {
      if (!ref.mounted) return;
      final current = await future;
      if (!ref.mounted) return;
      final store = ref.read(deviceNotificationStoreProvider);
      final next = current.copyWith(
        sound: sound,
        vibration: vibration,
        bannersWhilePlaying: bannersWhilePlaying,
        badge: badge,
      );
      await store.write(next);
      if (ref.mounted &&
          identical(ref.read(deviceNotificationStoreProvider), store)) {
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
