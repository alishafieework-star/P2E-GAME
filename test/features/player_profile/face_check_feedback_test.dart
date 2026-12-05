import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/face_check_feedback.dart';

Map<String, Object?> feedback({
  int sequence = 0,
  List<String> accepted = const [],
  String target = 'centre',
  String quality = 'tracking',
  num fraction = .5,
  bool recording = true,
  bool complete = false,
}) => {
  'sessionId': 'server-session',
  'attemptId': 'server-attempt',
  'sequence': sequence,
  'requestedPose': target,
  'quality': quality,
  'ringFraction': fraction,
  'acceptedPoses': accepted,
  'recording': recording,
  'captureComplete': complete,
};

void main() {
  test('a full ring never grants a pose or completes capture', () {
    final packet = FaceCheckFeedback.fromJson(feedback(fraction: 1));
    expect(packet.acceptedPoses, isEmpty);
    expect(packet.captureComplete, isFalse);
    expect(packet.requestedPose, FaceCheckPose.centre);
  });
  test('server centre-left-right advances only from authoritative packets', () {
    final tracker = FaceCheckFeedbackTracker(
      sessionId: 'server-session',
      attemptId: 'server-attempt',
    );
    expect(tracker.latest, isNull);
    for (final packet in [
      feedback(),
      feedback(sequence: 1, accepted: ['centre'], target: 'left'),
      feedback(sequence: 2, accepted: ['centre', 'left'], target: 'right'),
      feedback(
        sequence: 3,
        accepted: ['centre', 'left', 'right'],
        target: 'right',
        quality: 'accepted',
        fraction: 1,
        recording: false,
        complete: true,
      ),
    ]) {
      expect(tracker.accept(FaceCheckFeedback.fromJson(packet)), isTrue);
    }
    expect(tracker.latest!.captureComplete, isTrue);
    // Completing capture does not contain or publish an identity Verified state.
    expect(tracker.latest!.acceptedPoses, FaceCheckPose.values);
  });
  test('quality and ring can regress without granting or retracting an accepted pose', () {
    final tracker = FaceCheckFeedbackTracker(
      sessionId: 'server-session',
      attemptId: 'server-attempt',
    );
    tracker.accept(
      FaceCheckFeedback.fromJson(
        feedback(accepted: ['centre'], target: 'left', fraction: .8),
      ),
    );
    expect(
      tracker.accept(
        FaceCheckFeedback.fromJson(
          feedback(
            sequence: 1,
            accepted: ['centre'],
            target: 'left',
            quality: 'invalid',
            fraction: .1,
          ),
        ),
      ),
      isTrue,
    );
    expect(tracker.latest!.ringFraction, .1);
    expect(tracker.latest!.quality, FaceCheckQuality.invalid);
    expect(tracker.latest!.acceptedPoses, [FaceCheckPose.centre]);
    expect(tracker.latest!.captureComplete, isFalse);
  });
  test('stale sequence, other session/attempt and retraction are ignored', () {
    final tracker = FaceCheckFeedbackTracker(
      sessionId: 'server-session',
      attemptId: 'server-attempt',
    );
    tracker.accept(
      FaceCheckFeedback.fromJson(
        feedback(sequence: 4, accepted: ['centre'], target: 'left'),
      ),
    );
    for (final raw in [
      feedback(sequence: 3),
      feedback(sequence: 4),
      feedback(sequence: 5),
      {...feedback(sequence: 5), 'sessionId': 'another-account-session'},
      {...feedback(sequence: 5), 'attemptId': 'retired-attempt'},
    ]) {
      expect(tracker.accept(FaceCheckFeedback.fromJson(raw)), isFalse);
    }
    expect(tracker.latest!.sequence, 4);
  });
  test('malformed fractions, order, target, enums and premature completion cannot become success', () {
    for (final raw in [
      feedback(fraction: double.nan),
      feedback(fraction: double.infinity),
      feedback(fraction: -.1),
      feedback(fraction: 1.1),
      feedback(accepted: ['left'], target: 'right'),
      feedback(accepted: ['centre', 'centre'], target: 'right'),
      feedback(target: 'left'),
      feedback(quality: 'magic-success'),
      feedback(sequence: -1),
      feedback(complete: true),
      feedback(
        accepted: ['centre', 'left', 'right'],
        target: 'right',
        complete: true,
        recording: true,
      ),
      {...feedback(), 'recording': 'true'},
      {...feedback(), 'sequence': .5},
      {...feedback(), 'sessionId': ''},
    ]) {
      expect(() => FaceCheckFeedback.fromJson(raw), throwsFormatException);
    }
  });
}
