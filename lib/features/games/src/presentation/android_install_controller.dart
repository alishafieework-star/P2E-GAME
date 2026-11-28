import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/android_game_installer.dart';
import '../domain/android_install.dart';
import '../domain/game_details.dart';
import 'games_catalog_providers.dart';

enum AndroidInstallPhase {
  notInstalled,
  queued,
  downloading,
  installing,
  installed,
  failed,
  cancelled,
}

final class AndroidInstallView {
  const AndroidInstallView({
    required this.phase,
    this.fault,
    this.canLaunch = false,
    this.updateAvailable = false,
    this.usesInstaller = false,
    this.isDownloadPaused = false,
    this.downloadPercent,
    this.queueOrder = 0,
    this.installedVersionCode,
  });

  final AndroidInstallPhase phase;
  final AndroidInstallFault? fault;
  final bool canLaunch;
  final bool updateAvailable;
  final bool isDownloadPaused;
  final int? downloadPercent;
  final int queueOrder;
  final int? installedVersionCode;

  bool get isInstalled =>
      installedVersionCode != null || phase == AndroidInstallPhase.installed;

  bool get isTransferring =>
      canControlDownload || phase == AndroidInstallPhase.installing;

  bool get canControlDownload =>
      phase == AndroidInstallPhase.queued ||
      phase == AndroidInstallPhase.downloading;

  /// True only when this process can run PackageInstaller (D-160).
  final bool usesInstaller;

  AndroidInstallView _transferState({bool? paused, int? percent}) =>
      AndroidInstallView(
        phase: phase,
        installedVersionCode: installedVersionCode,
        updateAvailable: updateAvailable,
        usesInstaller: usesInstaller,
        isDownloadPaused: paused ?? isDownloadPaused,
        downloadPercent: percent ?? downloadPercent,
        queueOrder: queueOrder,
      );
}

/// In-memory install jobs. The default installer is unavailable, so iOS keeps
/// the external link (D-160).
final androidGameInstallerProvider = Provider<AndroidGameInstaller>(
  (ref) => const UnavailableAndroidGameInstaller(),
);

final class UnavailableAndroidGameInstaller implements AndroidGameInstaller {
  const UnavailableAndroidGameInstaller();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<AndroidDeviceFacts> deviceFacts(String packageName) =>
      throw StateError('Android installer is unavailable');

  @override
  Future<void> openInstallPermissionSettings() =>
      throw StateError('Android installer is unavailable');

  @override
  Future<void> requestInstallPermission({
    required String title,
    required String body,
  }) => throw StateError('Android installer is unavailable');

  @override
  Future<String> download(AndroidRelease release) =>
      throw StateError('Android installer is unavailable');

  @override
  Future<void> verifyArchive(String path, AndroidRelease release) =>
      throw StateError('Android installer is unavailable');

  @override
  Future<void> commit(String path, AndroidRelease release) =>
      throw StateError('Android installer is unavailable');

  @override
  Future<InstalledAndroidPackage?> installed(String packageName) async => null;

  @override
  Future<void> launch(String packageName) =>
      throw StateError('Android installer is unavailable');
}

final class _InstallQueueEntry {
  final control = AndroidDownloadControl();
  final done = Completer<void>();
  late final Future<void> Function() run;
}

class AndroidInstalls extends Notifier<Map<String, AndroidInstallView>> {
  final _priming = <String, Future<void>>{};
  final _pending = <String, _InstallQueueEntry>{};
  ({String id, _InstallQueueEntry entry})? _active;
  int _nextOrder = 0;

  @override
  Map<String, AndroidInstallView> build() {
    ref.listen(gamesAccountEpochProvider, (_, _) {
      final waiting = Map.of(_pending);
      _pending.clear();
      for (final MapEntry(:key, :value) in waiting.entries) {
        _cancelPending(key, value, state[key]!);
      }
      if (_active?.id case final id?) cancelDownload(id);
    });
    ref.onDispose(() {
      _active?.entry.control.cancel();
      for (final entry in _pending.values) {
        entry.done.complete();
      }
      _pending.clear();
    });
    return const {};
  }

