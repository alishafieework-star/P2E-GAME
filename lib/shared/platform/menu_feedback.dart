import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../preferences/device_audio_preferences.dart';

abstract interface class MenuFeedbackPort {
  Future<bool> play(double gain);
}

final menuFeedbackPortProvider = Provider<MenuFeedbackPort?>((_) => null);
final menuFeedbackProvider = Provider<MenuFeedback>(MenuFeedback.new);

/// D-263: optional app-only feedback; never blocks the activated control.
final class MenuFeedback {
  MenuFeedback(this.ref);
  final Ref ref;
  final _clock = Stopwatch()..start();
  int _last = -50;

  Future<bool> activate() async {
    if (!ref.mounted) return false;
    final levels = ref.read(deviceAudioLevelsProvider).value;
    final port = ref.read(menuFeedbackPortProvider);
    if (levels == null || port == null) return false;
    final gain = levels[AudioVolume.master] * levels[AudioVolume.menu] / 10000;
    if (gain == 0 || _clock.elapsedMilliseconds - _last < 50) return false;
    _last = _clock.elapsedMilliseconds;
    try {
      return await port.play(gain);
    } catch (_) {
      return false;
    }
  }
}
