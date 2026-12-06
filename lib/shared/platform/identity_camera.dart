import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum IdentityCameraFacing { front, rear }

enum IdentityCameraAccess { granted, denied, permanentlyDenied, restricted }

final class IdentityCameraFailure implements Exception {
  const IdentityCameraFailure(this.code);
  final String code;
}

final class IdentityCameraSample {
  IdentityCameraSample({
    required Uint8List jpeg,
    required this.width,
    required this.height,
    required this.sensorOrientation,
    required this.deviceOrientation,
    required this.facing,
    required this.sequence,
  }) : jpeg = Uint8List.fromList(jpeg);
  final Uint8List jpeg;
  final int width, height, sensorOrientation, sequence;
  final String deviceOrientation;
  final IdentityCameraFacing facing;
}

final class IdentityCameraConfiguration {
  const IdentityCameraConfiguration({
    required this.facing,
    required this.maximumImageBytes,
    required this.maximumClipBytes,
    required this.sampleInterval,
  });
  final IdentityCameraFacing facing;
  final int maximumImageBytes, maximumClipBytes;

  /// Backend/media sampling policy, never a pose-acceptance or UI motion timer.
  final Duration sampleInterval;
}

abstract interface class IdentityCameraSession {
  Widget buildPreview();
  Stream<IdentityCameraSample> get samples;
  Future<Uint8List> captureJpeg();
  Future<void> startRecording();
  Future<Uint8List> finishRecording();
  Future<void> stop();
}

abstract interface class IdentityCameraPort {
  Future<IdentityCameraAccess> access();
  Future<IdentityCameraAccess> requestAccess();
  Future<bool> openSettings();
  Future<IdentityCameraSession> open(IdentityCameraConfiguration configuration);

  /// Root SessionTeardown awaits this before changing credentials/account scope.
  Future<void> stopAll();
}

/// Optional document camera capability. Face sessions never use the torch.
abstract interface class IdentityCameraTorch {
  Future<void> toggleTorch();
}

final identityCameraPortProvider = Provider<IdentityCameraPort?>((_) => null);
