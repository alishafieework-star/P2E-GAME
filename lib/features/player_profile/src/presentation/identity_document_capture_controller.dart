import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../shared/platform/identity_camera.dart';
import '../../../../shared/platform/image_selection.dart';
import '../../../../shared/session/session.dart';
import '../domain/identity_verification.dart';
import 'identity_verification_controller.dart';

enum IdentityDocumentSide { front, back }

final class IdentityDocumentCaptureState {
  const IdentityDocumentCaptureState({
    this.camera,
    this.photograph,
    this.side,
    this.access,
    this.busy = false,
    this.error,
  });
  final IdentityCameraSession? camera;
  final Uint8List? photograph;
  final IdentityDocumentSide? side;
  final IdentityCameraAccess? access;
  final bool busy;
  final String? error;
}

/// Owns only ephemeral document media. Front review precedes the upload; the
/// backend still owns accepted captures and every subsequent protocol step.
class IdentityDocumentCaptureController
    extends Notifier<IdentityDocumentCaptureState> {
  IdentityCameraSession? _camera;
  Uint8List? _photo;
  IdentityDocumentSide? _side;
  IdentityCameraAccess? _access;
  bool _suspended = false;
  int _generation = 0;
  @override
  IdentityDocumentCaptureState build() {
    ref.watch(sessionScopeProvider);
    ref.watch(sessionControllerProvider);
    ref.watch(identityCameraPortProvider);
    ref.watch(
      identityVerificationControllerProvider.select((s) => s.snapshot?.id),
    );
    _generation++;
    _retire();
    _access = null;
    _suspended = false;
    ref.onDispose(() {
      _generation++;
      _retire();
    });
    return const IdentityDocumentCaptureState();
  }

  void _retire() {
    final retired = _camera;
    _camera = null;
    _photo = null;
    _side = null;
    // Provider disposal cannot await native work. The port retains failed
    // sessions, and root SessionTeardown independently awaits stopAll.
    if (retired != null) unawaited(retired.stop().catchError((Object _) {}));
  }

  IdentityVerificationState get _protocol =>
      ref.read(identityVerificationControllerProvider);
  IdentityVerificationController get _commands =>
      ref.read(identityVerificationControllerProvider.notifier);
  bool _current(int generation, SessionScope scope, String draft) =>
      ref.mounted &&
      generation == _generation &&
      ref.read(sessionScopeProvider) == scope &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn &&
      _protocol.snapshot?.id == draft;
  void _publish({bool busy = false, String? error}) {
    state = IdentityDocumentCaptureState(
      camera: _camera,
      photograph: _photo,
      side: _side,
      access: _access,
      busy: busy,
      error: error,
    );
  }

  IdentityDocumentSide? _cameraSide() => switch (_protocol.snapshot?.step) {
    IdentityVerificationStep.frontCamera => IdentityDocumentSide.front,
    IdentityVerificationStep.backCamera => IdentityDocumentSide.back,
    _ => null,
  };
  bool get _available =>
      !_suspended &&
      !state.busy &&
      !_protocol.busy &&
      !_protocol.operationUncertain &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn;

  Future<bool> open({bool explanationAccepted = false}) async {
    if (!_available || _photo != null) return false;
    final port = ref.read(identityCameraPortProvider),
        options = _protocol.options;
    final snapshot = _protocol.snapshot;
    if (port == null || options == null || snapshot == null) return false;
    final scope = ref.read(sessionScopeProvider),
        generation = ++_generation,
        draft = snapshot.id;
    _publish(busy: true);
    try {
      if (snapshot.step == IdentityVerificationStep.frontTips &&
          !await _commands.send(IdentityVerificationAction.continueStep)) {
        if (_current(generation, scope, draft)) {
          _publish(error: _protocol.error);
        }
        return false;
      }
      if (!_current(generation, scope, draft)) return false;
      if (_cameraSide() == null) {
        _publish(error: 'invalid_capture_stage');
        return false;
      }
      if (_camera != null) await _camera!.stop();
      if (!_current(generation, scope, draft)) return false;
      _camera = null;
      final access = await port.access();
      if (!_current(generation, scope, draft)) return false;
      _access = access;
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
        final requested = await port.requestAccess();
        if (!_current(generation, scope, draft)) return false;
        _access = requested;
        if (_access != IdentityCameraAccess.granted) {
          _publish(error: 'camera_permission_denied');
          return false;
        }
      }
      final camera = await port.open(
        IdentityCameraConfiguration(
          facing: IdentityCameraFacing.rear,
          maximumImageBytes: options.maximumImageBytes,
          maximumClipBytes: options.maximumClipBytes,
          sampleInterval: options.sampleInterval,
        ),
      );
      if (!_current(generation, scope, draft)) {
        await camera.stop();
        return false;
      }
      _camera = camera;
      _publish();
      return true;
    } on Object catch (error) {
      if (_current(generation, scope, draft)) {
        _publish(
          error: error is IdentityCameraFailure ? error.code : 'camera_failed',
        );
      }
      return false;
    }
  }

  String? _mime(Uint8List bytes) {
    final options = _protocol.options;
    if (options == null ||
        bytes.isEmpty ||
        bytes.length > options.maximumImageBytes) {
      return null;
    }
    String? type;
    if (bytes.length >= 4 &&
        bytes[0] == 255 &&
        bytes[1] == 216 &&
        bytes[bytes.length - 2] == 255 &&
        bytes.last == 217) {
      type = 'image/jpeg';
    }
    const png = [137, 80, 78, 71, 13, 10, 26, 10];
    if (bytes.length >= 20 &&
        png.indexed.every((e) => bytes[e.$1] == e.$2) &&
        String.fromCharCodes(
              bytes.sublist(bytes.length - 8, bytes.length - 4),
            ) ==
            'IEND') {
      type = 'image/png';
    }
    return options.imageContentTypes.contains(type) ? type : null;
  }

  Future<bool> capture() async {
    final camera = _camera, side = _cameraSide(), snapshot = _protocol.snapshot;
    if (!_available || camera == null || side == null || snapshot == null) {
      return false;
    }
    final scope = ref.read(sessionScopeProvider),
        generation = ++_generation,
        draft = snapshot.id;
    _publish(busy: true);
    try {
      final bytes = await camera.captureJpeg();
      if (!_current(generation, scope, draft)) return false;
      if (_mime(bytes) == null) {
        _publish(error: 'invalid_media');
        return false;
      }
      final photograph = Uint8List.fromList(bytes).asUnmodifiableView();
      await camera.stop();
      if (!_current(generation, scope, draft)) return false;
      _camera = null;
      _side = side;
      _photo = photograph;
      _publish();
      return side == IdentityDocumentSide.front ? true : await submit();
    } on Object catch (error) {
      if (_current(generation, scope, draft)) {
        _publish(
          error: error is IdentityCameraFailure ? error.code : 'camera_failed',
        );
      }
      return false;
    }
  }

  Future<bool> gallery({required String typeLabel}) async {
    if (!_available) return false;
    final snapshot = _protocol.snapshot, options = _protocol.options;
    if (snapshot == null ||
        options == null ||
        !(snapshot.step == IdentityVerificationStep.frontTips ||
            _cameraSide() != null)) {
      return false;
    }
    final scope = ref.read(sessionScopeProvider),
        generation = ++_generation,
        draft = snapshot.id;
    final side = snapshot.step == IdentityVerificationStep.backCamera
        ? IdentityDocumentSide.back
        : IdentityDocumentSide.front;
    _publish(busy: true);
    try {
      if (_camera != null) await _camera!.stop();
      if (!_current(generation, scope, draft)) return false;
      _camera = null;
      final result = await ref
          .read(imageSelectionPortProvider)
          .choose(maxBytes: options.maximumImageBytes, typeLabel: typeLabel);
      if (!_current(generation, scope, draft)) return false;
      if (result is Failure<SelectedImage?>) {
        _publish(error: 'image_selection_failed');
        return false;
      }
      final chosen = (result as Success<SelectedImage?>).value;
      if (chosen == null) {
        _publish();
        return false;
      }
      if (_mime(chosen.bytes) == null) {
        _publish(error: 'invalid_media');
        return false;
      }
      final photograph = Uint8List.fromList(chosen.bytes).asUnmodifiableView();
      _side = side;
      _photo = photograph;
      _publish();
      return side == IdentityDocumentSide.front ? true : await submit();
    } on Object {
      if (_current(generation, scope, draft)) {
        _publish(error: 'image_selection_failed');
      }
      return false;
    }
  }

  Future<bool> submit() async {
    if (_suspended || state.busy || _protocol.busy || _photo == null) {
      return false;
    }
    final snapshot = _protocol.snapshot;
    if (snapshot == null) return false;
    final scope = ref.read(sessionScopeProvider),
        generation = ++_generation,
        draft = snapshot.id;
    _publish(busy: true);
    try {
      if (_protocol.operationUncertain && !await _commands.retry()) {
        return false;
      }
      if (!_current(generation, scope, draft)) return false;
      if (_protocol.snapshot!.step == IdentityVerificationStep.frontTips &&
          !await _commands.send(IdentityVerificationAction.continueStep)) {
        return false;
      }
      if (!_current(generation, scope, draft)) return false;
      final step = _protocol.snapshot!.step;
      if ((_side == IdentityDocumentSide.front &&
              step == IdentityVerificationStep.frontCamera) ||
          (_side == IdentityDocumentSide.back &&
              step == IdentityVerificationStep.backCamera)) {
        final type = _mime(_photo!);
        if (type == null) {
          _publish(error: 'invalid_media');
          return false;
        }
        if (!await _commands.send(
          _side == IdentityDocumentSide.front
              ? IdentityVerificationAction.captureFront
              : IdentityVerificationAction.captureBack,
          {'contentType': type, 'data': base64Encode(_photo!)},
        )) {
          return false;
        }
      }
      if (!_current(generation, scope, draft)) return false;
      if (_side == IdentityDocumentSide.front &&
          _protocol.snapshot!.step == IdentityVerificationStep.frontReview &&
          !await _commands.send(IdentityVerificationAction.continueStep)) {
        return false;
      }
      if (!_current(generation, scope, draft)) return false;
      final accepted = _side == IdentityDocumentSide.front
          ? _protocol.snapshot!.step == IdentityVerificationStep.backCamera
          : _protocol.snapshot!.step == IdentityVerificationStep.selfieTips ||
                _protocol.snapshot!.step == IdentityVerificationStep.checking;
      if (accepted) {
        _photo = null;
        _side = null;
      }
      return accepted;
    } finally {
      if (_current(generation, scope, draft)) _publish(error: _protocol.error);
    }
  }

  Future<bool> retake() async {
    if (!_available || _side != IdentityDocumentSide.front || _photo == null) {
      return false;
    }
    final snapshot = _protocol.snapshot;
    if (snapshot == null) return false;
    final scope = ref.read(sessionScopeProvider), generation = ++_generation;
    _publish(busy: true);
    try {
      if (snapshot.step == IdentityVerificationStep.frontReview &&
          !await _commands.send(IdentityVerificationAction.retake)) {
        return false;
      }
      if (!_current(generation, scope, snapshot.id)) return false;
      _photo = null;
      _side = null;
      return true;
    } finally {
      if (_current(generation, scope, snapshot.id)) {
        _publish(error: _protocol.error);
      }
    }
  }

  /// Stop on background without discarding the user's already-reviewed photo.
  /// Pending server media operations become uncertain, retaining exact Retry.
  Future<bool> suspend() async {
    _suspended = true;
    final scope = ref.read(sessionScopeProvider), generation = ++_generation;
    final draft = _protocol.snapshot?.id;
    _commands.pause();
    _publish(busy: true);
    try {
      if (_camera != null) await _camera!.stop();
      if (!ref.mounted ||
          generation != _generation ||
          scope != ref.read(sessionScopeProvider) ||
          draft != _protocol.snapshot?.id) {
        return false;
      }
      _camera = null;
      _publish(error: 'capture_paused');
      return true;
    } on Object {
      if (ref.mounted && generation == _generation) {
        _publish(error: 'camera_cleanup_failed');
      }
      return false;
    }
  }

  /// Read server state before another upload/capture. Reopening a preview still
  /// checks OS permission in open(), and never requests it automatically here.
  Future<bool> resume() async {
    if (!_suspended || state.busy) return false;
    final snapshot = _protocol.snapshot;
    if (snapshot == null) return false;
    final scope = ref.read(sessionScopeProvider), generation = ++_generation;
    _publish(busy: true);
    final refreshed = await _commands.refresh();
    if (!_current(generation, scope, snapshot.id)) return false;
    if (!refreshed) {
      _publish(error: _protocol.error);
      return false;
    }
    _suspended = false;
    _publish();
    return true;
  }

  /// Local capture stops before returning. The route owns server cancellation
  /// and discarding its KYC draft; this method never grants an outcome.
  Future<bool> stop() async {
    final scope = ref.read(sessionScopeProvider), generation = ++_generation;
    final draft = _protocol.snapshot?.id;
    try {
      if (_camera != null) await _camera!.stop();
      if (!ref.mounted ||
          generation != _generation ||
          scope != ref.read(sessionScopeProvider) ||
          draft != _protocol.snapshot?.id) {
        return false;
      }
      _camera = null;
      _photo = null;
      _side = null;
      _publish();
      return true;
    } on Object {
      if (ref.mounted && generation == _generation) {
        _publish(error: 'camera_cleanup_failed');
      }
      return false;
    }
  }
}

final identityDocumentCaptureControllerProvider =
    NotifierProvider<
      IdentityDocumentCaptureController,
      IdentityDocumentCaptureState
    >(IdentityDocumentCaptureController.new);
