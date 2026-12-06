import 'package:flutter/services.dart';

import '../../shared/platform/device_storage.dart';

// PLATFORM(PE-019): native adapters measure each OS's app storage volume.
final class SystemDeviceStorage implements DeviceStoragePort {
  const SystemDeviceStorage();

  static const channel = MethodChannel('ir.mci.mygame.p2e/device_storage');

  @override
  Future<DeviceStorageUsage?> readUsage() async {
    try {
      final result = await channel.invokeMethod<Object?>('readUsage');
      if (result
          case {'appBytes': final int app, 'volumeBytes': final int total}
          when app >= 0 && total > 0 && app <= total) {
        return (appBytes: app, volumeBytes: total);
      }
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
    return null;
  }
}
