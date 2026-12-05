import 'package:flutter/services.dart';

import '../../shared/platform/app_haptics.dart';
import '../../shared/preferences/device_haptic_preferences.dart';

final class SystemAppHapticPort implements AppHapticPort {
  const SystemAppHapticPort();

  // PLATFORM(PE-011): the OS supplies the native impact for the selected strength.
  @override
  Future<void> impact(HapticStrength strength) => switch (strength) {
    HapticStrength.low => HapticFeedback.lightImpact(),
    HapticStrength.medium => HapticFeedback.mediumImpact(),
    HapticStrength.high => HapticFeedback.heavyImpact(),
  };
}
