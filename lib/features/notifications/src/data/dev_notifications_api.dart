import 'dart:convert';

import '../domain/notification_models.dart';
import '../domain/notification_preferences.dart';
import 'in_memory_notification_repository.dart';
import 'notification_codec.dart';

final class DevNotificationsResponse {
  const DevNotificationsResponse(this.status, this.body);
  final int status;
  final String body;
}

/// Development backend for docs/api/notifications/README.md. One inbox per
/// account key; seeded sample content lives here, never in widgets (D-184).
abstract final class DevNotificationsApi {
  static final _inboxes = <String, InMemoryNotificationRepository>{};

  static void eraseAccount(String account) => _inboxes.remove(account);
  static void debugReset() => _inboxes.clear();

  static InMemoryNotificationRepository _inbox(String account, DateTime now) =>
      _inboxes.putIfAbsent(
        account,
        () => InMemoryNotificationRepository(
          items: _seed(now),
          // Sample account defaults, as shown in the Figma settings frame.
          preferences: const AccountNotificationPreferences(
            mutedTypes: {NotificationType.updates, NotificationType.shop},
            quietHours: QuietHours(enabled: true),
          ),
        ),
      );

  /// Sample inbox mirroring Figma Master `20433:181634`. Content, order and
  /// outcomes are server data; this is only the development fixture (D-184).
  static List<AppNotification> _seed(DateTime now) {
    DateTime ago(Duration d) => now.subtract(d);
    return [
      AppNotification(
        id: 'n-claim',
        type: NotificationType.rewards,
        icon: 'star',
        title: 'Weekly reward ready',
        meta: const ['Clash of Clans board', 'you finished 248th', '+200 pts'],
        createdAt: ago(const Duration(minutes: 2)),
        actions: const [NotificationAction.claim],
      ),
      AppNotification(
        id: 'n-mention',
        type: NotificationType.friends,
        icon: 'send',
        title: 'Sara K. mentioned you',
        meta: const [
          'Clash of Clans server',
          '#general',
          '“squad up tonight?”',
        ],
        createdAt: ago(const Duration(minutes: 9)),
        deepLink: '/leaderboard',
      ),
      AppNotification(
        id: 'n-friend',
        type: NotificationType.friends,
        icon: 'person_add',
        title: 'Neda T. sent you a friend request',
        subtitle: '2 mutual friends',
        createdAt: ago(const Duration(hours: 1)),
        urgent: true,
        actions: const [NotificationAction.accept, NotificationAction.decline],
      ),
      AppNotification(
        id: 'n-event',
        type: NotificationType.events,
        icon: 'timer',
        title: 'Builder\'s Rush ends in 3 days',
        meta: const ['2 of 5 steps done', 'finish the campaign for 1,500 pts'],
        createdAt: ago(const Duration(days: 1)),
        unread: false,
        deepLink: '/games',
      ),
      AppNotification(
        id: 'n-wallet',
        type: NotificationType.wallet,
        icon: 'wallet',
        title: 'Coin purchase complete',
        subtitle: '+500 coins added to your wallet',
        createdAt: ago(const Duration(days: 2)),
        unread: false,
        urgent: true,
        deepLink: '/shop/history',
      ),
      AppNotification(
        id: 'n-quest',
        type: NotificationType.missions,
        icon: 'target',
        title: 'New daily missions',
        subtitle: '3 missions are waiting for you',
        createdAt: ago(const Duration(days: 2, hours: 1)),
        unread: false,
        deepLink: '/missions',
      ),
      AppNotification(
        id: 'n-help',
        type: NotificationType.shop,
        icon: 'help',
        title: 'Your ticket has a reply',
        meta: const ['Shop support', 'Coin purchase'],
        createdAt: ago(const Duration(days: 3)),
        unread: false,
        deepLink: '/shop',
      ),
    ];
  }

  static AppNotification _simulated(Map json, DateTime at) {
    final type = NotificationType.values
        .where((value) => value.name == json['type'])
        .firstOrNull;
    return AppNotification(
      id: 'n-sim-${at.microsecondsSinceEpoch}',
      type: type ?? NotificationType.rewards,
      icon: 'star',
      title: json['title'] as String? ?? 'New reward ready',
      subtitle: 'Sample delivery from the development server',
      createdAt: at,
      urgent: json['urgent'] == true,
      deepLink: '/missions',
    );
  }

