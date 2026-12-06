import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/platform/identity_camera.dart';
import '../../../../shared/session/session.dart';
import '../domain/identity_verification.dart';
import 'identity_verification_controller.dart';

final class IdentityFaceCaptureState {
  const IdentityFaceCaptureState({
    this.camera,
    this.access,
    this.busy = false,
    this.streaming = false,
    this.uploading = false,
    this.error,
  });
  final IdentityCameraSession? camera;
  final IdentityCameraAccess? access;
  final bool busy, streaming, uploading;
  final String? error;
}

/// D-315/D-325: native silent recording and bounded sequential frame delivery.
/// Only server captureComplete stops a successful recording; interruption
/// discards partial media and requires a fresh server Face attempt on Retry.
class IdentityFaceCaptureController extends Notifier<IdentityFaceCaptureState> {
  IdentityCameraSession? _camera;
  StreamSubscription<IdentityCameraSample>? _samples;
  Timer? _deadline;
  Uint8List? _clip;
  IdentityCameraAccess? _access;
  int _generation = 0, _lastSample = 0;
  bool _running = false, _sending = false, _restartRequired = false;
  @override
  IdentityFaceCaptureState build() {
    ref.watch(sessionScopeProvider);
    ref.watch(sessionControllerProvider);
    ref.watch(identityCameraPortProvider);
    ref.watch(
      identityVerificationControllerProvider.select((s) => s.snapshot?.id),
    );
    _generation++;
    _retire();
    _access = null;
    _restartRequired = false;
    ref.onDispose(() {
      _generation++;
      _retire();
    });
    return const IdentityFaceCaptureState();
  }

  IdentityVerificationState get _protocol =>
      ref.read(identityVerificationControllerProvider);
  IdentityVerificationController get _commands =>
      ref.read(identityVerificationControllerProvider.notifier);
  bool _current(int generation, SessionScope scope, String draft) =>
      ref.mounted &&
      generation == _generation &&
      scope == ref.read(sessionScopeProvider) &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn &&
      _protocol.snapshot?.id == draft;
  void _publish({bool busy = false, bool uploading = false, String? error}) {
    state = IdentityFaceCaptureState(
      camera: _camera,
      access: _access,
      busy: busy,
      streaming: _running,
      uploading: uploading,
      error: error,
    );
  }

  void _retire() {
    _deadline?.cancel();
    _deadline = null;
    _running = false;
    _sending = false;
    _clip = null;
    final samples = _samples, camera = _camera;
    _samples = null;
    _camera = null;
    if (samples != null) unawaited(samples.cancel().catchError((Object _) {}));
    // Native port retains failed cleanup ownership; root separately awaits it.
    if (camera != null) unawaited(camera.stop().catchError((Object _) {}));
  }

  Future<void> _release() async {
    _running = false;
    _deadline?.cancel();
    _deadline = null;
    final samples = _samples;
    _samples = null;
    if (samples != null) await samples.cancel();
    final camera = _camera;
    if (camera != null) {
      await camera.stop();
      if (identical(camera, _camera)) _camera = null;
    }
  }