  void setDownloadPaused(String id, {required bool paused}) {
    final control = _entry(id)?.control;
    final view = state[id];
    if (control == null ||
        control.isCancelled ||
        view?.canControlDownload != true ||
        control.isPaused == paused) {
      return;
    }
    if (paused) {
      control.pause();
    } else {
      control.resume();
    }
    _set(id, view!._transferState(paused: paused));
    if (!paused) _advanceQueue();
  }

  void cancelDownload(String id) {
    final view = state[id];
    if (view?.canControlDownload != true) return;
    final waiting = _pending.remove(id);
    if (waiting == null) {
      _entry(id)?.control.cancel();
      return;
    }
    _cancelPending(id, waiting, view!);
    _advanceQueue();
  }

  void _cancelPending(
    String id,
    _InstallQueueEntry waiting,
    AndroidInstallView view,
  ) {
    _set(
      id,
      AndroidInstallView(
        phase: AndroidInstallPhase.cancelled,
        fault: AndroidInstallFault.cancelled,
        installedVersionCode: view.installedVersionCode,
        updateAvailable: view.updateAvailable,
        usesInstaller: view.usesInstaller,
      ),
    );
    waiting.done.complete();
  }

  _InstallQueueEntry? _entry(String id) =>
      _active?.id == id ? _active?.entry : _pending[id];

  Future<void> prime(
    String id, {
    required String packageName,
    required int versionCode,
    bool refresh = false,
  }) async {
    final previous = state[id];
    if (_entry(id) != null || (!refresh && previous != null)) return;
    return _priming.putIfAbsent(
      id,
      () => _probe(id, packageName, versionCode, previous).whenComplete(() {
        _priming.remove(id);
      }),
    );
  }

  Future<void> _probe(
    String id,
    String packageName,
    int versionCode,
    AndroidInstallView? previous,
  ) async {
    final installer = ref.read(androidGameInstallerProvider);
    final available = await installer.isAvailable();
    final installed = available ? await installer.installed(packageName) : null;
    if (!ref.mounted || _entry(id) != null || state[id] != previous) return;
    final updateAvailable =
        installed != null && installed.versionCode < versionCode;
    _set(
      id,
      AndroidInstallView(
        phase: installed == null
            ? AndroidInstallPhase.notInstalled
            : AndroidInstallPhase.installed,
        canLaunch: installed != null && !updateAvailable,
        updateAvailable: updateAvailable,
        usesInstaller: available,
        installedVersionCode: installed?.versionCode,
      ),
    );
  }

  Future<void> start(
    String id,
    AndroidRelease release, {
    required String permissionTitle,
    required String permissionBody,
    bool launchIfCurrent = true,
  }) async {
    if (_entry(id) != null) return;
    final previous = state[id];
    final order = ++_nextOrder;
    final entry = _InstallQueueEntry();
    entry.run = () => _start(
      id,
      release,
      control: entry.control,
      order: order,
      permissionTitle: permissionTitle,
      permissionBody: permissionBody,
      launchIfCurrent: launchIfCurrent,
      previous: previous,
    );
    _pending[id] = entry;
    _set(
      id,
      AndroidInstallView(
        phase: AndroidInstallPhase.queued,
        usesInstaller: true,
        installedVersionCode: previous?.installedVersionCode,
        updateAvailable: previous?.updateAvailable ?? false,
        queueOrder: order,
      ),
    );
    _advanceQueue();
    return entry.done.future;
  }

  void _advanceQueue() {
    if (!ref.mounted || _active != null) return;
    for (final MapEntry(:key, :value) in _pending.entries) {
      if (value.control.isPaused) continue;
      _pending.remove(key);
      _active = (id: key, entry: value);
      unawaited(_runQueueEntry(value));
      return;
    }
  }

  Future<void> _runQueueEntry(_InstallQueueEntry entry) async {
    try {
      await entry.run();
      entry.done.complete();
    } catch (error, stack) {
      entry.done.completeError(error, stack);
    } finally {
      _active = null;
      _advanceQueue();
    }
  }

