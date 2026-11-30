import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/webview_data_cleanup.dart';

final class _Calls {
  final steps = <String>[];
  String? failAt;
  Completer<void>? held;
  void reset() {
    steps.clear();
    failAt = null;
    held = null;
  }

  Future<void> call(String step) async {
    steps.add(step);
    if (failAt == step) throw StateError('Controlled native cleanup failure');
    if (step == 'cookies') await held?.future;
  }
}

final class _Cookies extends PlatformCookieManager {
  _Cookies(this.calls)
    : super.implementation(const PlatformCookieManagerCreationParams());
  final _Calls calls;
  @override
  Future<bool> deleteAllCookies() async {
    await calls.call('cookies');
    return false; // Empty cookie store is still a completed native operation.
  }
}

final class _Storage extends PlatformWebStorageManager {
  _Storage(this.calls)
    : super.implementation(const PlatformWebStorageManagerCreationParams());
  final _Calls calls;
  @override
  Future<void> deleteAllData() => calls.call('android-storage');
  @override
  Future<void> removeDataModifiedSince({
    required Set<WebsiteDataType> dataTypes,
    required DateTime date,
  }) async {
    expect(dataTypes, WebsiteDataType.ALL);
    expect(date.millisecondsSinceEpoch, 0);
    await calls.call('ios-storage');
  }
}

final class _Controller extends PlatformInAppWebViewController {
  _Controller(this.calls)
    : super.implementation(
        const PlatformInAppWebViewControllerCreationParams(id: 'cleanup-test'),
      );
  final _Calls calls;
  @override
  Future<void> clearAllCache({bool includeDiskFiles = true}) async {
    expect(includeDiskFiles, isTrue);
    await calls.call('cache');
  }
}

final class _Platform extends InAppWebViewPlatform {
  _Platform(this.calls);
  final _Calls calls;
  @override
  PlatformCookieManager createPlatformCookieManager(
    PlatformCookieManagerCreationParams params,
  ) => _Cookies(calls);
  @override
  PlatformWebStorageManager createPlatformWebStorageManager(
    PlatformWebStorageManagerCreationParams params,
  ) => _Storage(calls);
  @override
  PlatformInAppWebViewController createPlatformInAppWebViewControllerStatic() =>
      _Controller(calls);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = _Calls();
  InAppWebViewPlatform.instance = _Platform(calls);
  const cleanup = NativeWebViewDataCleanup();
  setUp(calls.reset);
  tearDown(() => debugDefaultTargetPlatformOverride = null);
  for (final target in [TargetPlatform.android, TargetPlatform.iOS]) {
    final storage = target == TargetPlatform.android
        ? 'android-storage'
        : 'ios-storage';
    test('$target awaits cookies then storage and disk cache', () async {
      debugDefaultTargetPlatformOverride = target;
      calls.held = Completer<void>();
      final pending = cleanup.clear();
      await Future<void>.delayed(Duration.zero);
      expect(calls.steps, ['cookies']);
      calls.held!.complete();
      await pending;
      expect(calls.steps, ['cookies', storage, 'cache']);
    });
    for (final failing in ['cookies', storage, 'cache']) {
      test('$target propagates $failing failure and permits Retry', () async {
        debugDefaultTargetPlatformOverride = target;
        calls.failAt = failing;
        await expectLater(cleanup.clear(), throwsStateError);
        expect(calls.steps.last, failing);
        calls.reset();
        await cleanup.clear();
        expect(calls.steps, ['cookies', storage, 'cache']);
      });
    }
  }
  test(
    'unsupported host does not fake cleanup or invoke native deletion',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      await expectLater(cleanup.clear(), throwsStateError);
      expect(calls.steps, isEmpty);
    },
  );
}
