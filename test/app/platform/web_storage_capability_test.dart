import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
// These are locked transitive implementations of the product's declared plugin.
// The probe verifies their actual dispatch instead of inventing a native result.
// ignore: depend_on_referenced_packages
import 'package:flutter_inappwebview_android/flutter_inappwebview_android.dart'
    as android;
// ignore: depend_on_referenced_packages
import 'package:flutter_inappwebview_ios/flutter_inappwebview_ios.dart' as ios;
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(
    'com.pichillilorenzo/flutter_inappwebview_webstoragemanager',
  );
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];
  setUp(() {
    calls.clear();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return true;
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test(
    'installed Android storage implementation dispatches deleteAllData',
    () async {
      final storage = android.AndroidWebStorageManager(
        const PlatformWebStorageManagerCreationParams(),
      );
      addTearDown(storage.dispose);
      await storage.deleteAllData();
      expect(calls.single.method, 'deleteAllData');
      expect(
        () => storage.removeDataModifiedSince(
          dataTypes: WebsiteDataType.ALL,
          date: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
        ),
        throwsUnimplementedError,
      );
    },
  );

  test(
    'installed iOS implementation requires typed removeDataModifiedSince',
    () async {
      final storage = ios.IOSWebStorageManager(
        const PlatformWebStorageManagerCreationParams(),
      );
      addTearDown(storage.dispose);
      expect(storage.deleteAllData, throwsUnimplementedError);
      expect(calls, isEmpty);
      await storage.removeDataModifiedSince(
        dataTypes: WebsiteDataType.ALL,
        date: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      );
      expect(calls.single.method, 'removeDataModifiedSince');
      final arguments = calls.single.arguments as Map;
      expect(arguments['timestamp'], 0);
      expect(
        arguments['dataTypes'],
        containsAll([
          'WKWebsiteDataTypeLocalStorage',
          'WKWebsiteDataTypeSessionStorage',
          'WKWebsiteDataTypeCookies',
          'WKWebsiteDataTypeIndexedDBDatabases',
        ]),
      );
    },
  );
}
