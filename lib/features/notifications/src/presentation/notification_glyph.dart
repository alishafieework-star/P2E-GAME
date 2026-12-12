import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../../l10n/generated/app_localizations.dart';
import '../application/notification_inbox.dart';
import '../domain/notification_models.dart';
import 'widgets/notification_artwork.dart';
import 'widgets/notification_row.dart';

/// Backend glyph keys (the Figma set). Unknown keys fall back by type.
(NotificationArtworkId, NotificationRowTone) notificationGlyph(
  AppNotification item,
) {
  const star = (NotificationArtworkId.inboxStar, NotificationRowTone.pink);
  const send = (NotificationArtworkId.inboxSend, NotificationRowTone.cyan);
  const person = (
    NotificationArtworkId.inboxPersonAdd,
    NotificationRowTone.pink,
  );
  const timer = (NotificationArtworkId.inboxTimer, NotificationRowTone.cyan);
  const wallet = (NotificationArtworkId.inboxWallet, NotificationRowTone.teal);
  const target = (
    NotificationArtworkId.inboxTarget,
    NotificationRowTone.emerald,
  );
  const help = (NotificationArtworkId.inboxHelp, NotificationRowTone.teal);
  return switch (item.icon) {
    'star' => star,
    'send' => send,
    'person_add' => person,
    'timer' => timer,
    'wallet' => wallet,
    'target' => target,
    'help' => help,
    _ => switch (item.type) {
      NotificationType.rewards => star,
      NotificationType.friends => person,
      NotificationType.clan => send,
      NotificationType.events || NotificationType.updates => timer,
      NotificationType.missions => target,
      NotificationType.shop => help,
      NotificationType.wallet => wallet,
    },
  };
}

/// "now", "5m", "2h", "Yesterday", weekday or date for an inbox row.
String notificationTimeLabel(BuildContext context, DateTime createdAt) {
  final s = AppLocalizations.of(context);
  final now = DateTime.now();
  final age = now.difference(createdAt);
  if (age.inMinutes < 1) return s.notifTimeNow;
  if (age.inMinutes < 60) return s.notifTimeMinutes(age.inMinutes);
  if (inboxDayOf(createdAt, now) == InboxDay.today) {
    return s.notifTimeHours(age.inHours);
  }
  final yesterday = now.subtract(const Duration(days: 1));
  final local = createdAt.toLocal();
  if (local.year == yesterday.year &&
      local.month == yesterday.month &&
      local.day == yesterday.day) {
    return s.notifTimeYesterday;
  }
  final locale = Localizations.localeOf(context).toString();
  return age.inDays < 7
      ? DateFormat.E(locale).format(local)
      : DateFormat.MMMd(locale).format(local);
}
