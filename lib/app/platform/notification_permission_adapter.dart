import 'package:permission_handler/permission_handler.dart';

import '../../shared/platform/notification_permission.dart';

/// PLATFORM(PE-004): the OS shows its own notification dialog; status and the
/// app-settings page (D-455) come from the same plugin.
final class PermissionHandlerNotificationAdapter
    implements NotificationPermissionPort {
  const PermissionHandlerNotificationAdapter();

  @override
  Future<NotificationPermissionStatus> request() async =>
      _map(await Permission.notification.request());

  @override
  Future<NotificationPermissionStatus> status() async =>
      _map(await Permission.notification.status);

  @override
  Future<bool> openSettings() => openAppSettings();

  static NotificationPermissionStatus _map(PermissionStatus status) =>
      switch (status) {
        PermissionStatus.granted ||
        PermissionStatus.limited ||
        PermissionStatus.provisional => NotificationPermissionStatus.granted,
        PermissionStatus.denied ||
        PermissionStatus.permanentlyDenied ||
        PermissionStatus.restricted => NotificationPermissionStatus.denied,
      };
}
