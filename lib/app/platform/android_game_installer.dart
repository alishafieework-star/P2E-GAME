import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:mygame_p2e/features/games/games.dart';

import 'account_download_cache.dart';

/// PLATFORM(PE-006): Android PackageInstaller. iOS has no handler, so
/// [isAvailable] stays false and the external link remains.
final class PlatformAndroidGameInstaller
    implements
        AndroidGameInstaller,
        AndroidControlledDownloader,
        GameDownloadStorageReader {
  const PlatformAndroidGameInstaller({this.downloadCache, this.beforeLaunch});
  final AccountDownloadCache? downloadCache;

  /// Runs while MyGame is still in the foreground, before a game opens.
  final Future<void> Function(String packageName)? beforeLaunch;

  static const _channel = MethodChannel(
    'ir.mci.mygame.p2e/android_game_install',
  );

  @override
  Future<GameDownloadStorage?> downloadStorage() async {
    if (!await isAvailable()) return null;
    final data = await _channel.invokeMapMethod<String, int>('downloadStorage');
    final total = data?['totalBytes'];
    final available = data?['availableBytes'];
    if (total == null ||
        total <= 0 ||
        available == null ||
        available < 0 ||
        available > total) {
      return null;
    }
    return (totalBytes: total, availableBytes: available);
  }

  @override
  Future<bool> isAvailable() async {
    try {
      return await _channel.invokeMethod<bool>('available') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<AndroidDeviceFacts> deviceFacts(String packageName) async {
    final raw = await _channel.invokeMapMethod<String, Object?>('deviceFacts', {
      'packageName': packageName,
    });
    if (raw == null) {
      throw const AndroidInstallException(AndroidInstallFault.unknown);
    }
    final abis = raw['abis'];
    final installed = raw['installedVersionCode'];
    return AndroidDeviceFacts(
      sdk: raw['sdk'] as int? ?? 0,
      abis: [for (final abi in abis is List ? abis : const []) '$abi'],
      freeBytes: raw['freeBytes'] as int? ?? -1,
      canInstallPackages: raw['canInstallPackages'] == true,
      installedVersionCode: installed is int ? installed : null,
    );
  }

  @override
  Future<void> openInstallPermissionSettings() =>
      _channel.invokeMethod<void>('openInstallPermissionSettings');

  @override
  Future<void> requestInstallPermission({
    required String title,
    required String body,
  }) => _channel.invokeMethod<void>('requestInstallPermission', {
    'title': title,
    'body': body,
  });

  @override
  Future<String> download(AndroidRelease release) =>
      downloadControlled(release, AndroidDownloadControl());

  @override
  Future<String> downloadControlled(
    AndroidRelease release,
    AndroidDownloadControl control,
  ) async {
    final owner = downloadCache;
    if (owner == null) {
      throw const AndroidInstallException(AndroidInstallFault.cancelled);
    }
    Object? last;
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        await control.waitUntilRunning();
        control.reportBytes(0, release.fileSize);
        return await _save(release, control, owner);
      } on AndroidInstallException {
        rethrow;
      } catch (error) {
        last = error;
      }
    }
    if (control.isCancelled) {
      throw const AndroidInstallException(AndroidInstallFault.cancelled);
    }
    throw AndroidInstallException(
      last is SocketException || last is HttpException
          ? AndroidInstallFault.network
          : AndroidInstallFault.unknown,
    );
  }

  Future<String> _save(
    AndroidRelease release,
    AndroidDownloadControl control,
    AccountDownloadCache owner,
  ) async {
    final client = HttpClient();
    control.setAbortHandler(() => client.close(force: true));
    File? file;
    var retained = false;
    try {
      final request = await client.getUrl(release.downloadUrl);
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        throw const AndroidInstallException(AndroidInstallFault.network);
      }
      file = await owner.createArchive();
      final digestSink = _DigestSink();
      final input = sha256.startChunkedConversion(digestSink);
      final output = file.openWrite();
      var received = 0;
      try {
        await output.addStream(
          response.asyncMap((chunk) async {
            await control.waitUntilRunning();
            input.add(chunk);
            received += chunk.length;
            control.reportBytes(received, release.fileSize);
            return chunk;
          }),
        );
      } finally {
        await output.close();
      }
      await control.waitUntilRunning();
      input.close();
      final digest = digestSink.digest;
      if (digest == null || digest.toString() != release.sha256) {
        throw const AndroidInstallException(AndroidInstallFault.hash);
      }
      retained = true;
      return file.path;
    } finally {
      control.setAbortHandler(null);
      client.close(force: true);
      if (!retained && file != null) await discardDownload(file.path);
    }
  }

  @override
  Future<void> discardDownload(String path) async {
    try {
      await downloadCache?.discard(path);
    } on FileSystemException {
      // The next Storage cleanup can retry the archive.
    }
  }

  @override
  Future<void> verifyArchive(String path, AndroidRelease release) async {
    final fault = await _channel.invokeMethod<String>('verifyArchive', {
      'path': path,
      'packageName': release.packageName,
      'versionCode': release.versionCode,
      'signingCertDigest': release.signingCertDigest,
      'minSdk': release.minSdk,
      'abis': release.supportedAbis,
    });
    if (fault != null && fault.isNotEmpty) {
      throw AndroidInstallException(_fault(fault));
    }
  }

  @override
  Future<void> commit(String path, AndroidRelease release) async {
    final fault = await _channel.invokeMethod<String>('commit', {
      'path': path,
      'packageName': release.packageName,
    });
    if (fault != null && fault.isNotEmpty) {
      throw AndroidInstallException(_fault(fault));
    }
  }

  @override
  Future<InstalledAndroidPackage?> installed(String packageName) async {
    final version = await _channel.invokeMethod<int>('installedVersion', {
      'packageName': packageName,
    });
    if (version == null) return null;
    return InstalledAndroidPackage(versionCode: version);
  }

  @override
  Future<void> launch(String packageName) async {
    await beforeLaunch?.call(packageName);
    await _channel.invokeMethod<void>('launch', {'packageName': packageName});
  }
}

AndroidInstallFault _fault(String name) => switch (name) {
  'permission' => AndroidInstallFault.permission,
  'minSdk' => AndroidInstallFault.minSdk,
  'abi' => AndroidInstallFault.abi,
  'space' => AndroidInstallFault.space,
  'downgrade' => AndroidInstallFault.downgrade,
  'network' => AndroidInstallFault.network,
  'hash' => AndroidInstallFault.hash,
  'signature' => AndroidInstallFault.signature,
  'packageName' => AndroidInstallFault.packageName,
  'cancelled' => AndroidInstallFault.cancelled,
  _ => AndroidInstallFault.unknown,
};

final class _DigestSink implements Sink<Digest> {
  Digest? digest;
  @override
  void add(Digest data) => digest = data;
  @override
  void close() {}
}
