import 'dart:async';

import 'android_install.dart';
import 'game_details.dart';

typedef GameDownloadStorage = ({int totalBytes, int availableBytes});

abstract interface class GameDownloadStorageReader {
  Future<GameDownloadStorage?> downloadStorage();
}

abstract interface class AndroidControlledDownloader {
  Future<String> downloadControlled(
    AndroidRelease release,
    AndroidDownloadControl control,
  );

  Future<void> discardDownload(String path);
}

/// Control stays scoped to one transfer and never applies to PackageInstaller.
final class AndroidDownloadControl {
  Completer<void>? _paused;
  void Function()? _abort;
  void Function(int)? onProgress;
  int? _reportedPercent;
  bool _cancelled = false;

  bool get isPaused => _paused != null;
  bool get isCancelled => _cancelled;

  void pause() {
    if (!_cancelled) _paused ??= Completer<void>();
  }

  void resume() {
    final paused = _paused;
    _paused = null;
    paused?.complete();
  }

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    resume();
    _abort?.call();
  }

  void setAbortHandler(void Function()? abort) {
    _abort = abort;
    if (_cancelled) abort?.call();
  }

  /// Reports at most once per percentage point, including a reset on retry.
  void reportBytes(int receivedBytes, int totalBytes) {
    if (_cancelled || totalBytes <= 0) return;
    final percent = (receivedBytes * 100 ~/ totalBytes).clamp(0, 100);
    if (percent == _reportedPercent) return;
    _reportedPercent = percent;
    onProgress?.call(percent);
  }

  Future<void> waitUntilRunning() async {
    while (_paused != null) {
      await _paused!.future;
    }
    if (_cancelled) {
      throw const AndroidInstallException(AndroidInstallFault.cancelled);
    }
  }
}

/// What the device already has for one package name.
final class InstalledAndroidPackage {
  const InstalledAndroidPackage({required this.versionCode});
  final int versionCode;
}

/// Android package install behind the system confirmation (D-160, PE-006).
///
/// Implementations that are not Android report [isAvailable] false. Callers
/// then keep the existing external link.
abstract interface class AndroidGameInstaller {
  Future<bool> isAvailable();

  Future<AndroidDeviceFacts> deviceFacts(String packageName);

  Future<void> openInstallPermissionSettings();

  /// Posts one notification that opens the system install-source setting.
  /// Shown only while that permission is missing (D-160).
  Future<void> requestInstallPermission({
    required String title,
    required String body,
  });

  /// Downloads the APK. A failure throws [AndroidInstallException].
  /// The returned path is a local file whose SHA-256 matches [release].
  Future<String> download(AndroidRelease release);

  /// Reads the archive before commit. A mismatch throws that fault.
  Future<void> verifyArchive(String path, AndroidRelease release);

  /// Commits a session. The system dialog may appear. Cancellation throws
  /// [AndroidInstallFault.cancelled].
  Future<void> commit(String path, AndroidRelease release);

  Future<InstalledAndroidPackage?> installed(String packageName);

  Future<void> launch(String packageName);
}
