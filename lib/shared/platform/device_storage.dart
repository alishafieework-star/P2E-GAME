/// The installed app's footprint on the measured storage volume.
/// This value is for local display and carries no cache ownership information.
typedef DeviceStorageUsage = ({int appBytes, int volumeBytes});

abstract interface class DeviceStoragePort {
  Future<DeviceStorageUsage?> readUsage();
}
