import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/platform/app_activity.dart';
import '../../../../shared/platform/notification_delivery.dart';
import '../../../../shared/preferences/device_notification_preferences.dart';
import '../../../../shared/session/session.dart';
import '../domain/notification_models.dart';
import 'notification_inbox_providers.dart';
import 'notification_policy.dart';
import 'notification_tap_payload.dart';
import 'notification_providers.dart';

/// Finds items that just arrived. The first list only sets the baseline, and
/// an older item (next page, restored by Undo) is never an arrival: it must be
/// newer than everything seen so far and still unread.
final class ArrivalTracker {
  final _seen = <String>{};
  DateTime? _latest;
  var _baselined = false;

  List<AppNotification> arrivals(List<AppNotification> items) {
    final latest = _latest;
    final fresh = [
      for (final item in items)
        if (!_seen.contains(item.id) &&
            item.unread &&
            (latest == null || item.createdAt.isAfter(latest)))
          item,
    ];
    for (final item in items) {
      _seen.add(item.id);
      if (_latest == null || item.createdAt.isAfter(_latest!)) {
        _latest = item.createdAt;
      }
    }
    final ready = _baselined;
    _baselined = true;
    return ready
        ? (fresh..sort((a, b) => a.createdAt.compareTo(b.createdAt)))
        : const [];
  }
}

/// Banners waiting to be shown in the app, oldest first. The host in `lib/app`
/// shows the first one and removes it when dismissed or opened (D-459).
final notificationBannerQueueProvider =
    NotifierProvider<NotificationBannerQueue, List<AppNotification>>(
      NotificationBannerQueue.new,
    );

class NotificationBannerQueue extends Notifier<List<AppNotification>> {
  @override
  List<AppNotification> build() => const [];

  void add(AppNotification item) {
    if (state.any((existing) => existing.id == item.id)) return;
    state = [...state, item];
  }

  void dismiss(String id) => state = [
    for (final item in state)
      if (item.id != id) item,
  ];

  void clear() => state = const [];
}

/// How often the inbox is pulled while the app is open and signed in. Null
/// disables polling. Push delivery (FCM/APNs) replaces this later (OD-6).
final notificationPollIntervalProvider = Provider<Duration?>(
  (_) => const Duration(seconds: 30),
);

/// Whether polling continues while the app is in the background. The real
/// backend has no push, so it is polled in the foreground only (D-494).
final notificationBackgroundPollProvider = Provider<bool>((_) => true);

/// Turns new inbox items into what the phone should do (D-459): in-app
/// banner, sound and vibration while the app is open, a system notification
/// while it is not, and the app-icon badge. Every decision comes from the pure
/// [NotificationPolicy]. Started by `lib/app`; scoped to the signed-in account.
final notificationDeliveryCoordinatorProvider =
    NotifierProvider<NotificationDeliveryCoordinator, void>(
      NotificationDeliveryCoordinator.new,
    );

class NotificationDeliveryCoordinator extends Notifier<void> {
  final _tracker = ArrivalTracker();
  final _deferred = <(AppNotification, DeliveryPlan)>[];
  var _lastBadge = -1;

