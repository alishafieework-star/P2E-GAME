import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

// PLATFORM(PE-013): require reliable installation before any game audio starts.
Future<bool> supportsGameAudioDocumentStart() async {
  if (defaultTargetPlatform == TargetPlatform.android) {
    return WebViewFeature.isFeatureSupported(
      WebViewFeature.DOCUMENT_START_SCRIPT,
    );
  }
  return defaultTargetPlatform == TargetPlatform.iOS;
}
