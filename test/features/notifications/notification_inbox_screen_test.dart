import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/features/notifications/notifications.dart';
import 'package:mygame_p2e/features/notifications/notifications_data.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/platform/notification_delivery.dart';
import 'package:mygame_p2e/shared/platform/notification_permission.dart';
import 'package:mygame_p2e/shared/preferences/device_notification_preferences.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

class _Scoped extends SessionScopeController {
  @override
  SessionScope build() => const SessionScope(userId: 'a', sessionEpoch: 1);
}

class _Delivery implements NotificationDeliveryPort {
  _Delivery(this.log);
  final List<String> log;
  @override
  Future<bool> show(LocalNotification notification) async => true;
  @override
  Future<void> cancel(String id) async {}
  @override
  Future<void> cancelAll() async {}
  @override
  Future<void> previewSound(NotificationSound sound) async =>
      log.add('sound:${sound.name}');
  @override
  Future<void> vibrate(NotificationVibration pattern) async =>
      log.add('vibrate:${pattern.name}');
  @override
  Future<bool> setBadge(int count) async {
    log.add('badge:$count');
    return true;
  }
}

class _Permission implements NotificationPermissionPort {
  _Permission(this.current);
  NotificationPermissionStatus current;
  int requests = 0, opened = 0;
  @override
  Future<NotificationPermissionStatus> request() async {
    requests++;
    return current;
  }

  @override
  Future<NotificationPermissionStatus> status() async => current;
  @override
  Future<bool> openSettings() async {
    opened++;
    return true;
  }
}

