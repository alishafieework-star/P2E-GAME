import 'notification_models.dart';

/// The last inbox the server gave this account, kept so an offline start can
/// still show it (D-184: a delivery optimisation, never a source of truth).
final class InboxSnapshot {
  const InboxSnapshot({required this.items, required this.unreadCount});

  final List<AppNotification> items;
  final int unreadCount;
}

/// Account-scoped on-disk copy of the first inbox page. Bound by `lib/app`
/// for the signed-in account only; [clear] runs on logout and account change.
abstract interface class NotificationInboxCache {
  Future<InboxSnapshot?> read();
  Future<void> write(InboxSnapshot snapshot);
  Future<void> clear();
}
