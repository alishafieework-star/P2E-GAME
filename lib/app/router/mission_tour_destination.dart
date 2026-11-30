import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/missions/missions.dart';
import '../../features/tour/tour.dart';

/// Wraps the shell so the source Tour also covers its Navigator and system inset.
class MissionTourDestination extends ConsumerWidget {
  const MissionTourDestination({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(missionPageProvider('mission'));
    return MissionHubTour(
      contentReady: state.hasValue && !state.isLoading && !state.hasError,
      child: child,
    );
  }
}
