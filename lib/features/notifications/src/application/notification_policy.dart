import '../../../../shared/preferences/device_notification_preferences.dart';
import '../domain/notification_models.dart';
import '../domain/notification_preferences.dart';

enum BannerTiming { none, now, afterPlay }

/// What one incoming notification does on this phone. Every surface (banner,
/// local notification, badge, inbox) asks this single pure function (D-455).
final class DeliveryPlan {
  const DeliveryPlan({
    this.sound = NotificationSound.none,
    this.vibration = NotificationVibration.off,
    this.banner = BannerTiming.none,
  });

  /// Muted, paused or quiet: the item still lands in the inbox.
  static const silent = DeliveryPlan();

  final NotificationSound sound;
  final NotificationVibration vibration;
  final BannerTiming banner;

  bool get isSilent =>
      sound == NotificationSound.none &&
      vibration == NotificationVibration.off &&
      banner == BannerTiming.none;
}

abstract final class NotificationPolicy {
  /// [now] must be local time. [appPlaying] is true while a game runs.
  ///
  /// Rules, in order:
  /// 1. Master switch off: silent.
  /// 2. Wallet & security is never muted, paused or quieted.
  /// 3. A muted type is silent.
  /// 4. Paused or inside quiet hours is silent unless the item is urgent and
  ///    "Let urgent alerts through" is on.
  /// 5. Otherwise deliver with the device sound and vibration; a banner shows
  ///    now, or after play when banners while playing is off.
  static DeliveryPlan decide({
    required DateTime now,
    required AccountNotificationPreferences account,
    required DeviceNotificationSettings device,
    required AppNotification notification,
    bool appPlaying = false,
  }) {
    if (!account.enabled) return DeliveryPlan.silent;
    final type = notification.type;
    if (!type.alwaysOn) {
      if (account.isMuted(type)) return DeliveryPlan.silent;
      final quiet = account.isPaused(now) || account.quietHours.contains(now);
      final passes = notification.urgent && account.quietHours.allowUrgent;
      if (quiet && !passes) return DeliveryPlan.silent;
    }
    return DeliveryPlan(
      sound: device.sound,
      vibration: device.vibration,
      banner: appPlaying && !device.bannersWhilePlaying
          ? BannerTiming.afterPlay
          : BannerTiming.now,
    );
  }

  /// App-icon badge value: unread count when the badge is on and notifications
  /// are enabled, otherwise zero.
  static int badgeCount({
    required int unread,
    required AccountNotificationPreferences account,
    required DeviceNotificationSettings device,
  }) => device.badge && account.enabled && unread > 0 ? unread : 0;
}