  Future<void> _start(
    String id,
    AndroidRelease release, {
    required AndroidDownloadControl control,
    required int order,
    required String permissionTitle,
    required String permissionBody,
    required bool launchIfCurrent,
    required AndroidInstallView? previous,
  }) async {
    final installer = ref.read(androidGameInstallerProvider);
    var installed = previous?.installedVersionCode;
    void setPhase(AndroidInstallPhase phase, {AndroidInstallFault? fault}) {
      _set(
        id,
        AndroidInstallView(
          phase: phase,
          fault: fault,
          updateAvailable: installed != null && installed < release.versionCode,
          installedVersionCode: installed,
          usesInstaller: true,
          queueOrder: order,
        ),
      );
    }

    final downloader = installer is AndroidControlledDownloader
        ? installer as AndroidControlledDownloader
        : null;
    String? path;
    try {
      if (!await installer.isAvailable()) {
        _set(
          id,
          previous ??
              const AndroidInstallView(phase: AndroidInstallPhase.notInstalled),
        );
        return;
      }
      await control.waitUntilRunning();
      final facts = await installer.deviceFacts(release.packageName);
      installed = facts.installedVersionCode;
      await control.waitUntilRunning();
      final blocked = androidInstallFault(release: release, device: facts);
      if (blocked == AndroidInstallFault.permission) {
        setPhase(AndroidInstallPhase.failed, fault: blocked);
        await installer.requestInstallPermission(
          title: permissionTitle,
          body: permissionBody,
        );
        return;
      }
      if (blocked != null) {
        setPhase(AndroidInstallPhase.failed, fault: blocked);
        return;
      }
      if (installed != null && installed >= release.versionCode) {
        _set(
          id,
          AndroidInstallView(
            phase: AndroidInstallPhase.installed,
            canLaunch: true,
            usesInstaller: true,
            installedVersionCode: installed,
          ),
        );
        if (launchIfCurrent) await installer.launch(release.packageName);
        return;
      }
      setPhase(AndroidInstallPhase.downloading);
      control.onProgress = (percent) {
        if (!ref.mounted) return;
        final view = state[id];
        if (view?.phase == AndroidInstallPhase.downloading) {
          _set(id, view!._transferState(percent: percent));
        }
      };
      path = downloader == null
          ? await installer.download(release)
          : await downloader.downloadControlled(release, control);
      await control.waitUntilRunning();
      setPhase(AndroidInstallPhase.installing);
      await installer.verifyArchive(path, release);
      if (!ref.mounted) return;
      await installer.commit(path, release);
      final after = await installer.installed(release.packageName);
      if (after == null || after.versionCode < release.versionCode) {
        setPhase(
          AndroidInstallPhase.failed,
          fault: AndroidInstallFault.unknown,
        );
        return;
      }
      _set(
        id,
        AndroidInstallView(
          phase: AndroidInstallPhase.installed,
          canLaunch: true,
          usesInstaller: true,
          installedVersionCode: after.versionCode,
        ),
      );
    } on AndroidInstallException catch (error) {
      setPhase(
        error.fault == AndroidInstallFault.cancelled
            ? AndroidInstallPhase.cancelled
            : AndroidInstallPhase.failed,
        fault: error.fault,
      );
    } on Exception {
      setPhase(AndroidInstallPhase.failed, fault: AndroidInstallFault.unknown);
    } finally {
      control.onProgress = null;
      if (path != null && downloader != null) {
        await downloader.discardDownload(path);
      }
    }
  }

  Future<void> launch(String packageName) =>
      ref.read(androidGameInstallerProvider).launch(packageName);

  void _set(String id, AndroidInstallView view) {
    if (!ref.mounted) return;
    state = {...state, id: view};
  }
}

final androidInstallsProvider =
    NotifierProvider<AndroidInstalls, Map<String, AndroidInstallView>>(
      AndroidInstalls.new,
    );
