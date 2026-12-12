import 'package:flutter/widgets.dart';

/// App-level state of the notification bell (D-457, supersedes D-224/D-245).
///
/// `lib/app` provides it once above the navigator. Bars read it, so no page
/// passes unread flags or destinations around. [onOpen] is null while the
/// player is signed out or the inbox is unavailable, which keeps the bell
/// disabled.
class NotificationBellScope extends InheritedWidget {
  const NotificationBellScope({
    super.key,
    required this.hasUnread,
    required this.onOpen,
    required super.child,
  });

  final bool hasUnread;
  final void Function(BuildContext context)? onOpen;

  static NotificationBellScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NotificationBellScope>();

  @override
  bool updateShouldNotify(NotificationBellScope old) =>
      hasUnread != old.hasUnread || (onOpen == null) != (old.onOpen == null);
}
