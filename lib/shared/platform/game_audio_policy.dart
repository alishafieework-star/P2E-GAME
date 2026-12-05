import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Native session policy, isolated from game presentation and phone volume.
abstract interface class GameAudioPolicyPort {
  bool get supportsBackground;
  Stream<bool> get silentChanges;
  Future<bool> configure(String stage, {required bool muteWhenSilent});
  Future<void> release(String stage);
}

final class _NeutralGameAudioPolicy implements GameAudioPolicyPort {
  @override
  bool get supportsBackground => true;
  @override
  Stream<bool> get silentChanges => const Stream.empty();
  @override
  Future<bool> configure(String stage, {required bool muteWhenSilent}) async =>
      false;
  @override
  Future<void> release(String stage) async {}
}

/// Isolated hosts are neutral; product bootstrap always supplies the native port.
final gameAudioPolicyPortProvider = Provider<GameAudioPolicyPort>(
  (_) => _NeutralGameAudioPolicy(),
);
