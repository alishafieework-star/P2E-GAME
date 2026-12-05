import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/session/session.dart';
import '../domain/face_check_feedback.dart';
import '../domain/identity_verification.dart';

final identityVerificationGatewayProvider =
    Provider<IdentityVerificationGateway?>((_) => null);

final class IdentityVerificationState {
  const IdentityVerificationState({
    this.options,
    this.snapshot,
    this.busy = false,
    this.error,
    this.operationUncertain = false,
  });
  final IdentityVerificationOptions? options;
  final IdentityVerificationSnapshot? snapshot;
  final bool busy, operationUncertain;
  final String? error;
}

class IdentityVerificationController
    extends Notifier<IdentityVerificationState> {
  int _generation = 0;
  IdentityVerificationRequest? _request;
  String? _startNonce;
  ({
    String session,
    IdentityVerificationAction action,
    int revision,
    String nonce,
    Map<String, Object?> values,
  })?
  _pending;
  FaceCheckFeedbackTracker? _feedback;
  @override
  IdentityVerificationState build() {
    ref.watch(sessionScopeProvider);
    ref.watch(sessionControllerProvider);
    ref.watch(identityVerificationGatewayProvider);
    _generation++;
    _pending = null;
    _startNonce = null;
    _feedback = null;
    ref.onDispose(() => _request?.cancel());
    return const IdentityVerificationState();
  }

  IdentityVerificationGateway? get _gateway =>
      ref.read(sessionControllerProvider) == SessionStatus.signedIn
      ? ref.read(identityVerificationGatewayProvider)
      : null;
  bool _current(int generation, SessionScope scope) =>
      ref.mounted &&
      generation == _generation &&
      scope == ref.read(sessionScopeProvider) &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn;
  String _nonce() {
    final random = Random.secure();
    return base64UrlEncode(List.generate(24, (_) => random.nextInt(256)))
        .replaceAll('=', '');
  }

  IdentityVerificationRequest _next() {
    _request?.cancel();
    return _request = IdentityVerificationRequest();
  }

  IdentityVerificationState _copy({
    IdentityVerificationOptions? options,
    IdentityVerificationSnapshot? snapshot,
    bool busy = false,
    String? error,
    bool? uncertain,
  }) => IdentityVerificationState(
    options: options ?? state.options,
    snapshot: snapshot ?? state.snapshot,
    busy: busy,
    error: error,
    operationUncertain: uncertain ?? state.operationUncertain,
  );

  Future<bool> load() async {
    if (state.busy || state.operationUncertain) return false;
    final gateway = _gateway;
    if (gateway == null) return false;
    final scope = ref.read(sessionScopeProvider), generation = ++_generation;
    state = _copy(busy: true);
    try {
      final options = await gateway.options(_next());
      if (!_current(generation, scope)) return false;
      state = _copy(options: options);
      return true;
    } on Object {
      if (_current(generation, scope)) state = _copy(error: 'request_failed');
      return false;
    }
  }

  Future<bool> start() async {
    if (state.busy || _pending != null) return false;
    if (state.options == null && !await load()) return false;
    final gateway = _gateway;
    if (gateway == null) return false;
    final scope = ref.read(sessionScopeProvider), generation = ++_generation;
    _startNonce ??= _nonce();
    state = _copy(busy: true);
    try {
      final snapshot = await gateway.start(_startNonce!, _next());
      if (!_current(generation, scope)) return false;
      _validate(snapshot, scope, newDraft: true);
      _startNonce = null;
      state = _copy(snapshot: snapshot, uncertain: false);
      return true;
    } on Object catch (error) {
      if (!_current(generation, scope)) return false;
      final known = error is IdentityVerificationFailure;
      if (known) _startNonce = null;
      state = _copy(
        error: known ? error.code : 'request_failed',
        uncertain: !known,
      );
      return false;
    }
  }

  void _validate(
    IdentityVerificationSnapshot next,
    SessionScope scope, {
    bool newDraft = false,
  }) {
    if (next.userId != scope.userId ||
        (!newDraft && state.snapshot?.id != next.id)) {
      throw const FormatException('Foreign identity snapshot');
    }
    if (newDraft) {
      _feedback = FaceCheckFeedbackTracker(
        sessionId: next.id,
        attemptId: next.attemptId,
      );
    }
    final tracker = _feedback;
    if (tracker != null && tracker.attemptId != next.attemptId) {
      throw const FormatException('Foreign identity attempt');
    }
    final packet = next.feedback, previous = tracker?.latest;
    if (packet != null && tracker != null && !tracker.accept(packet)) {
      final same =
          previous != null &&
          packet.sequence == previous.sequence &&
          packet.quality == previous.quality &&
          packet.ringFraction == previous.ringFraction &&
          packet.requestedPose == previous.requestedPose &&
          packet.recording == previous.recording &&
          packet.captureComplete == previous.captureComplete &&
          packet.reasonCode == previous.reasonCode &&
          packet.acceptedPoses.length == previous.acceptedPoses.length &&
          packet.acceptedPoses.indexed.every(
            (p) => p.$2 == previous.acceptedPoses[p.$1],
          );
      if (!same) {
        throw const FormatException('Stale or invalid identity feedback');
      }
    }
  }

  Future<bool> send(
    IdentityVerificationAction action, [
    Map<String, Object?> values = const {},
  ]) async {
    if (state.busy || state.operationUncertain || _pending != null) {
      return false;
    }
    final snapshot = state.snapshot;
    if (snapshot == null) return false;
    // Immutable JSON snapshot owns retries, including sensitive media/input.
    // It remains in memory only and is never logged or cached.
    _pending = (
      session: snapshot.id,
      action: action,
      revision: snapshot.revision,
      nonce: _nonce(),
      values: Map<String, Object?>.from(jsonDecode(jsonEncode(values)) as Map),
    );
    return _sendPending();
  }

  Future<bool> retry() => _pending != null ? _sendPending() : start();
  Future<bool> _sendPending() async {
    final gateway = _gateway, pending = _pending;
    if (state.busy || gateway == null || pending == null) return false;
    final scope = ref.read(sessionScopeProvider), generation = ++_generation;
    state = _copy(busy: true);
    try {
      final snapshot = await gateway.command(
        pending.session,
        pending.action.wire,
        pending.revision,
        pending.nonce,
        pending.values,
        _next(),
      );
      if (!_current(generation, scope)) return false;
      final before = state.snapshot;
      if (before == null || snapshot.revision >= before.revision) {
        _validate(snapshot, scope);
        state = _copy(snapshot: snapshot, uncertain: false);
      } else {
        // A replay cannot rewind a newer authoritative resume snapshot.
        state = _copy(uncertain: false);
      }
      _pending = null;
      return true;
    } on Object catch (error) {
      if (!_current(generation, scope)) return false;
      final known = error is IdentityVerificationFailure;
      if (known) _pending = null;
      state = _copy(
        error: known ? error.code : 'request_failed',
        uncertain: !known,
      );
      return false;
    }
  }

  Future<bool> refresh() async {
    if (state.busy) return false;
    final gateway = _gateway, id = state.snapshot?.id;
    if (gateway == null || id == null) return false;
    final scope = ref.read(sessionScopeProvider), generation = ++_generation;
    state = _copy(busy: true);
    try {
      final snapshot = await gateway.fetch(id, _next());
      if (!_current(generation, scope)) return false;
      if (snapshot.revision < state.snapshot!.revision) {
        state = _copy(error: 'stale_snapshot');
        return false;
      }
      _validate(snapshot, scope);
      state = _copy(snapshot: snapshot);
      return true;
    } on Object catch (error) {
      if (_current(generation, scope)) {
        state = _copy(
          error: error is IdentityVerificationFailure
              ? error.code
              : 'request_failed',
        );
      }
      return false;
    }
  }

  void pause() {
    if (!ref.mounted) return;
    _request?.cancel();
    _generation++;
    state = _copy(
      error: 'capture_paused',
      uncertain: _pending != null || _startNonce != null,
    );
  }

  void discard() {
    if (!ref.mounted) return;
    _request?.cancel();
    _generation++;
    _pending = null;
    _startNonce = null;
    _feedback = null;
    state = const IdentityVerificationState();
  }
}

final identityVerificationControllerProvider =
    NotifierProvider<IdentityVerificationController, IdentityVerificationState>(
      IdentityVerificationController.new,
    );
