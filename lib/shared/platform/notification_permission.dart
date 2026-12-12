import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Result of the real system notification dialog (D-140).
enum NotificationPermissionStatus { granted, denied, unavailable }

abstract interface class NotificationPermissionPort {
  Future<NotificationPermissionStatus> request();

  /// Current OS state without prompting.
  Future<NotificationPermissionStatus> status();

  /// Opens this app's system notification settings.
  Future<bool> openSettings();
}

final class UnavailableNotificationPermission
    implements NotificationPermissionPort {
  const UnavailableNotificationPermission();

  @override
  Future<NotificationPermissionStatus> request() async =>
      NotificationPermissionStatus.unavailable;

  @override
  Future<NotificationPermissionStatus> status() async =>
      NotificationPermissionStatus.unavailable;

  @override
  Future<bool> openSettings() async => false;
}

final notificationPermissionPortProvider = Provider<NotificationPermissionPort>(
  (_) => const UnavailableNotificationPermission(),
);
