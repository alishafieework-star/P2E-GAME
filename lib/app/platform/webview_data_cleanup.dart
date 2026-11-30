import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class WebViewDataCleanup {
  Future<void> clear();
}

/// Native WebView data only. JSON authentication cookies and pending financial
/// records live elsewhere and must not be deleted by this operation.
final class NativeWebViewDataCleanup implements WebViewDataCleanup {
  const NativeWebViewDataCleanup();

  @override
  Future<void> clear() async {
    // PLATFORM(PE-008): native storage APIs differ; cleanup behavior is shared.
    final target = defaultTargetPlatform;
    if (target != TargetPlatform.android && target != TargetPlatform.iOS) {
      throw StateError('Native WebView cleanup is unavailable on this host');
    }
    // false means no cookies were removed, not a failed platform invocation.
    await CookieManager.instance().deleteAllCookies();
    final storage = WebStorageManager();
    if (target == TargetPlatform.android) {
      await storage.deleteAllData();
    } else {
      await storage.removeDataModifiedSince(
        dataTypes: WebsiteDataType.ALL,
        date: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      );
    }
    await InAppWebViewController.clearAllCache(includeDiskFiles: true);
  }
}

final webViewDataCleanupProvider = Provider<WebViewDataCleanup>(
  (_) => const NativeWebViewDataCleanup(),
);
