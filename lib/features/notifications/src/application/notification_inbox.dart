import '../domain/notification_models.dart';

/// Immutable inbox snapshot plus the pure reducers the controller uses, so the
/// list rules (read, remove, undo, filter) are testable without Riverpod.
final class InboxState {
  const InboxState({
    required this.items,
    required this.unreadCount,
    this.nextCursor,
    this.loadingMore = false,
    this.stale = false,
  });

  /// Newest first. Order and content come from the backend (D-184).
  final List<AppNotification> items;
  final int unreadCount;
  final String? nextCursor;
  final bool loadingMore;

  /// True while the last refresh failed and [items] is the last known list.
  final bool stale;

  bool get hasMore => nextCursor != null;

  /// Items of one inbox tab; null is "All".
  List<AppNotification> visible(NotificationCategory? category) => [
    for (final item in items)
      if (category == null || item.category == category) item,
  ];

  InboxState copyWith({
    List<AppNotification>? items,
    int? unreadCount,
    String? Function()? nextCursor,
    bool? loadingMore,
    bool? stale,
  }) => InboxState(
    items: items ?? this.items,
    unreadCount: unreadCount ?? this.unreadCount,
    nextCursor: nextCursor == null ? this.nextCursor : nextCursor(),
    loadingMore: loadingMore ?? this.loadingMore,
    stale: stale ?? this.stale,
  );

  InboxState markAllRead() => copyWith(
    items: [for (final item in items) item.copyWith(unread: false)],
    unreadCount: 0,
  );

  InboxState markRead(String id) {
    final index = items.indexWhere((item) => item.id == id);
    if (index < 0 || !items[index].unread) return this;
    final next = [...items]..[index] = items[index].copyWith(unread: false);
    return copyWith(items: next, unreadCount: _decrement(unreadCount));
  }

  InboxState replace(AppNotification updated) {
    final index = items.indexWhere((item) => item.id == updated.id);
    if (index < 0) return this;
    final next = [...items]..[index] = updated;
    final was = items[index].unread;
    return copyWith(
      items: next,
      unreadCount: was && !updated.unread
          ? _decrement(unreadCount)
          : unreadCount,
    );
  }

  InboxState remove(String id) {
    final index = items.indexWhere((item) => item.id == id);
    if (index < 0) return this;
    final gone = items[index];
    return copyWith(
      items: [...items]..removeAt(index),
      unreadCount: gone.unread ? _decrement(unreadCount) : unreadCount,
    );
  }

  /// Puts [item] back where its time says (the list is newest first).
  InboxState restore(AppNotification item) {
    if (items.any((existing) => existing.id == item.id)) return this;
    final next = [...items, item]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return copyWith(
      items: next,
      unreadCount: item.unread ? unreadCount + 1 : unreadCount,
    );
  }

  InboxState append(NotificationPage page) {
    final known = {for (final item in items) item.id};
    return copyWith(
      items: [
        ...items,
        for (final item in page.items)
          if (!known.contains(item.id)) item,
      ],
      unreadCount: page.unreadCount,
      nextCursor: () => page.nextCursor,
      loadingMore: false,
    );
  }

  static int _decrement(int value) => value > 0 ? value - 1 : 0;
}

/// Day buckets of the inbox (Figma `Today` and `Earlier`).
enum InboxDay { today, earlier }

InboxDay inboxDayOf(DateTime createdAt, DateTime now) {
  final local = createdAt.toLocal();
  final current = now.toLocal();
  final sameDay =
      local.year == current.year &&
      local.month == current.month &&
      local.day == current.day;
  return sameDay ? InboxDay.today : InboxDay.earlier;
}

/// What a removal needs to be taken back while the toast is up.
final class InboxRemoval {
  const InboxRemoval(this.item, this.removed);
  final AppNotification item;
  final RemovedNotification removed;
}
