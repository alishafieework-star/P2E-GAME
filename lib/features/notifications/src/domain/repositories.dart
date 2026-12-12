import 'notification_models.dart';
import 'notification_preferences.dart';

abstract interface class NotificationRepository {
  Future<NotificationPage> list({
    NotificationCategory? category,
    String? cursor,
  });
  Future<int> markRead({List<String> ids = const [], bool all = false});
  Future<RemovedNotification> remove(String id);
  Future<void> undoRemove(RemovedNotification removed);
  Future<AppNotification> act(String id, NotificationAction action);
  Future<AccountNotificationPreferences> loadPreferences();
  Future<AccountNotificationPreferences> savePreferences(
    AccountNotificationPreferences preferences,
  );
}
