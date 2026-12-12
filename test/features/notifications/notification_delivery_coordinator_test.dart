import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/notifications/notifications.dart';
import 'package:mygame_p2e/features/notifications/notifications_data.dart';
import 'package:mygame_p2e/shared/platform/app_activity.dart';
import 'package:mygame_p2e/shared/platform/notification_delivery.dart';
import 'package:mygame_p2e/shared/preferences/device_notification_preferences.dart';
import 'package:mygame_p2e/shared/session/session.dart';

class _Scoped extends SessionScopeController {
  @override
  SessionScope build() => const SessionScope(userId: 'a', sessionEpoch: 1);
}

class _SignedIn extends SessionController {
  @override
  SessionStatus build() => SessionStatus.signedIn;
}

class _Foreground extends AppForeground {
  _Foreground(this.initial);
  final bool initial;
  @override
  bool build() => initial;
  void set(bool value) => state = value;
}

class _Delivery implements NotificationDeliveryPort {
  final log = <String>[];
  final shown = <LocalNotification>[];
  @override
  Future<bool> show(LocalNotification notification) async {
    shown.add(notification);
    log.add('show:${notification.id}');
    return true;
  }

  @override
  Future<void> cancel(String id) async {}
  @override
  Future<void> cancelAll() async => log.add('cancelAll');
  @override
  Future<void> previewSound(NotificationSound sound) async =>
      log.add('sound:${sound.name}');
  @override
  Future<void> vibrate(NotificationVibration pattern) async =>
      log.add('vibrate:${pattern.name}');
  @override
  Future<bool> setBadge(int count) async {
    log.add('badge:$count');
    return true;
  }
}

AppNotification _item(
  String id,
  DateTime at, {
  NotificationType type = NotificationType.rewards,
  bool unread = true,
}) => AppNotification(
  id: id,
  type: type,
  icon: 'star',
  title: 'Title $id',
  createdAt: at,
  unread: unread,
);

void main() {
  final base = DateTime(2026, 12, 12, 12);

  group('ArrivalTracker', () {
    test('the first list is only a baseline', () {
      final tracker = ArrivalTracker();
      expect(tracker.arrivals([_item('a', base)]), isEmpty);
    });

    test('only newer unread items arrive, older pages and undo do not', () {
      final tracker = ArrivalTracker()..arrivals([_item('a', base)]);
      final next = tracker.arrivals([
        _item('b', base.add(const Duration(minutes: 1))),
        _item('a', base),
        _item('old', base.subtract(const Duration(days: 2))),
        _item('read', base.add(const Duration(minutes: 2)), unread: false),
      ]);
      expect(next.map((e) => e.id), ['b']);
      expect(tracker.arrivals([_item('b', base)]), isEmpty);
    });

    test('an empty baseline still reports the first real arrival', () {
      final tracker = ArrivalTracker()..arrivals(const []);
      expect(tracker.arrivals([_item('a', base)]).map((e) => e.id), ['a']);
    });
  });

  group('coordinator', () {
    late InMemoryNotificationRepository repository;
    late _Delivery delivery;

    Future<ProviderContainer> start({
      bool foreground = true,
      AccountNotificationPreferences account =
          const AccountNotificationPreferences(),
      DeviceNotificationSettings device = const DeviceNotificationSettings(),
    }) async {
      repository = InMemoryNotificationRepository(
        items: [
          _item('seed', DateTime.now().subtract(const Duration(hours: 3))),
        ],
        preferences: account,
      );
      delivery = _Delivery();
      final container = ProviderContainer(
        overrides: [
          sessionScopeProvider.overrideWith(_Scoped.new),
          sessionControllerProvider.overrideWith(_SignedIn.new),
          notificationRepositoryProvider.overrideWithValue(repository),
          notificationDeliveryPortProvider.overrideWithValue(delivery),
          notificationPollIntervalProvider.overrideWithValue(null),
          appForegroundProvider.overrideWith(() => _Foreground(foreground)),
          deviceNotificationStoreProvider.overrideWithValue(_Store(device)),
        ],
      );
      addTearDown(container.dispose);
      container.read(notificationDeliveryCoordinatorProvider);
      await container.read(notificationInboxProvider.future);
      await container.read(accountNotificationPreferencesProvider.future);
      await container.read(deviceNotificationSettingsProvider.future);
      await Future<void>.delayed(Duration.zero);
      return container;
    }

    Future<void> arrive(
      ProviderContainer container,
      AppNotification item,
    ) async {
      repository.add(item);
      await container.read(notificationInboxProvider.notifier).refresh();
      await Future<void>.delayed(Duration.zero);
    }

    test(
      'foreground arrival queues a banner with sound and vibration',
      () async {
        final container = await start();
        await arrive(container, _item('new', DateTime.now()));
        expect(
          container.read(notificationBannerQueueProvider).map((e) => e.id),
          ['new'],
        );
        expect(delivery.log, containsAll(['sound:chime', 'vibrate:short']));
        expect(delivery.shown, isEmpty);
      },
    );

    test('background arrival becomes a system notification', () async {
      final container = await start(foreground: false);
      await arrive(container, _item('new', DateTime.now()));
      expect(delivery.shown.single.id, 'new');
      expect(
        NotificationTapPayload.tryDecode(delivery.shown.single.payload)?.path,
        '/notifications',
      );
      expect(
        NotificationTapPayload.tryDecode(delivery.shown.single.payload)?.id,
        'new',
      );
      expect(container.read(notificationBannerQueueProvider), isEmpty);
    });

    test('muted type and master switch stay silent but badge counts', () async {
      final muted = await start(
        account: const AccountNotificationPreferences(
          mutedTypes: {NotificationType.rewards},
        ),
      );
      await arrive(muted, _item('new', DateTime.now()));
      expect(muted.read(notificationBannerQueueProvider), isEmpty);
      expect(delivery.log.where((e) => e.startsWith('sound')), isEmpty);
      expect(delivery.log, contains('badge:2'));
    });

    test(
      'banners wait until the game ends when banners while playing is off',
      () async {
        final container = await start(
          device: const DeviceNotificationSettings(bannersWhilePlaying: false),
        );
        container.read(gamePlayingProvider.notifier).set(true);
        await arrive(container, _item('new', DateTime.now()));
        expect(container.read(notificationBannerQueueProvider), isEmpty);
        container.read(gamePlayingProvider.notifier).set(false);
        await Future<void>.delayed(Duration.zero);
        expect(
          container.read(notificationBannerQueueProvider).map((e) => e.id),
          ['new'],
        );
      },
    );

    test('badge off sends zero', () async {
      await start(device: const DeviceNotificationSettings(badge: false));
      expect(delivery.log, contains('badge:0'));
      expect(delivery.log, isNot(contains('badge:1')));
    });
  });
}

class _Store implements DeviceNotificationStore {
  _Store(this.value);
  DeviceNotificationSettings value;
  @override
  Future<DeviceNotificationSettings> read() async => value;
  @override
  Future<void> write(DeviceNotificationSettings settings) async =>
      value = settings;
}
