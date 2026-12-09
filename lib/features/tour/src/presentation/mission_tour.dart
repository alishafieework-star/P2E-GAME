import 'package:flutter/material.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/tour/tour_replay.dart';

import 'guided_page_tour.dart';
import 'page_tour_plan.dart';

import 'package:mygame_p2e/features/tour/src/presentation/tokens/generated/mission_tours.g.dart';

/// D-225 first-visit behavior. Only the six-step Hub packet is implemented here.
class MissionHubTour extends StatelessWidget {
  const MissionHubTour({
    super.key,
    required this.child,
    this.contentReady = true,
  });

  final Widget child;
  final bool contentReady;

  @override
  Widget build(BuildContext context) => GuidedPageTour(
    plan: const PageTourPlan(
      id: 'hub',
      preferenceNamespace: 'missionTour',
      elementPrefix: 'tour.missions',
      replayPage: ReplayTourPage.missionHub,
      routePath: AppLocations.missions,
      sources: MissionTourSources.hub,
      stops: missionHubTourStops,
    ),
    contentReady: contentReady,
    child: child,
  );
}

List<PageTourStop> missionHubTourStops(AppLocalizations strings) {
  final copy = [
    // D-228: teach the retained Shop destination; preserve source wording in facts.
    (strings.missionHubTourStep1Title, strings.missionHubTourStep1Body),
    (strings.missionHubTourStep2Title, strings.missionHubTourStep2Body),
    (strings.missionHubTourStep3Title, strings.missionHubTourStep3Body),
    (strings.missionHubTourStep4Title, strings.missionHubTourStep4Body),
    (strings.missionHubTourStep5Title, strings.missionHubTourStep5Body),
    (strings.missionHubTourStep6Title, strings.missionHubTourStep6Body),
  ];
  return [
    for (var index = 0; index < copy.length; index++)
      (MissionTourSources.hub[index].target, copy[index].$1, copy[index].$2),
  ];
}
