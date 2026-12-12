import 'package:flutter/services.dart';

import '../../shared/platform/notification_delivery.dart';
import '../../shared/preferences/device_notification_preferences.dart';

/// PLATFORM(PE-021): local notifications, notification sounds, vibration
/// patterns and the app-icon badge are native on both OSes. Timings come from
/// [notificationVibrationTimings] so the rhythm is identical; iOS plays it
/// through Core Haptics while the app is open and the system notification
/// keeps the default haptic in the background (iOS exposes no pattern there).
final class SystemNotificationDeliveryPort
    implements NotificationDeliveryPort, NotificationTapPort {
  const SystemNotificationDeliveryPort();
  static const _channel = MethodChannel(
    'ir.mci.mygame.p2e/notification_delivery',
  );

  @override
  Future<void> vibrate(NotificationVibration pattern) async {
    final timings = notificationVibrationTimings(pattern);
    if (timings.isEmpty) return;
    await _channel.invokeMethod<void>('vibrate', {'timings': timings});
  }

  @override
  Future<void> previewSound(NotificationSound sound) async {
    if (sound == NotificationSound.none) return;
    await _channel.invokeMethod<void>('previewSound', {'sound': sound.name});
  }

  @override
  Future<bool> show(LocalNotification notification) async =>
      await _channel.invokeMethod<bool>('show', {
        'id': notification.id,
        'title': notification.title,
        'body': notification.body,
        'sound': notification.sound.name,
        'vibration': notification.vibration.name,
        'timings': notificationVibrationTimings(notification.vibration),
        'payload': notification.payload,
      }) ??
      false;

  @override
  Future<String?> takeLaunchPayload() =>
      _channel.invokeMethod<String>('takeLaunchPayload');

  @override
  Future<void> cancel(String id) =>
      _channel.invokeMethod<void>('cancel', {'id': id});

  @override
  Future<void> cancelAll() => _channel.invokeMethod<void>('cancelAll');

  @override
  Future<bool> setBadge(int count) async =>
      await _channel.invokeMethod<bool>('setBadge', {'count': count}) ?? false;
}
