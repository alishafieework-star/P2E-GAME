import 'notification_models.dart';

/// Quiet hours window (Master `20689:198731`). Days use 0 = Sunday … 6 =
/// Saturday, matching the S M T W T F S chips. A window that crosses midnight
/// belongs to the day it starts on.
final class QuietHours {
  const QuietHours({
    this.enabled = false,
    this.fromMinutes = 23 * 60,
    this.toMinutes = 8 * 60,
    this.days = const {0, 1, 2, 3, 4, 5, 6},
    this.allowUrgent = true,
  });

  final bool enabled, allowUrgent;
  final int fromMinutes, toMinutes;
  final Set<int> days;

  QuietHours copyWith({
    bool? enabled,
    int? fromMinutes,
    int? toMinutes,
    Set<int>? days,
    bool? allowUrgent,
  }) => QuietHours(
    enabled: enabled ?? this.enabled,
    fromMinutes: fromMinutes ?? this.fromMinutes,
    toMinutes: toMinutes ?? this.toMinutes,
    days: days ?? this.days,
    allowUrgent: allowUrgent ?? this.allowUrgent,
  );

  /// True when [local] falls inside an enabled window. Equal start and end is
  /// an empty window, never "all day".
  bool contains(DateTime local) {
    if (!enabled || fromMinutes == toMinutes) return false;
    final minute = local.hour * 60 + local.minute;
    final today = local.weekday % DateTime.daysPerWeek;
    final yesterday = (today + 6) % DateTime.daysPerWeek;
    if (fromMinutes < toMinutes) {
      return days.contains(today) &&
          minute >= fromMinutes &&
          minute < toMinutes;
    }
    return (days.contains(today) && minute >= fromMinutes) ||
        (days.contains(yesterday) && minute < toMinutes);
  }
}

/// Account-scoped, server-owned notification preferences (D-455).
final class AccountNotificationPreferences {
  const AccountNotificationPreferences({
    this.enabled = true,
    this.mutedTypes = const {},
    this.quietHours = const QuietHours(),
    this.pausedUntil,
    this.push = true,
    this.email = false,
    this.sms = true,
  });

  final bool enabled, push, email, sms;
  final Set<NotificationType> mutedTypes;
  final QuietHours quietHours;
  final DateTime? pausedUntil;

  bool isMuted(NotificationType type) =>
      !type.alwaysOn && mutedTypes.contains(type);

  bool isPaused(DateTime now) =>
      pausedUntil != null && pausedUntil!.isAfter(now);

  AccountNotificationPreferences copyWith({
    bool? enabled,
    Set<NotificationType>? mutedTypes,
    QuietHours? quietHours,
    DateTime? pausedUntil,
    bool clearPause = false,
    bool? push,
    bool? email,
    bool? sms,
  }) => AccountNotificationPreferences(
    enabled: enabled ?? this.enabled,
    mutedTypes: mutedTypes ?? this.mutedTypes,
    quietHours: quietHours ?? this.quietHours,
    pausedUntil: clearPause ? null : pausedUntil ?? this.pausedUntil,
    push: push ?? this.push,
    email: email ?? this.email,
    sms: sms ?? this.sms,
  );
}
