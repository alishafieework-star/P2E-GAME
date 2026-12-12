import '../domain/notification_models.dart';
import '../domain/notification_preferences.dart';

/// JSON mapping for docs/api/notifications/README.md. Unknown enum values are
/// dropped so a newer backend cannot crash an older client.
abstract final class NotificationCodec {
  static AppNotification? item(Map<String, Object?> json) {
    final type = _byName(NotificationType.values, json['type']);
    final id = json['id'];
    final title = json['title'];
    final created = DateTime.tryParse('${json['createdAt']}');
    if (type == null || id is! String || title is! String || created == null) {
      return null;
    }
    return AppNotification(
      id: id,
      type: type,
      icon: '${json['icon'] ?? type.name}',
      title: title,
      subtitle: json['subtitle'] as String?,
      meta: [for (final entry in (json['meta'] as List?) ?? const []) '$entry'],
      createdAt: created.toUtc(),
      unread: json['unread'] != false,
      urgent: json['urgent'] == true,
      actions: [
        for (final entry in (json['actions'] as List?) ?? const [])
          ?_byName(NotificationAction.values, entry),
      ],
      deepLink: json['deepLink'] as String?,
    );
  }

  static Map<String, Object?> encodeItem(AppNotification item) => {
    'id': item.id,
    'category': item.category.name,
    'type': item.type.name,
    'icon': item.icon,
    'title': item.title,
    'subtitle': item.subtitle,
    'meta': item.meta,
    'createdAt': item.createdAt.toUtc().toIso8601String(),
    'unread': item.unread,
    'urgent': item.urgent,
    'actions': [for (final action in item.actions) action.name],
    'deepLink': item.deepLink,
  };

  static AccountNotificationPreferences preferences(Map<String, Object?> json) {
    final types = (json['types'] as Map?) ?? const {};
    final quiet = (json['quietHours'] as Map?) ?? const {};
    final delivery = (json['delivery'] as Map?) ?? const {};
    const fallback = AccountNotificationPreferences();
    return AccountNotificationPreferences(
      enabled: json['enabled'] != false,
      mutedTypes: {
        for (final type in NotificationType.values)
          if (!type.alwaysOn && types[type.name] == false) type,
      },
      quietHours: QuietHours(
        enabled: quiet['enabled'] == true,
        fromMinutes:
            parseTime('${quiet['from']}') ?? fallback.quietHours.fromMinutes,
        toMinutes: parseTime('${quiet['to']}') ?? fallback.quietHours.toMinutes,
        days: {
          for (final day
              in (quiet['days'] as List?) ?? const [0, 1, 2, 3, 4, 5, 6])
            if (day is int && day >= 0 && day < 7) day,
        },
        allowUrgent: quiet['allowUrgent'] != false,
      ),
      pausedUntil: DateTime.tryParse('${json['pausedUntil']}')?.toUtc(),
      push: delivery['push'] != false,
      email: delivery['email'] == true,
      sms: delivery['sms'] != false,
    );
  }

  static Map<String, Object?> encodePreferences(
    AccountNotificationPreferences value,
  ) => {
    'enabled': value.enabled,
    'types': {
      for (final type in NotificationType.values)
        if (!type.alwaysOn) type.name: !value.mutedTypes.contains(type),
    },
    'quietHours': {
      'enabled': value.quietHours.enabled,
      'from': formatTime(value.quietHours.fromMinutes),
      'to': formatTime(value.quietHours.toMinutes),
      'days': (value.quietHours.days.toList()..sort()),
      'allowUrgent': value.quietHours.allowUrgent,
    },
    'pausedUntil': value.pausedUntil?.toUtc().toIso8601String(),
    'delivery': {'push': value.push, 'email': value.email, 'sms': value.sms},
  };

  static int? parseTime(String text) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(text);
    if (match == null) return null;
    final hour = int.parse(match[1]!), minute = int.parse(match[2]!);
    return hour < 24 && minute < 60 ? hour * 60 + minute : null;
  }

  static String formatTime(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
      '${(minutes % 60).toString().padLeft(2, '0')}';

  static T? _byName<T extends Enum>(List<T> values, Object? name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}
