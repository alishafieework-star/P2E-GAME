import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';

import '../domain/mission_flow.dart';

/// The app replaces this with the HTML5 or installer adapter.
final missionLaunchPortProvider = Provider<MissionLaunchPort>(
  (ref) => const UnwiredMissionLaunch(),
);

final class UnwiredMissionLaunch implements MissionLaunchPort {
  const UnwiredMissionLaunch();

  @override
  Future<void> launch({required String targetId, required String kind}) async {
    throw const BusinessFailure('launch_unavailable');
  }
}
