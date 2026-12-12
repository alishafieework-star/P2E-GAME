import 'dart:convert';

import '../../../../core/storage/json_store.dart';
import '../domain/notification_inbox_cache.dart';
import 'notification_codec.dart';

/// Keeps the first inbox page as one JSON entry in an account-scoped store.
final class JsonNotificationInboxCache implements NotificationInboxCache {
  JsonNotificationInboxCache(this._store);

  /// Logical key; the store adds the account namespace.
  static const key = 'notifications/inbox';

  /// Enough for the first screens; older items load from the server.
  static const maxItems = 50;

  final JsonStore _store;

  @override
  Future<InboxSnapshot?> read() async {
    final raw = await _store.read(key);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map || json['v'] != 1) return null;
      final unread = json['unread'];
      final list = json['items'];
      if (unread is! int || list is! List) return null;
      final items = [
        for (final entry in list)
          if (entry is Map)
            ?NotificationCodec.item(entry.cast<String, Object?>()),
      ];
      return InboxSnapshot(items: items, unreadCount: unread);
    } on Object {
      // A damaged copy is not worth showing; the next success replaces it.
      return null;
    }
  }

  @override
  Future<void> write(InboxSnapshot snapshot) => _store.write(
    key,
    jsonEncode({
      'v': 1,
      'unread': snapshot.unreadCount,
      'items': [
        for (final item in snapshot.items.take(maxItems))
          NotificationCodec.encodeItem(item),
      ],
    }),
  );

  @override
  Future<void> clear() => _store.delete(key);
}
