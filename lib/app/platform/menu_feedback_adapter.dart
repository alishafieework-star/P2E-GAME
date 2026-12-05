import 'package:flutter/services.dart';

import '../../shared/platform/menu_feedback.dart';

final class SystemMenuFeedbackPort implements MenuFeedbackPort {
  static const _channel = MethodChannel('ir.mci.mygame.p2e/menu_feedback');
  Future<void>? _preparing;

  Future<void> _prepare() async {
    final bytes = await rootBundle.load('assets/audio/menu_click.wav');
    await _channel.invokeMethod<void>(
      'prepare',
      bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
    );
  }

  @override
  Future<bool> play(double gain) async {
    if (!gain.isFinite || gain <= 0 || gain > 1) return false;
    // PLATFORM(PE-012): identical bundled PCM, app-local native gain on both OSes.
    try {
      await (_preparing ??= _prepare());
      return await _channel.invokeMethod<bool>('play', {'gain': gain}) ?? false;
    } catch (_) {
      _preparing = null;
      rethrow;
    }
  }
}
