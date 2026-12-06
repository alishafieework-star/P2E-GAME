import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/device_data_usage_adapter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(
    () =>
        messenger.setMockMethodCallHandler(SystemDeviceDataUsage.channel, null),
  );

  test('native UID snapshot preserves zero and 64-bit counters', () async {
    for (final bytes in [0, 1099511627776]) {
      messenger.setMockMethodCallHandler(SystemDeviceDataUsage.channel, (
        call,
      ) async {
        expect(call.method, 'readUsage');
        expect(call.arguments, isNull);
        return {'receivedBytes': bytes, 'sentBytes': 123};
      });
      expect(await const SystemDeviceDataUsage().readUsage(), (
        receivedBytes: bytes,
        sentBytes: 123,
      ));
    }
  });

  test('unavailable and malformed native replies remain unknown', () async {
    for (final value in [
      null,
      {},
      {'receivedBytes': -1, 'sentBytes': 0},
      {'receivedBytes': 0, 'sentBytes': .5},
    ]) {
      messenger.setMockMethodCallHandler(
        SystemDeviceDataUsage.channel,
        (_) async => value,
      );
      expect(await const SystemDeviceDataUsage().readUsage(), isNull);
    }
    messenger.setMockMethodCallHandler(
      SystemDeviceDataUsage.channel,
      (_) async => throw PlatformException(code: 'unsupported'),
    );
    expect(await const SystemDeviceDataUsage().readUsage(), isNull);
    messenger.setMockMethodCallHandler(SystemDeviceDataUsage.channel, null);
    expect(await const SystemDeviceDataUsage().readUsage(), isNull);
  });
}
