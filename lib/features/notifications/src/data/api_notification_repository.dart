import '../../../../core/errors/app_failure.dart';
import '../../../../core/time/server_time.dart';
import '../../../../shared/backend/api_client.dart';
import '../../../../shared/backend/json_values.dart';
import '../domain/notification_models.dart';
import '../domain/notification_preferences.dart';
import '../domain/repositories.dart';

/// The backend's player inbox (`player/inbox`) and notification settings
/// (`player/notice-prefs`). Supersedes the provisional `v1/notifications`
/// contract of D-455 for the real backend.
final class ApiNotificationRepository implements NotificationRepository {
  const ApiNotificationRepository(this.client, this.path, {this.now});

  static const inbox = '/api/notification/player/inbox';
  static const prefs = '/api/notification/player/notice-prefs';
  static const pageSize = 20;

  final ApiClient client;

  /// The app route an item opens. The server sends only a target kind, never
  /// a path, so a notification can open nothing but these (audit 3, D2).
  final String? Function(int targetKind) path;
  final DateTime Function()? now;

  @override
  Future<NotificationPage> list({
    NotificationCategory? category,
    String? cursor,
  }) async {
    final page = int.tryParse(cursor ?? '') ?? 1;
    final group = category == null ? '' : '&group=${category.index + 1}';
    final data = jsonMap(
      (await client.get('$inbox/List?page=$page&pageSize=$pageSize$group'))
          .data,
    );
    if (data == null) throw const ServerFailure();
    final rows = jsonList(data['items']);
    final total = jsonInt(data['totalCount']) ?? rows.length;
    return NotificationPage(
      items: [for (final row in rows) ?_item(row)],
      unreadCount: jsonInt(data['unreadCount']) ?? 0,
      nextCursor: page * pageSize < total && rows.isNotEmpty
          ? '${page + 1}'
          : null,
    );
  }

  AppNotification? _item(Json row) {
    final id = jsonInt(row['id']);
    final title = jsonText(row['title']);
    final created = parseServerTime(row['createdAt']);
    if (id == null || title == null || created == null) return null;
    final type = switch (jsonInt(row['group'])) {
      1 => NotificationType.rewards,
      2 => NotificationType.friends,
      3 => NotificationType.updates,
      _ => NotificationType.shop,
    };
    final target = jsonInt(jsonMap(row['target'])?['kind']);
    final context = jsonText(row['context']);
    return AppNotification(
      id: '$id',
      type: type,
      icon: type.name,
      title: title,
      subtitle: jsonText(row['text']),
      meta: [?context],
      createdAt: created,
      unread: !jsonBool(row['isRead']),
      deepLink: target == null ? null : path(target),
    );
  }

  Future<int> _count(String route, Object? body) async {
    final data = jsonMap((await client.post('$inbox/$route', body: body)).data);
    return jsonInt(data?['count']) ?? 0;
  }

  @override
  Future<int> markRead({List<String> ids = const [], bool all = false}) async {
    if (all) return _count('ReadAll', null);
    var unread = 0;
    for (final id in ids) {
      final number = int.tryParse(id);
      if (number != null) unread = await _count('Read', {'id': number});
    }
    return unread;
  }

  @override
  Future<RemovedNotification> remove(String id) async {
    await _count('Hide', {'id': int.parse(id)});
    return RemovedNotification(id);
  }

  @override
  Future<void> undoRemove(RemovedNotification removed) async {
    await _count('Unhide', {'id': int.parse(removed.undoToken)});
  }

  /// The backend offers no inline actions.
  @override
  Future<AppNotification> act(String id, NotificationAction action) async =>
      throw const BusinessFailure('notification_action_unsupported');

  static const _categoryKeys = {
    NotificationType.missions: 'missions',
    NotificationType.rewards: 'rewards',
    NotificationType.friends: 'friends',
    NotificationType.clan: 'clan',
    NotificationType.events: 'tournaments',
    NotificationType.updates: 'gameUpdates',
    NotificationType.shop: 'shop',
    NotificationType.wallet: 'walletSecurity',
  };

  /// Server quiet days start on Saturday (0), the app's on Sunday (0).
  static int _appDay(int server) => (server + 6) % 7;
  static int _serverDay(int app) => (app + 1) % 7;

