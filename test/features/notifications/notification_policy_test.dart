import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/notifications/notifications.dart';
import 'package:mygame_p2e/shared/preferences/device_notification_preferences.dart';

AppNotification item(
  NotificationType type, {
  bool urgent = false,
  List<NotificationAction> actions = const [],
}) => AppNotification(
  id: type.name,
  type: type,
  icon: type.name,
  title: 'T',
  createdAt: DateTime.utc(2026, 12, 9),
  urgent: urgent,
  actions: actions,
);

// 2026-12-09 is a Wednesday (day index 3).
DateTime at(int day, int hour, [int minute = 0]) =>
    DateTime(2026, 12, day, hour, minute);

void main() {
  const device = DeviceNotificationSettings();
  const base = AccountNotificationPreferences();
  const night = QuietHours(enabled: true); // 23:00 – 08:00, every day

  DeliveryPlan plan(
    AccountNotificationPreferences account,
    AppNotification n, {
    DateTime? now,
    bool playing = false,
    DeviceNotificationSettings dev = device,
  }) => NotificationPolicy.decide(
    now: now ?? at(9, 12),
    account: account,
    device: dev,
    notification: n,
    appPlaying: playing,
  );

  group('delivery', () {
    test('delivers with the device sound, vibration and a banner', () {
      final p = plan(base, item(NotificationType.missions));
      expect(p.sound, NotificationSound.chime);
      expect(p.vibration, NotificationVibration.short);
      expect(p.banner, BannerTiming.now);
    });

    test('device choices flow through; None and Off are silent channels', () {
      final p = plan(
        base,
        item(NotificationType.missions),
        dev: const DeviceNotificationSettings(
          sound: NotificationSound.none,
          vibration: NotificationVibration.off,
        ),
      );
      expect(p.sound, NotificationSound.none);
      expect(p.vibration, NotificationVibration.off);
      expect(p.banner, BannerTiming.now);
    });

    test('master switch off silences everything, even wallet', () {
      final off = base.copyWith(enabled: false);
      expect(plan(off, item(NotificationType.missions)).isSilent, isTrue);
      expect(plan(off, item(NotificationType.wallet)).isSilent, isTrue);
    });

    test('muted type is silent; wallet cannot be muted', () {
      final muted = base.copyWith(
        mutedTypes: {NotificationType.shop, NotificationType.wallet},
      );
      expect(plan(muted, item(NotificationType.shop)).isSilent, isTrue);
      expect(plan(muted, item(NotificationType.wallet)).isSilent, isFalse);
    });
  });

  group('banners while playing', () {
    test('on: banner shows now during play', () {
      expect(
        plan(base, item(NotificationType.clan), playing: true).banner,
        BannerTiming.now,
      );
    });
    test('off: banner waits until play ends', () {
      final p = plan(
        base,
        item(NotificationType.clan),
        playing: true,
        dev: const DeviceNotificationSettings(bannersWhilePlaying: false),
      );
      expect(p.banner, BannerTiming.afterPlay);
      expect(
        plan(
          base,
          item(NotificationType.clan),
          dev: const DeviceNotificationSettings(bannersWhilePlaying: false),
        ).banner,
        BannerTiming.now,
      );
    });
  });

  group('quiet hours', () {
    final quiet = base.copyWith(quietHours: night);
    test('inside the midnight-crossing window is silent', () {
      expect(
        plan(
          quiet,
          item(NotificationType.rewards),
          now: at(9, 23, 30),
        ).isSilent,
        isTrue,
      );
      expect(
        plan(quiet, item(NotificationType.rewards), now: at(10, 2)).isSilent,
        isTrue,
      );
      expect(
        plan(
          quiet,
          item(NotificationType.rewards),
          now: at(10, 7, 59),
        ).isSilent,
        isTrue,
      );
    });
    test('outside the window delivers; the end minute is open', () {
      expect(
        plan(quiet, item(NotificationType.rewards), now: at(10, 8)).isSilent,
        isFalse,
      );
      expect(
        plan(
          quiet,
          item(NotificationType.rewards),
          now: at(9, 22, 59),
        ).isSilent,
        isFalse,
      );
    });
    test('urgent passes only when allowed', () {
      final urgent = item(NotificationType.friends, urgent: true);
      expect(plan(quiet, urgent, now: at(9, 23, 30)).isSilent, isFalse);
      final strict = base.copyWith(
        quietHours: night.copyWith(allowUrgent: false),
      );
      expect(plan(strict, urgent, now: at(9, 23, 30)).isSilent, isTrue);
    });
    test('wallet is never quieted', () {
      expect(
        plan(quiet, item(NotificationType.wallet), now: at(9, 23, 30)).isSilent,
        isFalse,
      );
    });
    test('days belong to the day the window starts', () {
      // Only Friday (5) selected: Fri 23:30 and Sat 02:00 are quiet, Thu 23:30 is not.
      final friday = base.copyWith(quietHours: night.copyWith(days: {5}));
      expect(
        plan(
          friday,
          item(NotificationType.rewards),
          now: at(11, 23, 30),
        ).isSilent,
        isTrue,
      ); // Fri
      expect(
        plan(friday, item(NotificationType.rewards), now: at(12, 2)).isSilent,
        isTrue,
      ); // Sat
      expect(
        plan(
          friday,
          item(NotificationType.rewards),
          now: at(10, 23, 30),
        ).isSilent,
        isFalse,
      ); // Thu
      expect(
        plan(friday, item(NotificationType.rewards), now: at(11, 2)).isSilent,
        isFalse,
      ); // Fri early
    });
    test('same-day window and empty window', () {
      final day = base.copyWith(
        quietHours: night.copyWith(fromMinutes: 13 * 60, toMinutes: 15 * 60),
      );
      expect(
        plan(day, item(NotificationType.rewards), now: at(9, 14)).isSilent,
        isTrue,
      );
      expect(
        plan(day, item(NotificationType.rewards), now: at(9, 15)).isSilent,
        isFalse,
      );
      final empty = base.copyWith(
        quietHours: night.copyWith(fromMinutes: 600, toMinutes: 600),
      );
      expect(
        plan(empty, item(NotificationType.rewards), now: at(9, 10)).isSilent,
        isFalse,
      );
    });
    test('disabled quiet hours never apply', () {
      final off = base.copyWith(quietHours: night.copyWith(enabled: false));
      expect(
        plan(off, item(NotificationType.rewards), now: at(9, 23, 30)).isSilent,
        isFalse,
      );
    });
  });

  group('pause all', () {
    test('active pause silences, expired pause does not', () {
      final now = at(9, 12);
      final paused = base.copyWith(
        pausedUntil: now.add(const Duration(hours: 1)),
      );
      expect(
        plan(paused, item(NotificationType.shop), now: now).isSilent,
        isTrue,
      );
      final expired = base.copyWith(
        pausedUntil: now.subtract(const Duration(minutes: 1)),
      );
      expect(
        plan(expired, item(NotificationType.shop), now: now).isSilent,
        isFalse,
      );
    });
    test('urgent passes, wallet is unaffected', () {
      final now = at(9, 12);
      final paused = base.copyWith(
        pausedUntil: now.add(const Duration(hours: 1)),
      );
      expect(
        plan(
          paused,
          item(NotificationType.friends, urgent: true),
          now: now,
        ).isSilent,
        isFalse,
      );
      expect(
        plan(paused, item(NotificationType.wallet), now: now).isSilent,
        isFalse,
      );
    });
  });

  group('badge', () {
    test('shows unread only when badge and notifications are on', () {
      expect(
        NotificationPolicy.badgeCount(unread: 3, account: base, device: device),
        3,
      );
      expect(
        NotificationPolicy.badgeCount(
          unread: 3,
          account: base,
          device: const DeviceNotificationSettings(badge: false),
        ),
        0,
      );
      expect(
        NotificationPolicy.badgeCount(
          unread: 3,
          account: base.copyWith(enabled: false),
          device: device,
        ),
        0,
      );
      expect(
        NotificationPolicy.badgeCount(unread: 0, account: base, device: device),
        0,
      );
    });
  });
}
