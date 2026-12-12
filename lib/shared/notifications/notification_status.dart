import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Read-only notification state that other features show (Settings row value,
/// bell dot). The notifications feature owns the truth; `lib/app` binds these
/// to it so features never import each other (D-455).

/// Account master switch, or null while unknown or unavailable.
final notificationsEnabledProvider = Provider<bool?>((_) => null);

/// Unread inbox items for the signed-in account (drives the bell dot).
final unreadNotificationCountProvider = Provider<int>((_) => 0);