  @override
  void build() {
    ref.watch(sessionScopeProvider);
    final signedIn =
        ref.watch(sessionControllerProvider) == SessionStatus.signedIn;
    if (!signedIn) {
      unawaited(_clear());
      return;
    }
    // No backend wired (production remote, OD-6): nothing to deliver or poll.
    if (ref.watch(notificationRepositoryProvider) == null) return;
    ref.listen(notificationInboxProvider, (_, next) {
      final inbox = next.value;
      // A saved copy from an offline start is not a baseline: items newer
      // than it would all look like arrivals once the network is back.
      if (inbox == null || inbox.stale) return;
      for (final item in _tracker.arrivals(inbox.items)) {
        unawaited(_deliver(item));
      }
      _syncBadge();
    }, fireImmediately: true);
    ref.listen(accountNotificationPreferencesProvider, (_, _) => _syncBadge());
    ref.listen(deviceNotificationSettingsProvider, (_, _) => _syncBadge());
    ref.listen(gamePlayingProvider, (_, playing) {
      if (!playing) _releaseDeferred();
    });
    ref.listen(appForegroundProvider, (_, foreground) {
      if (foreground) unawaited(_refresh());
    });
    final every = ref.watch(notificationPollIntervalProvider);
    if (every != null) {
      // Also runs while the app is in the background, as long as the OS keeps
      // the process alive; that is what lets an arrival become a system
      // notification before push exists.
      final background = ref.watch(notificationBackgroundPollProvider);
      final timer = Timer.periodic(every, (_) {
        if (background || ref.read(appForegroundProvider)) {
          unawaited(_refresh());
        }
      });
      ref.onDispose(timer.cancel);
    }
  }

  Future<void> _refresh() async {
    try {
      await ref.read(notificationInboxProvider.notifier).refresh();
    } on Object {
      // Offline or server error: the next tick tries again.
    }
  }

  Future<void> _clear() async {
    // Called from build: other providers may not change until it returns.
    await Future<void>.value();
    if (!ref.mounted) return;
    final port = ref.read(notificationDeliveryPortProvider);
    _lastBadge = -1;
    ref.read(notificationBannerQueueProvider.notifier).clear();
    try {
      await port.cancelAll();
      await port.setBadge(0);
    } on Object {
      // Nothing to clear on this platform.
    }
  }

  DeviceNotificationSettings get _device =>
      ref.read(deviceNotificationSettingsProvider).value ??
      const DeviceNotificationSettings();

  Future<void> _deliver(AppNotification item) async {
    final account = ref.read(accountNotificationPreferencesProvider).value;
    if (account == null) return;
    final plan = NotificationPolicy.decide(
      now: DateTime.now(),
      account: account,
      device: _device,
      notification: item,
      appPlaying: ref.read(gamePlayingProvider),
    );
    if (plan.isSilent) return;
    if (!ref.read(appForegroundProvider)) {
      await ref
          .read(notificationDeliveryPortProvider)
          .show(
            LocalNotification(
              id: item.id,
              title: item.title,
              body: item.subtitle,
              sound: plan.sound,
              vibration: plan.vibration,
              payload: NotificationTapPayload(
                id: item.id,
                path: item.deepLink ?? '/notifications',
              ).encode(),
            ),
          );
      return;
    }
    if (plan.banner == BannerTiming.afterPlay) {
      _deferred.add((item, plan));
      return;
    }
    await _present(item, plan);
  }

  void _releaseDeferred() {
    final waiting = [..._deferred];
    _deferred.clear();
    for (final (item, plan) in waiting) {
      unawaited(_present(item, plan));
    }
  }

  Future<void> _present(AppNotification item, DeliveryPlan plan) async {
    final port = ref.read(notificationDeliveryPortProvider);
    ref.read(notificationBannerQueueProvider.notifier).add(item);
    try {
      await port.previewSound(plan.sound);
      await port.vibrate(plan.vibration);
    } on Object {
      // Sound and vibration are best effort.
    }
  }

  void _syncBadge() {
    final inbox = ref.read(notificationInboxProvider).value;
    final account = ref.read(accountNotificationPreferencesProvider).value;
    final device = ref.read(deviceNotificationSettingsProvider).value;
    // Wait for every input: defaults would flash the wrong badge.
    if (inbox == null || account == null || device == null) return;
    final count = NotificationPolicy.badgeCount(
      unread: inbox.unreadCount,
      account: account,
      device: device,
    );
    if (count == _lastBadge) return;
    _lastBadge = count;
    unawaited(
      ref
          .read(notificationDeliveryPortProvider)
          .setBadge(count)
          .then((_) {}, onError: (Object _) {}),
    );
  }
}
