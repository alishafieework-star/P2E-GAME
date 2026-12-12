import 'dart:convert';

import '../../../../shared/backend/json_transport.dart';
import '../domain/notification_models.dart';
import '../domain/notification_preferences.dart';
import '../domain/repositories.dart';
import 'notification_codec.dart';

/// HTTP gateway for docs/api/notifications/README.md. The shared transport
/// attaches the signed-in user's token (D-185); this class never builds auth.
final class HttpNotificationRepository implements NotificationRepository {
  const HttpNotificationRepository(this.transport, this.base);

  final JsonHttpTransport transport;
  final Uri base;

  Future<Map<String, Object?>> _call(
    String path,
    JsonMethod method, [
    Object? body,
  ]) async {
    final response = await transport.send(
      uri: base.resolve('v1/notifications$path'),
      method: method,
      body: body,
      headers: const {'accept': 'application/json'},
      timeout: const Duration(seconds: 8),
    );
    if (response.status != 200) {
      throw StateError('Notifications request failed (${response.status})');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map) throw const FormatException('notifications');
    return Map<String, Object?>.from(decoded);
  }

  @override
  Future<NotificationPage> list({
    NotificationCategory? category,
    String? cursor,
  }) async {
    final query = [
      if (category != null) 'category=${category.name}',
      if (cursor != null) 'cursor=${Uri.encodeQueryComponent(cursor)}',
    ].join('&');
    final json = await _call(query.isEmpty ? '' : '?$query', JsonMethod.get);
    return NotificationPage(
      items: [
        for (final entry in (json['items'] as List?) ?? const [])
          if (entry is Map)
            ?NotificationCodec.item(Map<String, Object?>.from(entry)),
      ],
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
      nextCursor: json['nextCursor'] as String?,
    );
  }

  @override
  Future<int> markRead({List<String> ids = const [], bool all = false}) async {
    final json = await _call('/read', JsonMethod.post, {
      'ids': ids,
      'all': all,
    });
    return (json['unreadCount'] as num?)?.toInt() ?? 0;
  }

  @override
  Future<RemovedNotification> remove(String id) async {
    final json = await _call(
      '/${Uri.encodeComponent(id)}/remove',
      JsonMethod.post,
      const {},
    );
    final token = json['undoToken'];
    if (token is! String) throw const FormatException('undoToken');
    return RemovedNotification(token);
  }

  @override
  Future<void> undoRemove(RemovedNotification removed) async {
    await _call('/undo', JsonMethod.post, {'undoToken': removed.undoToken});
  }

  @override
  Future<AppNotification> act(String id, NotificationAction action) async {
    final json = await _call(
      '/${Uri.encodeComponent(id)}/action',
      JsonMethod.post,
      {'action': action.name},
    );
    final item = NotificationCodec.item(json);
    if (item == null) throw const FormatException('notification');
    return item;
  }

  @override
  Future<AccountNotificationPreferences> loadPreferences() async =>
      NotificationCodec.preferences(
        await _call('/preferences', JsonMethod.get),
      );

  @override
  Future<AccountNotificationPreferences> savePreferences(
    AccountNotificationPreferences preferences,
  ) async => NotificationCodec.preferences(
    await _call(
      '/preferences',
      JsonMethod.post,
      NotificationCodec.encodePreferences(preferences),
    ),
  );
}
