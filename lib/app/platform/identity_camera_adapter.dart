import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart' show DeviceOrientation;
import 'package:permission_handler/permission_handler.dart';

import '../../shared/platform/identity_camera.dart';
import 'identity_camera_encoding.dart';
import 'identity_camera_operations.dart';

/// D-320: one permission/preview/capture contract through Flutter's camera SDK.
/// No feature sees native file paths or branches on the mobile platform.
// PLATFORM(PE-017): CameraX/AVFoundation stay behind the same camera SDK port.
final class NativeIdentityCameraPort implements IdentityCameraPort {
  final _sessions = <_NativeIdentityCameraSession>{};
  final _opening = <Future<IdentityCameraSession>>{};
  int _generation = 0;
  IdentityCameraAccess _access(PermissionStatus status) => switch (status) {
    PermissionStatus.granted => IdentityCameraAccess.granted,
    PermissionStatus.permanentlyDenied =>
      IdentityCameraAccess.permanentlyDenied,
    PermissionStatus.restricted ||
    PermissionStatus.limited => IdentityCameraAccess.restricted,
    _ => IdentityCameraAccess.denied,
  };
  @override
  Future<IdentityCameraAccess> access() async =>
      _access(await Permission.camera.status);
  @override
  Future<IdentityCameraAccess> requestAccess() async =>
      _access(await Permission.camera.request());
  @override
  Future<bool> openSettings() => openAppSettings();
  @override
  Future<IdentityCameraSession> open(
    IdentityCameraConfiguration configuration,
  ) {
    final opening = _open(configuration, _generation);
    _opening.add(opening);
    return opening.whenComplete(() => _opening.remove(opening));
  }

  Future<IdentityCameraSession> _open(
    IdentityCameraConfiguration configuration,
    int generation,
  ) async {
    if (configuration.maximumImageBytes <= 0 ||
        configuration.maximumClipBytes <= 0 ||
        configuration.sampleInterval <= Duration.zero) {
      throw const IdentityCameraFailure('invalid_configuration');
    }
    if (await access() != IdentityCameraAccess.granted) {
      throw const IdentityCameraFailure('permission_required');
    }
    final cameras = await availableCameras();
    if (generation != _generation) {
      throw const IdentityCameraFailure('capture_retired');
    }
    final lens = configuration.facing == IdentityCameraFacing.front
        ? CameraLensDirection.front
        : CameraLensDirection.back;
    final description = cameras
        .where((c) => c.lensDirection == lens)
        .firstOrNull;
    if (description == null) {
      throw const IdentityCameraFailure('camera_unavailable');
    }
    final controller = CameraController(
      description,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );
    late final _NativeIdentityCameraSession session;
    session = _NativeIdentityCameraSession(
      controller,
      configuration,
      onStopped: () => _sessions.remove(session),
    );
    _sessions.add(session);
    try {
      await controller.initialize();
      if (generation != _generation) {
        throw const IdentityCameraFailure('capture_retired');
      }
      if (await access() != IdentityCameraAccess.granted) {
        throw const IdentityCameraFailure('permission_required');
      }
      return session;
    } on Object {
      await session.stop();
      rethrow;
    }
  }

  @override
  Future<void> stopAll() async {
    _generation++;
    for (final opening in _opening.toList()) {
      try {
        await opening;
      } on Object {
        /* Failed opens dispose their owned session. */
      }
    }
    // A failed disposal stays registered for a later root teardown Retry.
    final failures = <Object>[];
    for (final session in _sessions.toList()) {
      try {
        await session.stop();
      } on Object catch (error) {
        failures.add(error);
      }
    }
    if (failures.isNotEmpty) {
      throw const IdentityCameraFailure('camera_cleanup_failed');
    }
  }
}

