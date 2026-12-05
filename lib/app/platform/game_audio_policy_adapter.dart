import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../shared/platform/game_audio_policy.dart';

// PLATFORM(PE-014): Android ringer events; iOS uses the native audio category.
final class SystemGameAudioPolicyPort implements GameAudioPolicyPort {
  static const _channel = MethodChannel('ir.mci.mygame.p2e/game_audio_policy');
  static const _events = EventChannel('ir.mci.mygame.p2e/game_audio_silent');
  late final Stream<bool> _silent = _events.receiveBroadcastStream().map((
    event,
  ) {
    if (event is! bool) throw StateError('Invalid native audio policy event');
    return event;
  });

  // PLATFORM(PE-014): the pinned plugin implements background audio on Android.
  @override
  bool get supportsBackground =>
      defaultTargetPlatform == TargetPlatform.android;
  @override
  Stream<bool> get silentChanges =>
      defaultTargetPlatform == TargetPlatform.android
      ? _silent
      : const Stream.empty();
  @override
  Future<bool> configure(String stage, {required bool muteWhenSilent}) async {
    final result = await _channel.invokeMethod<Object?>('configure', {
      'stage': stage,
      'muteWhenSilent': muteWhenSilent,
    });
    if (result is! bool) throw StateError('Native audio policy not confirmed');
    return result;
  }

  @override
  Future<void> release(String stage) =>
      _channel.invokeMethod<void>('release', stage);
}