  Future<bool> open({bool explanationAccepted = false}) async {
    if (state.busy ||
        _protocol.busy ||
        _protocol.operationUncertain ||
        _running ||
        _clip != null) {
      return false;
    }
    final snapshot = _protocol.snapshot,
        options = _protocol.options,
        port = ref.read(identityCameraPortProvider);
    if (snapshot == null ||
        options == null ||
        port == null ||
        ref.read(sessionControllerProvider) != SessionStatus.signedIn ||
        ![
          IdentityVerificationStep.selfieTips,
          IdentityVerificationStep.faceCamera,
        ].contains(snapshot.step)) {
      return false;
    }
    final scope = ref.read(sessionScopeProvider), generation = ++_generation;
    _publish(busy: true);
    try {
      await _release();
      if (!_current(generation, scope, snapshot.id)) return false;
      if (snapshot.step == IdentityVerificationStep.selfieTips) {
        if (!await _commands.send(IdentityVerificationAction.continueStep)) {
          if (_current(generation, scope, snapshot.id)) {
            _publish(error: _protocol.error);
          }
          return false;
        }
      }
      if (!_current(generation, scope, snapshot.id)) return false;
      final feedback = _protocol.snapshot!.feedback;
      if (_restartRequired || (feedback != null && feedback.sequence > 0)) {
        if (!await _commands.send(IdentityVerificationAction.restartFace)) {
          if (_current(generation, scope, snapshot.id)) {
            _publish(error: _protocol.error);
          }
          return false;
        }
        if (!_current(generation, scope, snapshot.id)) return false;
      }
      if (_protocol.snapshot?.feedback?.recording != true ||
          _protocol.snapshot?.feedback?.captureComplete == true) {
        _publish(error: 'capture_not_requested');
        return false;
      }
      _access = await port.access();
      if (!_current(generation, scope, snapshot.id)) return false;
      if (_access != IdentityCameraAccess.granted) {
        if (_access == IdentityCameraAccess.permanentlyDenied ||
            _access == IdentityCameraAccess.restricted) {
          _publish(error: 'camera_permission_denied');
          return false;
        }
        if (!explanationAccepted) {
          _publish(error: 'camera_explanation_required');
          return false;
        }
        final access = await port.requestAccess();
        if (!_current(generation, scope, snapshot.id)) return false;
        _access = access;
        if (access != IdentityCameraAccess.granted) {
          _publish(error: 'camera_permission_denied');
          return false;
        }
      }
      final camera = await port.open(
        IdentityCameraConfiguration(
          facing: IdentityCameraFacing.front,
          maximumImageBytes: options.maximumImageBytes,
          maximumClipBytes: options.maximumClipBytes,
          sampleInterval: options.sampleInterval,
        ),
      );
      if (!_current(generation, scope, snapshot.id)) {
        await camera.stop();
        return false;
      }
      _camera = camera;
      _lastSample = 0;
      _samples = camera.samples.listen(
        (sample) {
          if (_running && !_sending) {
            unawaited(_frame(sample, generation, scope, snapshot.id));
          }
        },
        onError: (Object error) {
          if (_running && _current(generation, scope, snapshot.id)) {
            unawaited(suspend(error: 'camera_stream_failed'));
          }
        },
        onDone: () {
          if (_running && _current(generation, scope, snapshot.id)) {
            unawaited(suspend(error: 'camera_stream_ended'));
          }
        },
      );
      await camera.startRecording();
      if (!_current(generation, scope, snapshot.id)) {
        await camera.stop();
        return false;
      }
      _running = true;
      _sending = false;
      _restartRequired = true;
      // A server-supplied resource ceiling fails closed; it never accepts a pose.
      _deadline = Timer(options.maximumFaceDuration, () {
        if (_running) unawaited(suspend(error: 'capture_timeout'));
      });
      _publish();
      return true;
    } on Object catch (error) {
      if (_current(generation, scope, snapshot.id)) {
        try {
          await _release();
        } on Object {
          if (_current(generation, scope, snapshot.id)) {
            _publish(error: 'camera_cleanup_failed');
          }
          return false;
        }
        if (_current(generation, scope, snapshot.id)) {
          _publish(
            error: error is IdentityCameraFailure
                ? error.code
                : 'camera_failed',
          );
        }
      }
      return false;
    }
  }