  static Future<DevNotificationsResponse> handle({
    required String method,
    required String path,
    required Map<String, String> query,
    required String body,
    required String? accountKey,
    DateTime? now,
  }) async {
    if (path == '/v1/notifications/simulate' &&
        (accountKey == null || accountKey.isEmpty)) {
      // Development only: lets a developer push a sample item to every
      // signed-in sample account without handling its cookie.
      final json = body.isEmpty ? const {} : jsonDecode(body);
      final at = now ?? DateTime.now().toUtc();
      for (final inbox in _inboxes.values) {
        inbox.add(_simulated(json is Map ? json : const {}, at));
      }
      return DevNotificationsResponse(
        200,
        jsonEncode({'accounts': _inboxes.length}),
      );
    }
    if (accountKey == null || accountKey.isEmpty) {
      return const DevNotificationsResponse(401, '{"code":"unauthorized"}');
    }
    final inbox = _inbox(accountKey, now ?? DateTime.now().toUtc());
    final rest = path.substring('/v1/notifications'.length);
    final parts = rest.split('/').where((part) => part.isNotEmpty).toList();
    DevNotificationsResponse ok(Object? json) =>
        DevNotificationsResponse(200, jsonEncode(json));
    const bad = DevNotificationsResponse(400, '{"code":"invalid_request"}');
    const method405 = DevNotificationsResponse(405, '{"code":"method"}');
    Object? decoded() {
      try {
        return body.isEmpty ? const <String, Object?>{} : jsonDecode(body);
      } on FormatException {
        return null;
      }
    }

    try {
      if (parts.isEmpty) {
        if (method != 'GET') return method405;
        final category = NotificationCategory.values
            .where((value) => value.name == query['category'])
            .firstOrNull;
        final page = await inbox.list(category: category);
        return ok({
          'items': [
            for (final item in page.items) NotificationCodec.encodeItem(item),
          ],
          'unreadCount': page.unreadCount,
          'nextCursor': null,
        });
      }
      if (parts.first == 'preferences' && parts.length == 1) {
        if (method == 'GET') {
          return ok(
            NotificationCodec.encodePreferences(await inbox.loadPreferences()),
          );
        }
        if (method != 'POST') return method405;
        final json = decoded();
        if (json is! Map) return bad;
        final saved = await inbox.savePreferences(
          NotificationCodec.preferences(Map<String, Object?>.from(json)),
        );
        return ok(NotificationCodec.encodePreferences(saved));
      }
      if (method != 'POST') return method405;
      final json = decoded();
      if (json is! Map) return bad;
      if (parts.first == 'simulate' && parts.length == 1) {
        // Development only: makes the sample server deliver a new item.
        final item = _simulated(json, now ?? DateTime.now().toUtc());
        inbox.add(item);
        return ok(NotificationCodec.encodeItem(item));
      }
      if (parts.first == 'read' && parts.length == 1) {
        final ids = [
          for (final id in (json['ids'] as List?) ?? const [])
            if (id is String) id,
        ];
        return ok({
          'unreadCount': await inbox.markRead(
            ids: ids,
            all: json['all'] == true,
          ),
        });
      }
      if (parts.first == 'undo' && parts.length == 1) {
        final token = json['undoToken'];
        if (token is! String) return bad;
        await inbox.undoRemove(RemovedNotification(token));
        return ok({'restored': true});
      }
      if (parts.length == 2 && parts[1] == 'remove') {
        final removed = await inbox.remove(Uri.decodeComponent(parts[0]));
        return ok({'undoToken': removed.undoToken});
      }
      if (parts.length == 2 && parts[1] == 'action') {
        final action = NotificationAction.values
            .where((value) => value.name == json['action'])
            .firstOrNull;
        if (action == null) return bad;
        final item = await inbox.act(Uri.decodeComponent(parts[0]), action);
        return ok(NotificationCodec.encodeItem(item));
      }
    } on StateError catch (error) {
      return DevNotificationsResponse(404, jsonEncode({'code': error.message}));
    }
    return const DevNotificationsResponse(404, '{"code":"not_found"}');
  }
}