  AccountNotificationPreferences _preferences(Object? data) {
    final map = jsonMap(data);
    if (map == null) throw const ServerFailure();
    final off = {
      for (final row in jsonList(map['categories']))
        if (row['isOn'] == false) jsonText(row['key']),
    };
    final quiet = jsonMap(map['quiet']) ?? const <String, Object?>{};
    final days = [
      for (final day in (quiet['days'] as List?) ?? const [])
        if (day is int && day >= 0 && day < 7) _appDay(day),
    ];
    const fallback = QuietHours();
    return AccountNotificationPreferences(
      enabled: map['masterOn'] != false,
      mutedTypes: {
        for (final MapEntry(:key, :value) in _categoryKeys.entries)
          if (!key.alwaysOn && off.contains(value)) key,
      },
      quietHours: QuietHours(
        enabled: days.isNotEmpty,
        fromMinutes: _time(quiet['from']) ?? fallback.fromMinutes,
        toMinutes: _time(quiet['to']) ?? fallback.toMinutes,
        days: days.toSet(),
        allowUrgent: quiet['urgentPass'] != false,
      ),
      pausedUntil: _utc(map['pauseUntil']),
      push: map['push'] != false,
      email: map['email'] == true,
      sms: map['sms'] != false,
    );
  }

  /// `pauseUntil` is UTC even without a zone.
  static DateTime? _utc(Object? value) {
    final parsed = value is String ? DateTime.tryParse(value) : null;
    if (parsed == null) return null;
    return parsed.isUtc
        ? parsed
        : DateTime.utc(
            parsed.year,
            parsed.month,
            parsed.day,
            parsed.hour,
            parsed.minute,
            parsed.second,
          );
  }

  static int? _time(Object? value) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch('$value');
    if (match == null) return null;
    final hour = int.parse(match[1]!), minute = int.parse(match[2]!);
    return hour < 24 && minute < 60 ? hour * 60 + minute : null;
  }

  static String _clock(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
      '${(minutes % 60).toString().padLeft(2, '0')}';

  @override
  Future<AccountNotificationPreferences> loadPreferences() async =>
      _preferences((await client.get('$prefs/Get')).data);

  /// Each change is its own call; the answer of the last one is the truth.
  @override
  Future<AccountNotificationPreferences> savePreferences(
    AccountNotificationPreferences next,
  ) async {
    var current = await loadPreferences();
    Future<void> change(String route, Map<String, Object?> body) async {
      current = _preferences(
        (await client.post('$prefs/$route', body: body)).data,
      );
    }

    if (next.enabled != current.enabled) {
      await change('SetMaster', {'isOn': next.enabled});
    }
    for (final MapEntry(:key, :value) in _categoryKeys.entries) {
      if (key.alwaysOn) continue;
      if (next.isMuted(key) != current.isMuted(key)) {
        await change('SetCategory', {'key': value, 'isOn': !next.isMuted(key)});
      }
    }
    final quiet = next.quietHours, before = current.quietHours;
    if (quiet.enabled != before.enabled ||
        quiet.fromMinutes != before.fromMinutes ||
        quiet.toMinutes != before.toMinutes ||
        quiet.allowUrgent != before.allowUrgent ||
        !quiet.days.containsAll(before.days) ||
        !before.days.containsAll(quiet.days)) {
      await change('SetQuiet', {
        'from': _clock(quiet.fromMinutes),
        'to': _clock(quiet.toMinutes),
        // No days means quiet hours are off on the server.
        'days': quiet.enabled
            ? ([for (final day in quiet.days) _serverDay(day)]..sort())
            : <int>[],
        'urgentPass': quiet.allowUrgent,
      });
    }
    if (next.pausedUntil != current.pausedUntil) {
      await change('Pause', {'mode': _pauseMode(next.pausedUntil)});
    }
    if (next.push != current.push ||
        next.email != current.email ||
        next.sms != current.sms) {
      await change('SetDelivery', {
        'push': next.push,
        'email': next.email,
        'sms': next.sms,
      });
    }
    return current;
  }

  /// The server offers three pauses; the nearest one is chosen.
  String _pauseMode(DateTime? until) {
    if (until == null) return 'off';
    final left = until.difference((now ?? DateTime.now)().toUtc());
    if (left <= Duration.zero) return 'off';
    if (left <= const Duration(minutes: 90)) return '1h';
    if (left <= const Duration(hours: 9)) return '8h';
    return 'tomorrow';
  }
}
