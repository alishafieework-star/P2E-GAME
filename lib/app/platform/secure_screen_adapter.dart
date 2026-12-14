import 'dart:async';

import 'package:flutter/services.dart';

import '../../shared/platform/secure_screen.dart';

// PLATFORM(PE-022): Android sets FLAG_SECURE; iOS covers the app-switcher
// snapshot. The web has no such control and the missing channel is ignored.
final class PlatformSecureScreen implements SecureScreenPort {
  static const _channel = MethodChannel('ir.mci.mygame.p2e/secure_screen');
  int _holders = 0;

  @override
  void acquire() {
    if (_holders++ == 0) unawaited(_set(true));
  }

  @override
  void release() {
    if (--_holders == 0) unawaited(_set(false));
  }

  Future<void> _set(bool secure) async {
    try {
      await _channel.invokeMethod<void>('set', secure);
    } on MissingPluginException {
      // No native side (web, tests).
    } on PlatformException {
      // Protection is best effort; the screen still works.
    }
  }
}
