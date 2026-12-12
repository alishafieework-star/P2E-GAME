import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/notification_inbox_cache.dart';

/// Null means no persistent copy (tests, signed out).
final notificationInboxCacheProvider = Provider<NotificationInboxCache?>(
  (_) => null,
);