  Future<void> _frame(
    IdentityCameraSample sample,
    int generation,
    SessionScope scope,
    String draft,
  ) async {
    final options = _protocol.options;
    if (!_current(generation, scope, draft) ||
        !_running ||
        _sending ||
        options == null ||
        sample.sequence <= _lastSample) {
      return;
    }
    if (sample.facing != IdentityCameraFacing.front ||
        sample.width <= 0 ||
        sample.height <= 0 ||
        sample.jpeg.length < 4 ||
        sample.jpeg.length > options.maximumImageBytes ||
        sample.jpeg[0] != 255 ||
        sample.jpeg[1] != 216 ||
        sample.jpeg[sample.jpeg.length - 2] != 255 ||
        sample.jpeg.last != 217) {
      await suspend(error: 'invalid_camera_frame');
      return;
    }
    _sending = true;
    _lastSample = sample.sequence;
    try {
      final accepted = await _commands.send(IdentityVerificationAction.frame, {
        'contentType': 'image/jpeg',
        'data': base64Encode(sample.jpeg),
        'width': sample.width,
        'height': sample.height,
        'sensorOrientation': sample.sensorOrientation,
        'deviceOrientation': sample.deviceOrientation,
        'facing': sample.facing.name,
        'sequence': sample.sequence,
      });
      if (!_current(generation, scope, draft)) return;
      if (!accepted) {
        await suspend(error: _protocol.error ?? 'request_failed');
        return;
      }
      if (_protocol.snapshot?.feedback?.captureComplete == true) {
        _running = false;
        _deadline?.cancel();
        _deadline = null;
        _publish(busy: true);
        final subscription = _samples;
        _samples = null;
        if (subscription != null) await subscription.cancel();
        final clip = await _camera!.finishRecording();
        if (!_current(generation, scope, draft)) return;
        if (clip.length < 12 ||
            clip.length > options.maximumClipBytes ||
            String.fromCharCodes(clip.sublist(4, 8)) != 'ftyp') {
          await suspend(error: 'invalid_camera_clip');
          return;
        }
        _clip = Uint8List.fromList(clip);
        await _release();
        if (_current(generation, scope, draft)) {
          await _upload(generation, scope, draft);
        }
      } else if (_protocol.snapshot?.feedback?.recording != true) {
        await suspend(error: 'capture_paused');
      }
    } on Object catch (error) {
      if (_current(generation, scope, draft)) {
        await suspend(
          error: error is IdentityCameraFailure ? error.code : 'camera_failed',
        );
      }
    } finally {
      if (_current(generation, scope, draft)) _sending = false;
    }
  }

  Future<bool> _upload(int generation, SessionScope scope, String draft) async {
    final clip = _clip;
    if (clip == null) return false;
    _publish(busy: true, uploading: true);
    final accepted = _protocol.operationUncertain
        ? await _commands.retry()
        : await _commands.send(IdentityVerificationAction.faceClip, {
            'contentType': 'video/mp4',
            'data': base64Encode(clip),
          });
    if (!_current(generation, scope, draft)) return false;
    if (accepted && _protocol.snapshot?.step == IdentityVerificationStep.name) {
      _clip = null;
      _restartRequired = false;
      _publish();
      return true;
    }
    _publish(error: _protocol.error ?? 'request_failed');
    return false;
  }

  Future<bool> retry({bool explanationAccepted = false}) async {
    if (state.busy || _protocol.busy || _running) return false;
    final snapshot = _protocol.snapshot;
    if (snapshot == null) return false;
    final scope = ref.read(sessionScopeProvider), generation = ++_generation;
    _publish(busy: true);
    try {
      await _release();
      if (!_current(generation, scope, snapshot.id)) return false;
      if (_protocol.operationUncertain && !await _commands.retry()) {
        if (_current(generation, scope, snapshot.id)) {
          _publish(error: _protocol.error);
        }
        return false;
      }
      if (!_current(generation, scope, snapshot.id)) return false;
      if (_protocol.snapshot?.step == IdentityVerificationStep.name) {
        _clip = null;
        _publish();
        return true;
      }
      if (!await _commands.refresh()) {
        if (_current(generation, scope, snapshot.id)) {
          _publish(error: _protocol.error);
        }
        return false;
      }
      if (!_current(generation, scope, snapshot.id)) return false;
      if (_clip != null) return await _upload(generation, scope, snapshot.id);
      _publish();
      return await open(explanationAccepted: explanationAccepted);
    } on Object {
      if (_current(generation, scope, snapshot.id)) {
        _publish(error: 'camera_cleanup_failed');
      }
      return false;
    }
  }

  Future<bool> suspend({String error = 'capture_paused'}) async {
    final snapshot = _protocol.snapshot;
    if (snapshot == null) return false;
    final scope = ref.read(sessionScopeProvider), generation = ++_generation;
    _running = false;
    _sending = false;
    _commands.pause();
    _publish(busy: true);
    try {
      await _release();
      if (!_current(generation, scope, snapshot.id)) return false;
      _publish(error: error);
      return true;
    } on Object {
      if (_current(generation, scope, snapshot.id)) {
        _publish(error: 'camera_cleanup_failed');
      }
      return false;
    }
  }
}

final identityFaceCaptureControllerProvider =
    NotifierProvider<IdentityFaceCaptureController, IdentityFaceCaptureState>(
      IdentityFaceCaptureController.new,
    );
