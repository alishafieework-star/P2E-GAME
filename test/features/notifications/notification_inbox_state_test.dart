import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/notifications/notifications.dart';

AppNotification _n(
  String id,
  DateTime at, {
  bool unread = true,
  NotificationType type = NotificationType.rewards,
}) => AppNotification(
  id: id,
  type: type,
  icon: 'star',
  title: id,
  createdAt: at,
  unread: unread,
);

void main() {
  final now = DateTime(2026, 12, 12, 12);
  final state = InboxState(
    items: [
      _n('a', now),
      _n('b', now.subtract(const Duration(hours: 1)), unread: false),
      _n(
        'c',
        now.subtract(const Duration(days: 1)),
        type: NotificationType.friends,
      ),
    ],
    unreadCount: 2,
  );

  test('visible filters by tab and keeps order', () {
    expect(state.visible(null).map((e) => e.id), ['a', 'b', 'c']);
    expect(state.visible(NotificationCategory.social).map((e) => e.id), ['c']);
  });

  test('markAllRead and markRead update the unread count', () {
    expect(state.markAllRead().unreadCount, 0);
    expect(state.markRead('a').unreadCount, 1);
    expect(state.markRead('b').unreadCount, 2, reason: 'already read');
  });

  test('remove then restore puts the item back by time', () {
    final removed = state.remove('a');
    expect(removed.items.map((e) => e.id), ['b', 'c']);
    expect(removed.unreadCount, 1);
    final back = removed.restore(state.items.first);
    expect(back.items.map((e) => e.id), ['a', 'b', 'c']);
    expect(back.unreadCount, 2);
  });

  test('replace with a read item lowers the count; append dedupes', () {
    final read = state.replace(state.items.first.copyWith(unread: false));
    expect(read.unreadCount, 1);
    final more = state.append(
      NotificationPage(items: [state.items.first], unreadCount: 2),
    );
    expect(more.items, hasLength(3));
  });

  test('inboxDayOf buckets by local calendar day', () {
    expect(inboxDayOf(now, now), InboxDay.today);
    expect(
      inboxDayOf(now.subtract(const Duration(days: 1)), now),
      InboxDay.earlier,
    );
  });
}
