import '../domain/notification_models.dart';
import '../domain/notification_preferences.dart';
import '../domain/repositories.dart';

/// Development/test repository holding one account's inbox in memory. It
/// mirrors the contract in docs/api/notifications/README.md; production uses
/// the HTTP gateway (N4). It is never an authority for business outcomes.
final class InMemoryNotificationRepository implements NotificationRepository {
  InMemoryNotificationRepository({
    required List<AppNotification> items,
    AccountNotificationPreferences preferences =
        const AccountNotificationPreferences(),
  }) : _items = [...items],
       // ignore: prefer_initializing_formals
       _preferences = preferences;

  final List<AppNotification> _items;
  final Map<String, (int, AppNotification)> _removed = {};
  AccountNotificationPreferences _preferences;
  int _token = 0;

  /// Development only: a new item arrives (the server pushes it in real life).
  void add(AppNotification item) => _items.add(item);

  int get _unread => _items.where((item) => item.unread).length;

  @override
  Future<NotificationPage> list({
    NotificationCategory? category,
    String? cursor,
  }) async {
    final sorted = [..._items]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return NotificationPage(
      items: [
        for (final item in sorted)
          if (category == null || item.category == category) item,
      ],
      unreadCount: _unread,
    );
  }

  @override
  Future<int> markRead({List<String> ids = const [], bool all = false}) async {
    for (var i = 0; i < _items.length; i++) {
      if (all || ids.contains(_items[i].id)) {
        _items[i] = _items[i].copyWith(unread: false);
      }
    }
    return _unread;
  }

  @override
  Future<RemovedNotification> remove(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index < 0) throw StateError('notification_not_found');
    final token = 'undo-${_token++}';
    _removed[token] = (index, _items.removeAt(index));
    return RemovedNotification(token);
  }

  @override
  Future<void> undoRemove(RemovedNotification removed) async {
    final entry = _removed.remove(removed.undoToken);
    if (entry == null) throw StateError('undo_expired');
    _items.insert(entry.$1.clamp(0, _items.length), entry.$2);
  }

  @override
  Future<AppNotification> act(String id, NotificationAction action) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index < 0) throw StateError('notification_not_found');
    if (!_items[index].actions.contains(action)) {
      throw StateError('action_not_available');
    }
    return _items[index] = _items[index].copyWith(unread: false, actions: []);
  }

  @override
  Future<AccountNotificationPreferences> loadPreferences() async =>
      _preferences;

  @override
  Future<AccountNotificationPreferences> savePreferences(
    AccountNotificationPreferences preferences,
  ) async => _preferences = preferences;
}
