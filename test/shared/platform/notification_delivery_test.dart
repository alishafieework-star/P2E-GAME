import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/notification_delivery_adapter.dart';
import 'package:mygame_p2e/shared/platform/app_activity.dart';
import 'package:mygame_p2e/shared/platform/notification_delivery.dart';
import 'package:mygame_p2e/shared/preferences/device_notification_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('ir.mci.mygame.p2e/notification_delivery');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return call.method == 'show' || call.method == 'setBadge'
              ? true
              : null;
        });
  });
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null),
  );

  test('vibration timings are one shared table', () {
    expect(notificationVibrationTimings(NotificationVibration.off), isEmpty);
    expect(notificationVibrationTimings(NotificationVibration.short), [0, 60]);
    expect(notificationVibrationTimings(NotificationVibration.long), [0, 450]);
    final heartbeat = notificationVibrationTimings(
      NotificationVibration.heartbeat,
    );
    expect(heartbeat.length.isEven, isTrue);
    expect(heartbeat.first, 0);
  });

  test('adapter sends timings; Off and None never reach native', () async {
    const port = SystemNotificationDeliveryPort();
    await port.vibrate(NotificationVibration.off);
    await port.previewSound(NotificationSound.none);
    expect(calls, isEmpty);
    await port.vibrate(NotificationVibration.long);
    await port.previewSound(NotificationSound.levelUp);
    expect(calls[0].method, 'vibrate');
    expect((calls[0].arguments as Map)['timings'], [0, 450]);
    expect(calls[1].method, 'previewSound');
    expect((calls[1].arguments as Map)['sound'], 'levelUp');
  });

  test('show forwards the full notification and returns the result', () async {
    const port = SystemNotificationDeliveryPort();
    final shown = await port.show(
      const LocalNotification(
        id: 'n1',
        title: 'Hi',
        body: 'Body',
        sound: NotificationSound.coinDrop,
        vibration: NotificationVibration.heartbeat,
        payload: '/home',
      ),
    );
    expect(shown, isTrue);
    final args = calls.single.arguments as Map;
    expect(args['id'], 'n1');
    expect(args['sound'], 'coinDrop');
    expect(args['vibration'], 'heartbeat');
    expect(args['payload'], '/home');
    expect(args['timings'], isNotEmpty);
    expect(await port.setBadge(3), isTrue);
  });

  test('the default port is unavailable and harmless', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final port = container.read(notificationDeliveryPortProvider);
    expect(
      await port.show(const LocalNotification(id: 'a', title: 'b')),
      isFalse,
    );
    expect(await port.setBadge(1), isFalse);
  });

  test('foreground and playing providers follow their sources', () {
    final binding = TestWidgetsFlutterBinding.instance;
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(appForegroundProvider), isTrue);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(container.read(appForegroundProvider), isFalse);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(container.read(appForegroundProvider), isTrue);
    expect(container.read(gamePlayingProvider), isFalse);
    container.read(gamePlayingProvider.notifier).set(true);
    expect(container.read(gamePlayingProvider), isTrue);
  });

  test('the tap port takes the native launch payload once', () async {
    const port = SystemNotificationDeliveryPort();
    await port.takeLaunchPayload();
    expect(calls.last.method, 'takeLaunchPayload');
  });
}