final class _NativeIdentityCameraSession
    implements IdentityCameraSession, IdentityCameraTorch {
  _NativeIdentityCameraSession(
    this.controller,
    this.configuration, {
    required this.onStopped,
  });
  final CameraController controller;
  final IdentityCameraConfiguration configuration;
  final VoidCallback onStopped;
  final _samples = StreamController<IdentityCameraSample>.broadcast();
  final _clock = Stopwatch()..start();
  final _ownedFiles = <String>{};
  final _operations = IdentityCameraOperations();
  final _previewRetired = ValueNotifier<bool>(false);
  Future<void>? _stopping;
  bool _released = false, _encoding = false;
  int _generation = 0, _lastSample = -1, _sequence = 0;
  @override
  Stream<IdentityCameraSample> get samples => _samples.stream;
  void _active() {
    if (_released || !controller.value.isInitialized) {
      throw const IdentityCameraFailure('camera_closed');
    }
  }

  @override
  Widget buildPreview() => ValueListenableBuilder<bool>(
    valueListenable: _previewRetired,
    builder: (_, retired, preview) =>
        retired ? const SizedBox.shrink() : preview!,
    child: _IdentityNativePreview(controller: controller),
  );

  @override
  Future<void> toggleTorch() => _operations.run(() async {
    _active();
    if (configuration.facing != IdentityCameraFacing.rear ||
        !await Permission.camera.isGranted) {
      throw const IdentityCameraFailure('torch_unavailable');
    }
    await controller.setFlashMode(
      controller.value.flashMode == FlashMode.torch
          ? FlashMode.off
          : FlashMode.torch,
    );
  });
  Future<Uint8List> _consume(XFile file, int maximum) async {
    // These exact temporary paths originate only from this owned SDK session,
    // never from caller input. Never recursively delete an app/cache directory.
    _ownedFiles.add(file.path);
    try {
      if (await file.length() > maximum) {
        throw const IdentityCameraFailure('media_too_large');
      }
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty || bytes.length > maximum) {
        throw const IdentityCameraFailure('invalid_media');
      }
      return bytes;
    } finally {
      await _deleteOwned(file.path);
    }
  }

  Future<void> _deleteOwned(String path) async {
    if (!_ownedFiles.contains(path)) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
    _ownedFiles.remove(path);
  }

  @override
  Future<Uint8List> captureJpeg() => _operations.run(() async {
    _active();
    if (!await Permission.camera.isGranted) {
      throw const IdentityCameraFailure('permission_required');
    }
    final generation = _generation;
    final bytes = await _consume(
      await controller.takePicture(),
      configuration.maximumImageBytes,
    );
    if (_released || generation != _generation) {
      throw const IdentityCameraFailure('capture_retired');
    }
    return bytes;
  });

  @override
  Future<void> startRecording() => _operations.run(() async {
    _active();
    if (!await Permission.camera.isGranted) {
      throw const IdentityCameraFailure('permission_required');
    }
    final generation = _generation;
    await controller.startVideoRecording(
      onAvailable: (image) {
        if (_released ||
            generation != _generation ||
            _encoding ||
            !_samples.hasListener) {
          return;
        }
        final elapsed = _clock.elapsedMilliseconds;
        if (_lastSample >= 0 &&
            elapsed - _lastSample <
                configuration.sampleInterval.inMilliseconds) {
          return;
        }
        _lastSample = elapsed;
        _encoding = true;
        unawaited(_emit(image, generation));
      },
    );
  });

  Future<void> _emit(CameraImage image, int generation) async {
    try {
      final format = switch (image.format.group) {
        ImageFormatGroup.yuv420 => IdentityPixelFormat.yuv420,
        ImageFormatGroup.nv21 => IdentityPixelFormat.nv21,
        ImageFormatGroup.bgra8888 => IdentityPixelFormat.bgra8888,
        ImageFormatGroup.jpeg => IdentityPixelFormat.jpeg,
        _ => throw const IdentityCameraFailure('unsupported_frame_format'),
      };
      // Copy only the sampled frame before leaving its native callback lifetime.
      final frame = IdentityPixelFrame(
        width: image.width,
        height: image.height,
        format: format,
        planes: [
          for (final (index, plane) in image.planes.indexed)
            IdentityPixelPlane(
              bytes: plane.bytes,
              rowStride: plane.bytesPerRow,
              pixelStride:
                  plane.bytesPerPixel ??
                  (format == IdentityPixelFormat.bgra8888
                      ? 4
                      : image.planes.length == 2 && index == 1
                      ? 2
                      : 1),
            ),
        ],
      );
      final jpeg = await encodeIdentityCameraFrameAsync(frame);
      if (_released || generation != _generation || _samples.isClosed) return;
      if (jpeg.length > configuration.maximumImageBytes) {
        throw const IdentityCameraFailure('media_too_large');
      }
      _samples.add(
        IdentityCameraSample(
          jpeg: jpeg,
          width: image.width,
          height: image.height,
          sensorOrientation: controller.description.sensorOrientation,
          deviceOrientation: controller.value.deviceOrientation.name,
          facing: configuration.facing,
          sequence: ++_sequence,
        ),
      );
    } on Object {
      if (!_released && generation == _generation && !_samples.isClosed) {
        _samples.addError(const IdentityCameraFailure('frame_encoding_failed'));
      }
    } finally {
      _encoding = false;
    }
  }

  @override
  Future<Uint8List> finishRecording() => _operations.run(() async {
    _active();
    final generation = _generation;
    final file = await controller.stopVideoRecording();
    final bytes = await _consume(file, configuration.maximumClipBytes);
    if (_released || generation != _generation) {
      throw const IdentityCameraFailure('capture_retired');
    }
    return bytes;
  });

  @override
  Future<void> stop() =>
      _stopping ??= _stop().whenComplete(() => _stopping = null);
  Future<void> _stop() async {
    _released = true;
    // A mounted preview can receive another frame during route exit or while
    // the server acknowledges capture. Unmount it before disposing the SDK.
    _previewRetired.value = true;
    _generation++;
    await _operations.retireAndDrain();
    try {
      if (controller.value.isRecordingVideo) {
        final file = await controller.stopVideoRecording();
        _ownedFiles.add(file.path);
      }
    } finally {
      await controller.dispose();
      for (final file in _ownedFiles.toList()) {
        await _deleteOwned(file);
      }
      if (!_samples.isClosed) unawaited(_samples.close());
    }
    onStopped();
  }
}

/// Preview rotation/mirroring belongs to the SDK/native camera implementation.
/// No second horizontal flip is applied by the app. Native physical-direction
/// calibration remains required before claiming Face Check visual acceptance.
class _IdentityNativePreview extends StatelessWidget {
  const _IdentityNativePreview({required this.controller});
  final CameraController controller;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<CameraValue>(
    valueListenable: controller,
    builder: (context, value, _) {
      final size = value.previewSize;
      if (!value.isInitialized || size == null) return const SizedBox.shrink();
      final orientation = value.isRecordingVideo
          ? value.recordingOrientation ?? value.deviceOrientation
          : value.previewPauseOrientation ??
                value.lockedCaptureOrientation ??
                value.deviceOrientation;
      final landscape =
          orientation == DeviceOrientation.landscapeLeft ||
          orientation == DeviceOrientation.landscapeRight;
      // Preserve native aspect ratio and centre-crop the live preview. The SDK
      // still owns its rotation/mirroring; the app never adds another flip.
      return ClipRect(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: landscape ? size.width : size.height,
            height: landscape ? size.height : size.width,
            child: CameraPreview(controller),
          ),
        ),
      );
    },
  );
}
