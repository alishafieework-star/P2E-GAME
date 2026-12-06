import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/device_storage_adapter.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;
  const adapter = SystemDeviceStorage();

  tearDown(() {
    messenger.setMockMethodCallHandler(SystemDeviceStorage.channel, null);
  });

  test(
    'reads 64-bit local values for the application package and its volume',
    () async {
      messenger.setMockMethodCallHandler(SystemDeviceStorage.channel, (
        call,
      ) async {
        expect(call.method, 'readUsage');
        expect(call.arguments, isNull);
        return {'appBytes': 600000000, 'volumeBytes': 256000000000};
      });
      expect(await adapter.readUsage(), (
        appBytes: 600000000,
        volumeBytes: 256000000000,
      ));
    },
  );

  test(
    'missing, malformed and inconsistent results have no measurement',
    () async {
      for (final result in [
        null,
        const <String, Object>{},
        {'appBytes': 1.0, 'volumeBytes': 10},
        {'appBytes': -1, 'volumeBytes': 10},
        {'appBytes': 0, 'volumeBytes': 0},
        {'appBytes': 11, 'volumeBytes': 10},
      ]) {
        messenger.setMockMethodCallHandler(
          SystemDeviceStorage.channel,
          (_) async => result,
        );
        expect(await adapter.readUsage(), isNull, reason: '$result');
      }
    },
  );

  test('missing plugin and platform error both have no measurement', () async {
    expect(await adapter.readUsage(), isNull);
    messenger.setMockMethodCallHandler(SystemDeviceStorage.channel, (_) async {
      throw PlatformException(code: 'volume_unavailable');
    });
    expect(await adapter.readUsage(), isNull);
  });
}
