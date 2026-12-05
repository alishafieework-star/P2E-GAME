import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../preferences/device_haptic_preferences.dart';

enum HapticEvent { activation, textEdit, game }

abstract interface class AppHapticPort {
  Future<void> impact(HapticStrength strength);
}

final appHapticPortProvider = Provider<AppHapticPort?>((_) => null);
final appHapticsProvider = Provider<AppHaptics>(AppHaptics.new);

/// Local interaction preferences determine which requests reach the OS.
final class AppHaptics {
  AppHaptics(this.ref);
  final Ref ref;
  final _clock = Stopwatch()..start();
  int _lastGameImpact = -50;

  Future<void> emit(HapticEvent event) async {
    if (!ref.mounted) return;
    final settings = ref.read(deviceHapticSettingsProvider).value;
    final port = ref.read(appHapticPortProvider);
    if (settings == null ||
        port == null ||
        !settings.vibration ||
        (event == HapticEvent.game && !settings.game) ||
        (event == HapticEvent.textEdit && !settings.keyboard)) {
      return;
    }
    if (event == HapticEvent.game) {
      // D-260: bound an active game's impact requests to 20 per second.
      final now = _clock.elapsedMilliseconds;
      if (now - _lastGameImpact < 50) return;
      _lastGameImpact = now;
    }
    try {
      await port.impact(settings.strength);
    } catch (_) {
      // Physical feedback failure must allow the current interaction to finish.
    }
  }
}
