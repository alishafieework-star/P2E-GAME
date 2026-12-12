import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/core/storage/account_json_store.dart';
import 'package:mygame_p2e/core/storage/json_store.dart';
import 'package:mygame_p2e/features/notifications/notifications.dart';
import 'package:mygame_p2e/features/notifications/notifications_data.dart';
import 'package:mygame_p2e/shared/session/session.dart';

class _MapStore implements JsonStore {
  final data = <String, String>{};
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async => data[key] = value;
  @override
  Future<void> delete(String key) async => data.remove(key);
  @override
  Future<List<String>> keys() async => data.keys.toList();
}

class _Scoped extends SessionScopeController {
  @override
  SessionScope build() => const SessionScope(userId: 'a', sessionEpoch: 1);
}

class _Offline implements NotificationRepository {
  Never _fail() => throw StateError('offline');
  @override
  Future<NotificationPage> list({
    NotificationCategory? category,
    String? cursor,
  }) async => _fail();
  @override
  Future<int> markRead({List<String> ids = const [], bool all = false}) async =>
      _fail();
  @override
  Future<RemovedNotification> remove(String id) async => _fail();
  @override
  Future<void> undoRemove(RemovedNotification removed) async => _fail();
  @override
  Future<AppNotification> act(String id, NotificationAction action) async =>
      _fail();
  @override
  Future<AccountNotificationPreferences> loadPreferences() async => _fail();
  @override
  Future<AccountNotificationPreferences> savePreferences(
    AccountNotificationPreferences preferences,
  ) async => _fail();
}

AppNotification _item(String id, {bool unread = true}) => AppNotification(
  id: id,
  type: NotificationType.rewards,
  icon: 'star',
  title: 'Title $id',
  subtitle: 'Sub $id',
  meta: const ['m'],
  createdAt: DateTime.utc(2026, 12, 12, 10),
  unread: unread,
  actions: const [NotificationAction.claim],
  deepLink: '/missions',
);

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  test('a snapshot round-trips and is capped', () async {
    final cache = JsonNotificationInboxCache(_MapStore());
    expect(await cache.read(), isNull);
    await cache.write(
      InboxSnapshot(
        items: [for (var i = 0; i < 80; i++) _item('n$i')],
        unreadCount: 7,
      ),
    );
    final back = (await cache.read())!;
    expect(back.unreadCount, 7);
    expect(back.items, hasLength(JsonNotificationInboxCache.maxItems));
    expect(back.items.first.title, 'Title n0');
    expect(back.items.first.actions, [NotificationAction.claim]);
    expect(back.items.first.deepLink, '/missions');
    await cache.clear();
    expect(await cache.read(), isNull);
  });

  test('a damaged copy reads as nothing', () async {
    final store = _MapStore();
    store.data[JsonNotificationInboxCache.key] = '{"v":2}';
    expect(await JsonNotificationInboxCache(store).read(), isNull);
    store.data[JsonNotificationInboxCache.key] = 'not json';
    expect(await JsonNotificationInboxCache(store).read(), isNull);
  });

  test('two accounts never see each other\'s inbox', () async {
    final store = _MapStore();
    final a = JsonNotificationInboxCache(AccountJsonStore(store, 'a'));
    final b = JsonNotificationInboxCache(AccountJsonStore(store, 'b'));
    await a.write(InboxSnapshot(items: [_item('only-a')], unreadCount: 1));
    expect(await b.read(), isNull);
    expect((await a.read())!.items.single.id, 'only-a');
    await a.clear();
    expect(await a.read(), isNull);
  });

  ProviderContainer container(
    NotificationRepository repository,
    NotificationInboxCache cache,
  ) {
    final c = ProviderContainer(
      overrides: [
        sessionScopeProvider.overrideWith(_Scoped.new),
        notificationRepositoryProvider.overrideWithValue(repository),
        notificationInboxCacheProvider.overrideWithValue(cache),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('an offline start shows the saved inbox as stale', () async {
    final cache = JsonNotificationInboxCache(_MapStore());
    await cache.write(InboxSnapshot(items: [_item('x')], unreadCount: 1));
    final c = container(_Offline(), cache);
    final inbox = await c.read(notificationInboxProvider.future);
    expect(inbox.stale, isTrue);
    expect(inbox.items.single.id, 'x');
    expect(inbox.unreadCount, 1);
  });

  test('offline with nothing saved is still an error', () async {
    final c = container(_Offline(), JsonNotificationInboxCache(_MapStore()));
    await expectLater(
      c.read(notificationInboxProvider.future),
      throwsStateError,
    );
  });

  test('a successful load saves, and later changes are saved too', () async {
    final store = _MapStore();
    final cache = JsonNotificationInboxCache(store);
    final repo = InMemoryNotificationRepository(
      items: [_item('a'), _item('b')],
    );
    final c = container(repo, cache);
    final inbox = await c.read(notificationInboxProvider.future);
    expect(inbox.stale, isFalse);
    await _settle();
    expect((await cache.read())!.items, hasLength(2));
    await c.read(notificationInboxProvider.notifier).markAllRead();
    await _settle();
    final saved = (await cache.read())!;
    expect(saved.unreadCount, 0);
    expect(saved.items.every((item) => !item.unread), isTrue);
  });

  test('a stale list is never written back over the saved one', () async {
    final store = _MapStore();
    final cache = JsonNotificationInboxCache(store);
    await cache.write(InboxSnapshot(items: [_item('x')], unreadCount: 1));
    final before = store.data[JsonNotificationInboxCache.key];
    final c = container(_Offline(), cache);
    await c.read(notificationInboxProvider.future);
    await _settle();
    expect(store.data[JsonNotificationInboxCache.key], before);
  });
}
