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

Future<ProviderContainer> _pump(
  WidgetTester tester, {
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
          routeName: 'notifications.settings',
          child: NotificationSettingsScreen(),
        ),
      ),
    ],
  );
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

void main() {
  testWidgets('master switch off hides every option below it', (tester) async {
    final container = await _pump(
      tester,
      repository: InMemoryNotificationRepository(items: const []),
    );
    final prefs = container.read(
      accountNotificationPreferencesProvider.notifier,
    );
    await prefs.apply((value) => value.copyWith(enabled: false));
    await tester.pumpAndSettle();
    expect(find.text('Notifications are off'), findsOneWidget);
    for (final label in [
      'Notify me about',
      'Missions & quests',
      'Wallet & security',
      'Notification sound',
      'Vibration',
      'Quiet hours',
    ]) {
      expect(find.text(label), findsNothing, reason: label);
    }
    await prefs.apply((value) => value.copyWith(enabled: true));
    await tester.pumpAndSettle();
    expect(find.text('Missions & quests'), findsOneWidget);
  });

  testWidgets('renders every Figma group and saves a muted type', (
    tester,
  ) async {
    final repository = InMemoryNotificationRepository(items: const []);
    final container = await _pump(tester, repository: repository);
    expect(find.text('Notification settings'), findsOneWidget);
    expect(find.text('Notifications are on'), findsOneWidget);
    expect(find.text('Allowed in phone settings'), findsOneWidget);
    for (final label in [
      'Missions & quests',
      'Wallet & security',
      'Always on',
      'Notification sound',
      'Vibration',
    ]) {
      await tester.scrollUntilVisible(
        find.text(label),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(label), findsOneWidget);
    }
    await container
        .read(accountNotificationPreferencesProvider.notifier)
        .apply((value) => value.copyWith(mutedTypes: {NotificationType.shop}));
    expect((await repository.loadPreferences()).mutedTypes, {
      NotificationType.shop,
    });
  });

  testWidgets('sound sheet previews on choose and applies only on Save', (
    tester,
  ) async {
    final log = <String>[];
    final container = await _pump(
      tester,
      repository: InMemoryNotificationRepository(items: const []),
      log: log,
    );
    Future<void> openSound() async {
      await tester.scrollUntilVisible(
        find.text('Notification sound'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Notification sound'));
      await tester.pumpAndSettle();
    }

    await openSound();
    await tester.tap(find.text('Coin drop'));
    await tester.pump();
    expect(log, ['sound:coinDrop']);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(
      container.read(deviceNotificationSettingsProvider).value!.sound,
      NotificationSound.chime,
    );

    await openSound();
    await tester.tap(find.text('Level up'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      container.read(deviceNotificationSettingsProvider).value!.sound,
      NotificationSound.levelUp,
    );
    expect(find.text('Level up'), findsOneWidget);
  });

  testWidgets('quiet hours Save enables the window and persists days', (
    tester,
  ) async {
    final repository = InMemoryNotificationRepository(items: const []);
    final container = await _pump(tester, repository: repository);
    await tester.scrollUntilVisible(
      find.text('Pause all notifications'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Pause all notifications'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('For 1 hour'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final paused = (await repository.loadPreferences()).pausedUntil;
    expect(paused, isNotNull);
    expect(paused!.isAfter(DateTime.now().toUtc()), isTrue);
    expect(
      container.read(accountNotificationPreferencesProvider).value!.pausedUntil,
      paused,
    );

    await tester.tap(find.text('Quiet hours').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final quiet = (await repository.loadPreferences()).quietHours;
    expect(quiet.enabled, isTrue);
    expect(quiet.days, {0, 1, 2, 3, 4, 5, 6});
  });

  testWidgets('a failed save rolls the account preferences back', (
    tester,
  ) async {
    final repository = _Failing();
    final container = await _pump(tester, repository: repository);
    final before = container.read(accountNotificationPreferencesProvider).value;
    await expectLater(
      container
          .read(accountNotificationPreferencesProvider.notifier)
          .apply((value) => value.copyWith(push: !value.push)),
      throwsStateError,
    );
    expect(
      container.read(accountNotificationPreferencesProvider).value,
      before,
    );
  });

  testWidgets('Persian and 2.0x text do not overflow at 320 wide', (
    tester,
  ) async {
    await _pump(
      tester,
      repository: InMemoryNotificationRepository(items: const []),
      locale: 'fa',
      scale: 2,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('تنظیمات اعلان‌ها'), findsOneWidget);
  });

  testWidgets('blocked phone permission offers phone settings', (tester) async {
    final permission = _Permission(NotificationPermissionStatus.denied);
    await _pump(
      tester,
      repository: InMemoryNotificationRepository(items: const []),
      permission: permission,
    );
    final blocked = find.text('Blocked in phone settings. Tap to open them.');
    expect(blocked, findsOneWidget);
    await tester.tap(blocked);
    await tester.pump();
    expect(permission.opened, 1);
  });
}

class _Failing implements NotificationRepository {
  final _inner = InMemoryNotificationRepository(items: const []);
  @override
  Future<NotificationPage> list({
    NotificationCategory? category,
    String? cursor,
  }) => _inner.list(category: category, cursor: cursor);
  @override
  Future<int> markRead({List<String> ids = const [], bool all = false}) =>
      _inner.markRead(ids: ids, all: all);
  @override
  Future<RemovedNotification> remove(String id) => _inner.remove(id);
  @override
  Future<void> undoRemove(RemovedNotification removed) =>
      _inner.undoRemove(removed);
  @override
  Future<AppNotification> act(String id, NotificationAction action) =>
      _inner.act(id, action);
  @override
  Future<AccountNotificationPreferences> loadPreferences() =>
      _inner.loadPreferences();
  @override
  Future<AccountNotificationPreferences> savePreferences(
    AccountNotificationPreferences preferences,
  ) => throw StateError('server_refused');
}
