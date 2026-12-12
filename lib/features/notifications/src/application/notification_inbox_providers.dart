import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/session/session.dart';
import '../domain/notification_models.dart';
import '../domain/repositories.dart';
import 'notification_inbox.dart';
import '../domain/notification_inbox_cache.dart';
import 'notification_inbox_cache.dart';
import 'notification_providers.dart';

/// The account's inbox (Figma `20433:181634`). Scope-watched so another
/// account never sees this one's items (D-184). Every change is optimistic and
/// rolls back when the server refuses; the server owns the outcome.
final notificationInboxProvider =
    AsyncNotifierProvider<NotificationInboxController, InboxState>(
      NotificationInboxController.new,
    );

class NotificationInboxController extends AsyncNotifier<InboxState> {
  NotificationRepository _repository() {
    final repository = ref.read(notificationRepositoryProvider);
    if (repository == null) throw StateError('notifications_unavailable');
    return repository;
  }

  @override
  Future<InboxState> build() async {
    ref.watch(sessionScopeProvider);
    ref.watch(notificationRepositoryProvider);
    final cache = ref.watch(notificationInboxCacheProvider);
    try {
      final page = await _repository().list();
      final fresh = InboxState(
        items: page.items,
        unreadCount: page.unreadCount,
        nextCursor: page.nextCursor,
      );
      _persist(cache, fresh);
      return fresh;
    } on Object {
      // Offline start: the last copy of this account's inbox, marked stale.
      final saved = await _readCache(cache);
      if (saved == null) rethrow;
      return InboxState(
        items: saved.items,
        unreadCount: saved.unreadCount,
        stale: true,
      );
    }
  }

  Future<InboxSnapshot?> _readCache(NotificationInboxCache? cache) async {
    try {
      return await cache?.read();
    } on Object {
      return null;
    }
  }

  void _persist(NotificationInboxCache? cache, InboxState value) {
    if (cache == null || value.stale) return;
    unawaited(
      cache
          .write(
            InboxSnapshot(items: value.items, unreadCount: value.unreadCount),
          )
          .then((_) {}, onError: (Object _) {}),
    );
  }

  /// Keeps the on-disk copy in step with what the server confirmed.
  void _save() {
    final value = _current;
    if (value == null) return;
    _persist(ref.read(notificationInboxCacheProvider), value);
  }

  InboxState? get _current => state.value;

  /// Pulls the first page again. With a list on screen a failure keeps it and
  /// marks it stale (offline); only an empty inbox shows the error state.
  Future<void> refresh() async {
    final current = _current;
    if (current == null) {
      ref.invalidateSelf();
      await future;
      return;
    }
    try {
      final page = await _repository().list();
      if (!ref.mounted) return;
      state = AsyncData(
        InboxState(
          items: page.items,
          unreadCount: page.unreadCount,
          nextCursor: page.nextCursor,
        ),
      );
      _save();
    } on Object {
      if (ref.mounted) {
        state = AsyncData((_current ?? current).copyWith(stale: true));
      }
      rethrow;
    }
  }

  Future<void> loadMore() async {
    final current = _current;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final page = await _repository().list(cursor: current.nextCursor);
      if (ref.mounted) state = AsyncData((_current ?? current).append(page));
    } on Object {
      if (ref.mounted) {
        state = AsyncData((_current ?? current).copyWith(loadingMore: false));
      }
    }
  }

  Future<void> markAllRead() async {
    final before = _current;
    if (before == null || before.unreadCount == 0) return;
    state = AsyncData(before.markAllRead());
    try {
      await _repository().markRead(all: true);
      _save();
    } on Object {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }

  /// Opening an item reads it. A refused write is not worth interrupting for.
  Future<void> markRead(String id) async {
    final before = _current;
    if (before == null) return;
    final next = before.markRead(id);
    if (identical(next, before)) return;
    state = AsyncData(next);
    try {
      await _repository().markRead(ids: [id]);
      _save();
    } on Object {
      if (ref.mounted) state = AsyncData(before);
    }
  }

  /// Claim / Accept / Decline. The row changes only to what the server answers.
  Future<void> act(String id, NotificationAction action) async {
    final updated = await _repository().act(id, action);
    final current = _current;
    if (current != null && ref.mounted) {
      state = AsyncData(current.replace(updated));
      _save();
    }
  }

  Future<InboxRemoval> remove(String id) async {
    final before = _current;
    if (before == null) throw StateError('notifications_unavailable');
    final item = before.items.firstWhere((entry) => entry.id == id);
    state = AsyncData(before.remove(id));
    try {
      final removal = InboxRemoval(item, await _repository().remove(id));
      _save();
      return removal;
    } on Object {
      if (ref.mounted) state = AsyncData(_current?.restore(item) ?? before);
      rethrow;
    }
  }

  Future<void> undoRemove(InboxRemoval removal) async {
    await _repository().undoRemove(removal.removed);
    final current = _current;
    if (current != null && ref.mounted) {
      state = AsyncData(current.restore(removal.item));
      _save();
    }
  }
}
