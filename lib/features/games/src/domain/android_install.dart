import 'game_details.dart';

/// Why an Android package must not be committed (D-160).
enum AndroidInstallFault {
  permission,
  minSdk,
  abi,
  space,
  downgrade,
  network,
  hash,
  signature,
  packageName,
  cancelled,
  unknown,
}

final class AndroidInstallException implements Exception {
  const AndroidInstallException(this.fault);
  final AndroidInstallFault fault;
}

/// Device facts the installer reads before a download starts.
final class AndroidDeviceFacts {
  const AndroidDeviceFacts({
    required this.sdk,
    required this.abis,
    required this.freeBytes,
    required this.canInstallPackages,
    required this.installedVersionCode,
  });

  final int sdk, freeBytes;
  final List<String> abis;
  final bool canInstallPackages;
  final int? installedVersionCode;
}

/// Returns a fault that blocks the download. Null means the release may proceed.
AndroidInstallFault? androidInstallFault({
  required AndroidRelease release,
  required AndroidDeviceFacts device,
}) {
  if (!device.canInstallPackages) return AndroidInstallFault.permission;
  if (release.minSdk > device.sdk) return AndroidInstallFault.minSdk;
  if (release.supportedAbis.isNotEmpty &&
      !release.supportedAbis.any(device.abis.contains)) {
    return AndroidInstallFault.abi;
  }
  if (device.freeBytes >= 0 && device.freeBytes < release.fileSize) {
    return AndroidInstallFault.space;
  }
  final installed = device.installedVersionCode;
  if (installed != null && installed > release.versionCode) {
    return AndroidInstallFault.downgrade;
  }
  return null;
}

/// True when the installed package should be replaced by [release].
bool androidUpdateAvailable({
  required AndroidRelease release,
  required int? installedVersionCode,
}) =>
    installedVersionCode != null && installedVersionCode < release.versionCode;