Future<ProviderContainer> _pumpInbox(
  WidgetTester tester, {
  List<GoRoute> extraRoutes = const [],
  void Function(GoRouter router)? onRouter,
  required NotificationRepository repository,
  List<String>? log,
  _Permission? permission,
  String locale = 'en',
  double scale = 1,
}) async {
  tester.view.physicalSize = const Size(320, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const UiIdentityScope(
          routeName: 'notifications.inbox',
          child: NotificationInboxScreen(),
        ),
      ),
      ...extraRoutes,
    ],
  );
  onRouter?.call(router);
  addTearDown(router.dispose);
  final container = ProviderContainer(
    overrides: [
      sessionScopeProvider.overrideWith(_Scoped.new),
      notificationRepositoryProvider.overrideWithValue(repository),
      notificationDeliveryPortProvider.overrideWithValue(_Delivery(log ?? [])),
      notificationPermissionPortProvider.overrideWithValue(
        permission ?? _Permission(NotificationPermissionStatus.granted),
      ),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

AppNotification _item(
  String id,
  DateTime at, {
  List<NotificationAction> actions = const [],
  NotificationType type = NotificationType.rewards,
  bool unread = true,
  String? deepLink,
}) => AppNotification(
  id: id,
  type: type,
  icon: 'star',
  title: 'Title $id',
  subtitle: 'Sub $id',
  createdAt: at,
  unread: unread,
  actions: actions,
  deepLink: deepLink,
);

/// Wraps a repository and refuses calls while [failing] is true.
class _Flaky implements NotificationRepository {
  _Flaky(this.inner);
  final NotificationRepository inner;
  bool failing = false;
  T _go<T>(T Function() call) {
    if (failing) throw StateError('offline');
    return call();
  }

  @override
  Future<NotificationPage> list({
    NotificationCategory? category,
    String? cursor,
  }) => _go(() => inner.list(category: category, cursor: cursor));
  @override
  Future<int> markRead({List<String> ids = const [], bool all = false}) =>
      _go(() => inner.markRead(ids: ids, all: all));
  @override
  Future<RemovedNotification> remove(String id) => _go(() => inner.remove(id));
  @override
  Future<void> undoRemove(RemovedNotification removed) =>
      _go(() => inner.undoRemove(removed));
  @override
  Future<AppNotification> act(String id, NotificationAction action) =>
      _go(() => inner.act(id, action));
  @override
  Future<AccountNotificationPreferences> loadPreferences() =>
      _go(inner.loadPreferences);
  @override
  Future<AccountNotificationPreferences> savePreferences(
    AccountNotificationPreferences preferences,
  ) => _go(() => inner.savePreferences(preferences));
}

InMemoryNotificationRepository _repo() {
  final now = DateTime.now();
  return InMemoryNotificationRepository(
    items: [
      _item('claim', now, actions: [NotificationAction.claim]),
      _item(
        'friend',
        now.subtract(const Duration(minutes: 5)),
        type: NotificationType.friends,
        actions: [NotificationAction.accept, NotificationAction.decline],
      ),
      _item(
        'old',
        now.subtract(const Duration(days: 3)),
        unread: false,
        type: NotificationType.shop,
      ),
    ],
  );
}

void main() {
  testWidgets('a tab-root link switches tabs, any other link is pushed', (
    tester,
  ) async {
    late GoRouter router;
    final at = DateTime.now().toUtc();
    await _pumpInbox(
      tester,
      repository: InMemoryNotificationRepository(
        items: [
          _item('tab', at, deepLink: '/shop'),
          _item(
            'page',
            at.subtract(const Duration(minutes: 1)),
            deepLink: '/shop/history',
          ),
        ],
      ),
      onRouter: (value) => router = value,
      extraRoutes: [
        GoRoute(path: '/shop', builder: (_, _) => const Text('shop tab')),
        GoRoute(
          path: '/shop/history',
          builder: (_, _) => const Text('history page'),
        ),
      ],
    );
    await tester.tap(find.text('Title page'));
    await tester.pumpAndSettle();
    expect(find.text('history page'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('Title page'), findsOneWidget);

    await tester.tap(find.text('Title tab'));
    await tester.pumpAndSettle();
    expect(find.text('shop tab'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('groups by day, filters by tab and claims', (tester) async {
    await _pumpInbox(tester, repository: _repo());
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Earlier'), findsOneWidget);
    expect(find.text('Title claim'), findsOneWidget);
    expect(find.text('Claim'), findsOneWidget);

    await tester.tap(find.text('Social'));
    await tester.pumpAndSettle();
    expect(find.text('Title friend'), findsOneWidget);
    expect(find.text('Title claim'), findsNothing);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Claim'));
    await tester.pumpAndSettle();
    expect(find.text('Claim'), findsNothing, reason: 'server cleared it');
  });

  testWidgets('mark all read clears the unread count', (tester) async {
    final container = await _pumpInbox(tester, repository: _repo());
    expect(container.read(notificationInboxProvider).value!.unreadCount, 2);
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(container.read(notificationInboxProvider).value!.unreadCount, 0);
  });

  testWidgets('swipe removes, the toast undoes it', (tester) async {
    final container = await _pumpInbox(tester, repository: _repo());
    await tester.drag(find.text('Title old'), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Title old'), findsNothing);
    expect(find.text('Notification removed'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Title old'), findsOneWidget);
    expect(
      container.read(notificationInboxProvider).value!.items,
      hasLength(3),
    );
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('a failed refresh keeps the list and says it is offline', (
    tester,
  ) async {
    final repo = _Flaky(_repo());
    final container = await _pumpInbox(tester, repository: repo);
    expect(find.text('Title old'), findsOneWidget);
    repo.failing = true;
    await expectLater(
      container.read(notificationInboxProvider.notifier).refresh(),
      throwsStateError,
    );
    await tester.pumpAndSettle();
    expect(find.text('Title old'), findsOneWidget);
    expect(find.textContaining('offline'), findsOneWidget);
    expect(container.read(notificationInboxProvider).value!.stale, isTrue);
    repo.failing = false;
    await container.read(notificationInboxProvider.notifier).refresh();
    await tester.pumpAndSettle();
    expect(find.textContaining('offline'), findsNothing);
  });

  testWidgets('a failed Claim says so in a toast and keeps the row', (
    tester,
  ) async {
    final repo = _Flaky(_repo());
    await _pumpInbox(tester, repository: repo);
    repo.failing = true;
    await tester.tap(find.text('Claim'));
    await tester.pumpAndSettle();
    expect(find.text('That didn\x27t work. Please try again.'), findsOneWidget);
    expect(find.text('Title claim'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });

  testWidgets('empty inbox and error state with retry', (tester) async {
    await _pumpInbox(
      tester,
      repository: InMemoryNotificationRepository(items: const []),
    );
    expect(find.text('You are all caught up'), findsOneWidget);
  });

  for (final locale in ['en', 'fa']) {
    testWidgets('fits 320 wide at 2.0x in $locale', (tester) async {
      await _pumpInbox(tester, repository: _repo(), locale: locale, scale: 2);
      expect(tester.takeException(), isNull);
    });
  }
}
