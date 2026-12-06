/// Device-local MyGame UID traffic across networks since the device booted.
/// This snapshot includes every account and is independent of removable cache.
typedef DeviceDataUsage = ({int receivedBytes, int sentBytes});

abstract interface class DeviceDataUsagePort {
  Future<DeviceDataUsage?> readUsage();
}
