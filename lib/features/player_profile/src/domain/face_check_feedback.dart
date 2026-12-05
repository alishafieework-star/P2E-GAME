/// Owner brief D-315: physical user directions, independent of preview mirroring.
enum FaceCheckPose { centre, left, right }

enum FaceCheckQuality { invalid, adjusting, tracking, accepted }

/// Strict temporary server feedback contract. Decoding validates data only;
/// it never analyzes a face, authorizes identity or fabricates acceptance.
final class FaceCheckFeedback {
  FaceCheckFeedback._({
    required this.sessionId,
    required this.attemptId,
    required this.sequence,
    required this.requestedPose,
    required this.quality,
    required this.ringFraction,
    required this.acceptedPoses,
    required this.recording,
    required this.captureComplete,
    this.reasonCode,
  });
  final String sessionId, attemptId;
  final int sequence;
  final FaceCheckPose requestedPose;
  final FaceCheckQuality quality;
  final double ringFraction;
  final List<FaceCheckPose> acceptedPoses;
  final bool recording, captureComplete;
  final String? reasonCode;

  factory FaceCheckFeedback.fromJson(Object? json) {
    if (json is! Map) throw const FormatException('Invalid face feedback');
    String id(String key) {
      final value = json[key];
      if (value is! String || value.isEmpty || value.length > 256) {
        throw FormatException('Invalid face feedback $key');
      }
      return value;
    }

    final session = id('sessionId'), attempt = id('attemptId');
    final sequence = json['sequence'], fraction = json['ringFraction'];
    final rawPoses = json['acceptedPoses'];
    if (sequence is! int ||
        sequence < 0 ||
        fraction is! num ||
        !fraction.isFinite ||
        fraction < 0 ||
        fraction > 1 ||
        rawPoses is! List ||
        rawPoses.length > 3 ||
        json['recording'] is! bool ||
        json['captureComplete'] is! bool) {
      throw const FormatException('Invalid face feedback fields');
    }
    T value<T extends Enum>(Iterable<T> values, Object? raw) {
      final matches = values.where((entry) => entry.name == raw);
      if (matches.length != 1) {
        throw const FormatException('Unsupported face feedback value');
      }
      return matches.single;
    }

    final poses = [
      for (final raw in rawPoses) value(FaceCheckPose.values, raw),
    ];
    for (var i = 0; i < poses.length; i++) {
      if (poses[i] != FaceCheckPose.values[i]) {
        throw const FormatException('Invalid face pose order');
      }
    }
    final target = value(FaceCheckPose.values, json['requestedPose']);
    final expected = FaceCheckPose.values[poses.length < 3 ? poses.length : 2];
    if (target != expected ||
        (json['captureComplete'] == true &&
            (poses.length != 3 || json['recording'] == true))) {
      throw const FormatException('Inconsistent face protocol state');
    }
    final reason = json['reasonCode'];
    if (reason != null &&
        (reason is! String || reason.isEmpty || reason.length > 128)) {
      throw const FormatException('Invalid face feedback reason');
    }
    return FaceCheckFeedback._(
      sessionId: session,
      attemptId: attempt,
      sequence: sequence,
      requestedPose: target,
      quality: value(FaceCheckQuality.values, json['quality']),
      ringFraction: fraction.toDouble(),
      acceptedPoses: List.unmodifiable(poses),
      recording: json['recording'] as bool,
      captureComplete: json['captureComplete'] as bool,
      reasonCode: reason as String?,
    );
  }
}

/// A fresh server attempt needs a fresh tracker. No clock, pose detector or
/// animation completion callback can advance this authoritative feedback.
final class FaceCheckFeedbackTracker {
  FaceCheckFeedbackTracker({required this.sessionId, required this.attemptId});
  final String sessionId, attemptId;
  FaceCheckFeedback? _latest;
  FaceCheckFeedback? get latest => _latest;
  bool accept(FaceCheckFeedback packet) {
    final previous = _latest;
    if (packet.sessionId != sessionId ||
        packet.attemptId != attemptId ||
        (previous != null && packet.sequence <= previous.sequence)) {
      return false;
    }
    // Retraction/restart requires a fresh attempt; live quality and ring fill
    // may still worsen freely inside an existing attempt.
    if (previous != null &&
        (packet.acceptedPoses.length < previous.acceptedPoses.length ||
            (previous.captureComplete && !packet.captureComplete))) {
      return false;
    }
    _latest = packet;
    return true;
  }
}
