import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/notifications/notifications.dart';
import 'package:mygame_p2e/features/notifications/src/data/in_memory_notification_repository.dart';
import 'package:mygame_p2e/features/notifications/src/data/notification_codec.dart';
import 'package:mygame_p2e/shared/preferences/device_notification_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

AppNotification n(
  String id,
  NotificationType type,
  int minute, {
  bool unread = true,
  List<NotificationAction> actions = const [],
}) => AppNotification(
  id: id,
  type: type,
  icon: type.name,
  title: id,
  createdAt: DateTime.utc(2026, 12, 9, 10, minute),
  unread: unread,
  actions: actions,
);

void main() {
  group('codec', () {
    test('preferences round-trip, wallet is never written', () {
      final value = const AccountNotificationPreferences().copyWith(
        mutedTypes: {NotificationType.shop, NotificationType.updates},
        email: true,
        quietHours: const QuietHours(
          enabled: true,
          fromMinutes: 22 * 60 + 30,
          toMinutes: 7 * 60,
          days: {1, 2},
          allowUrgent: false,
        ),
        pausedUntil: DateTime.utc(2026, 12, 10),
      );
      final json = NotificationCodec.encodePreferences(value);
      expect((json['types']! as Map).containsKey('wallet'), isFalse);
      final back = NotificationCodec.preferences(json);
      expect(back.mutedTypes, value.mutedTypes);
      expect(back.quietHours.fromMinutes, 22 * 60 + 30);
      expect(back.quietHours.days, {1, 2});
      expect(back.quietHours.allowUrgent, isFalse);
      expect(back.pausedUntil, DateTime.utc(2026, 12, 10));
      expect(back.email, isTrue);
    });

    test('a server cannot mute wallet and bad values fall back', () {
      final back = NotificationCodec.preferences({
        'types': {'wallet': false},
        'quietHours': {
          'from': '99:99',
          'days': [9, 2],
        },
      });
      expect(back.mutedTypes, isEmpty);
      expect(back.quietHours.fromMinutes, 23 * 60);
      expect(back.quietHours.days, {2});
    });

    test('items with unknown type are dropped, unknown actions ignored', () {
      expect(
        NotificationCodec.item({
          'id': 'a',
          'type': 'future',
          'title': 't',
          'createdAt': '2026-12-09T10:00:00Z',
        }),
        isNull,
      );
      final ok = NotificationCodec.item({
        'id': 'a',
        'type': 'rewards',
        'title': 't',
        'createdAt': '2026-12-09T10:00:00Z',
        'actions': ['claim', 'explode'],
      })!;
      expect(ok.actions, [NotificationAction.claim]);
      expect(ok.category, NotificationCategory.rewards);
    });

    test('time formatting', () {
      expect(NotificationCodec.formatTime(8 * 60), '08:00');
      expect(NotificationCodec.parseTime('23:00'), 23 * 60);
      expect(NotificationCodec.parseTime('24:00'), isNull);
    });
  });

  group('in-memory repository', () {
    late InMemoryNotificationRepository repo;
    setUp(() {
      repo = InMemoryNotificationRepository(
        items: [
          n('old', NotificationType.shop, 1, unread: false),
          n(
            'claim',
            NotificationType.rewards,
            5,
            actions: [NotificationAction.claim],
          ),
          n('chat', NotificationType.friends, 9),
        ],
      );
    });

    test('lists newest first with unread count and category filter', () async {
      final page = await repo.list();
      expect(page.items.map((e) => e.id), ['chat', 'claim', 'old']);
      expect(page.unreadCount, 2);
      final social = await repo.list(category: NotificationCategory.social);
      expect(social.items.map((e) => e.id), ['chat']);
    });

    test('mark read and mark all read', () async {
      expect(await repo.markRead(ids: ['chat']), 1);
      expect(await repo.markRead(all: true), 0);
    });

    test('remove then undo restores position; second undo fails', () async {
      final removed = await repo.remove('claim');
      expect((await repo.list()).items.length, 2);
      await repo.undoRemove(removed);
      expect((await repo.list()).items.map((e) => e.id), [
        'chat',
        'claim',
        'old',
      ]);
      expect(() => repo.undoRemove(removed), throwsStateError);
    });

    test('acting consumes the actions and reads the item', () async {
      final done = await repo.act('claim', NotificationAction.claim);
      expect(done.actions, isEmpty);
      expect(done.unread, isFalse);
      expect(
        () => repo.act('chat', NotificationAction.accept),
        throwsStateError,
      );
    });

    test('preferences persist per repository', () async {
      await repo.savePreferences(
        const AccountNotificationPreferences(enabled: false),
      );
      expect((await repo.loadPreferences()).enabled, isFalse);
    });
  });

  group('device settings controller', () {
    test('updates state and keeps untouched fields', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(
        deviceNotificationSettingsProvider.notifier,
      );
      await container.read(deviceNotificationSettingsProvider.future);
      await controller.setSettings(sound: NotificationSound.levelUp);
      await controller.setSettings(
        vibration: NotificationVibration.heartbeat,
        badge: false,
      );
      final s = container.read(deviceNotificationSettingsProvider).requireValue;
      expect(s.sound, NotificationSound.levelUp);
      expect(s.vibration, NotificationVibration.heartbeat);
      expect(s.badge, isFalse);
      expect(s.bannersWhilePlaying, isTrue);
    });
  });
}
