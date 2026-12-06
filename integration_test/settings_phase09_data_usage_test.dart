import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/platform/device_data_usage_adapter.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Android app UID observes a real isolated network request', (
    tester,
  ) async {
    const usage = SystemDeviceDataUsage();
    final before = await usage.readUsage();
    expect(before, isNotNull);
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    addTearDown(() => client.close(force: true));
    final request = await client.getUrl(Uri.https('example.com', '/'));
    final response = await request.close().timeout(const Duration(seconds: 20));
    expect(response.statusCode, 200);
    var payloadBytes = 0;
    await for (final chunk in response) {
      payloadBytes += chunk.length;
    }
    expect(payloadBytes, greaterThan(0));
    var after = await usage.readUsage();
    for (
      var attempt = 0;
      attempt < 20 &&
          after!.receivedBytes + after.sentBytes <=
              before!.receivedBytes + before.sentBytes;
      attempt++
    ) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      after = await usage.readUsage();
    }
    expect(
      after!.receivedBytes + after.sentBytes,
      greaterThan(before!.receivedBytes + before.sentBytes),
    );
    debugPrint(
      'DATA_USAGE_UID_VERIFIED before=$before after=$after payloadBytes=$payloadBytes',
    );
  });
}
