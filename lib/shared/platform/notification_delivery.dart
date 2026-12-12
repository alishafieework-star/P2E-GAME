import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../preferences/device_notification_preferences.dart';

/// One local (device-side) notification (D-455).
final class LocalNotification {
  const LocalNotification({
    required this.id,
    required this.title,
    this.body,
    this.sound = NotificationSound.chime,
    this.vibration = NotificationVibration.short,
    this.payload,
  });

  final String id, title;
  final String? body, payload;
  final NotificationSound sound;
  final NotificationVibration vibration;
}

/// Alternating wait/on timings in milliseconds (first entry is the wait).
/// Defined once here so Android channels, Android `VibrationEffect` and iOS
/// Core Haptics play the same rhythm (D-455).
List<int> notificationVibrationTimings(NotificationVibration pattern) =>
    switch (pattern) {
      NotificationVibration.off => const [],
      NotificationVibration.short => const [0, 60],
      NotificationVibration.long => const [0, 450],
      NotificationVibration.heartbeat => const [
        0,
        55,
        110,
        55,
        520,
        55,
        110,
        55,
      ],
    };

abstract interface class NotificationDeliveryPort {
  /// Plays [pattern] now. `off` does nothing.
  Future<void> vibrate(NotificationVibration pattern);

  /// Plays the selected sound once for the preview in Notification settings.
  Future<void> previewSound(NotificationSound sound);

  /// Shows a system notification. False when the OS refused (no permission).
  Future<bool> show(LocalNotification notification);
  Future<void> cancel(String id);
  Future<void> cancelAll();

  /// Sets the app-icon badge. False when the platform cannot show one.
  Future<bool> setBadge(int count);
}

final class UnavailableNotificationDelivery
    implements NotificationDeliveryPort {
  const UnavailableNotificationDelivery();
  @override
  Future<void> vibrate(NotificationVibration pattern) async {}
  @override
  Future<void> previewSound(NotificationSound sound) async {}
  @override
  Future<bool> show(LocalNotification notification) async => false;
  @override
  Future<void> cancel(String id) async {}
  @override
  Future<void> cancelAll() async {}
  @override
  Future<bool> setBadge(int count) async => false;
}

final notificationDeliveryPortProvider = Provider<NotificationDeliveryPort>(
  (_) => const UnavailableNotificationDelivery(),
);

/// Which notification the player tapped to open or resume the app. The native
/// side keeps the payload until Dart takes it, so a cold start still routes.
abstract interface class NotificationTapPort {
  /// The payload of the latest tapped notification, once; null when none.
  Future<String?> takeLaunchPayload();
}

final class NoNotificationTaps implements NotificationTapPort {
  const NoNotificationTaps();
  @override
  Future<String?> takeLaunchPayload() async => null;
}

final notificationTapPortProvider = Provider<NotificationTapPort>(
  (_) => const NoNotificationTaps(),
);
