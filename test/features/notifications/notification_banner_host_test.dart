import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/notifications/notifications.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

AppNotification _item(String id) => AppNotification(
  id: id,
  type: NotificationType.rewards,
  icon: 'star',
  title: 'Title $id',
  subtitle: 'Sub $id',
  createdAt: DateTime.now(),
  deepLink: '/missions',
);

Future<ProviderContainer> _pump(
  WidgetTester tester,
  List<AppNotification> opened, {
  String locale = 'en',
  double scale = 1,
}) async {
  tester.view.physicalSize = const Size(320, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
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
          child: NotificationBannerHost(onOpen: opened.add, child: child!),
        ),
        home: const Scaffold(body: Text('page')),
      ),
    ),
  );
  return container;
}

void main() {
  testWidgets('shows the first queued item, then the next after dismiss', (
    tester,
  ) async {
    final opened = <AppNotification>[];
    final container = await _pump(tester, opened);
    expect(find.text('Title a'), findsNothing);
    container.read(notificationBannerQueueProvider.notifier)
      ..add(_item('a'))
      ..add(_item('b'));
    await tester.pumpAndSettle();
    expect(find.text('Title a'), findsOneWidget);
    expect(find.text('Title b'), findsNothing);
    container.read(notificationBannerQueueProvider.notifier).dismiss('a');
    await tester.pumpAndSettle();
    expect(find.text('Title b'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('Title b'), findsNothing);
  });

  testWidgets('tapping opens the item and removes the banner', (tester) async {
    final opened = <AppNotification>[];
    final container = await _pump(tester, opened);
    container.read(notificationBannerQueueProvider.notifier).add(_item('a'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();
    expect(opened.single.id, 'a');
    expect(container.read(notificationBannerQueueProvider), isEmpty);
  });

  testWidgets('swiping up puts the banner away', (tester) async {
    final opened = <AppNotification>[];
    final container = await _pump(tester, opened);
    container.read(notificationBannerQueueProvider.notifier).add(_item('a'));
    await tester.pumpAndSettle();
    await tester.fling(find.text('Title a'), const Offset(0, -200), 800);
    await tester.pumpAndSettle();
    expect(find.text('Title a'), findsNothing);
    expect(container.read(notificationBannerQueueProvider), isEmpty);
    expect(opened, isEmpty);
  });

  testWidgets('a duplicate id is queued once', (tester) async {
    final container = await _pump(tester, []);
    final queue = container.read(notificationBannerQueueProvider.notifier)
      ..add(_item('a'))
      ..add(_item('a'));
    expect(queue.state, hasLength(1));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 6));
  });

  for (final locale in ['en', 'fa']) {
    testWidgets('fits 320 wide at 2.0x in $locale', (tester) async {
      final container = await _pump(tester, [], locale: locale, scale: 2);
      container.read(notificationBannerQueueProvider.notifier).add(_item('a'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 6));
    });
  }
}
