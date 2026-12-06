import 'package:flutter/services.dart';

import '../../shared/platform/device_data_usage.dart';

// PLATFORM(PE-020): Android reads its own UID. Other configured hosts may have
// no matching aggregate counter and retain the shared unavailable state.
final class SystemDeviceDataUsage implements DeviceDataUsagePort {
  const SystemDeviceDataUsage();
  static const channel = MethodChannel('ir.mci.mygame.p2e/device_data_usage');

  @override
  Future<DeviceDataUsage?> readUsage() async {
    try {
      final result = await channel.invokeMethod<Object?>('readUsage');
      if (result
          case {
            'receivedBytes': final int received,
            'sentBytes': final int sent,
          }
          when received >= 0 && sent >= 0) {
        return (receivedBytes: received, sentBytes: sent);
      }
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
    return null;
  }
}
