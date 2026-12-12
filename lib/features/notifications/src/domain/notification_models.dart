/// Inbox filter tabs (Master `20433:181644`).
enum NotificationCategory { rewards, social, games, account }

/// What an item is about. Each type is one switch under "Notify me about"
/// (Master `20689:197936`) and belongs to one inbox category.
enum NotificationType {
  missions(NotificationCategory.games),
  rewards(NotificationCategory.rewards),
  friends(NotificationCategory.social),
  clan(NotificationCategory.social),
  events(NotificationCategory.games),
  updates(NotificationCategory.games),
  shop(NotificationCategory.account),
  wallet(NotificationCategory.account);

  const NotificationType(this.category);
  final NotificationCategory category;

  /// Wallet & security cannot be turned off ("Always on").
  bool get alwaysOn => this == wallet;
}

enum NotificationAction { claim, accept, decline }

/// One inbox item. Text and ordering belong to the backend (D-184).
final class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.icon,
    required this.title,
    required this.createdAt,
    this.subtitle,
    this.meta = const [],
    this.unread = true,
    this.urgent = false,
    this.actions = const [],
    this.deepLink,
  });

  final String id, icon, title;
  final String? subtitle, deepLink;
  final NotificationType type;
  final List<String> meta;
  final DateTime createdAt;
  final bool unread, urgent;
  final List<NotificationAction> actions;

  NotificationCategory get category => type.category;

  AppNotification copyWith({bool? unread, List<NotificationAction>? actions}) =>
      AppNotification(
        id: id,
        type: type,
        icon: icon,
        title: title,
        createdAt: createdAt,
        subtitle: subtitle,
        meta: meta,
        unread: unread ?? this.unread,
        urgent: urgent,
        actions: actions ?? this.actions,
        deepLink: deepLink,
      );
}

final class NotificationPage {
  const NotificationPage({
    required this.items,
    required this.unreadCount,
    this.nextCursor,
  });
  final List<AppNotification> items;
  final int unreadCount;
  final String? nextCursor;
}

/// Opaque proof that a removal can be reverted for a short time.
final class RemovedNotification {
  const RemovedNotification(this.undoToken);
  final String undoToken;
}
