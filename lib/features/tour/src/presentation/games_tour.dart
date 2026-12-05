import 'package:flutter/material.dart';

import 'games_tour_steps.dart';
import 'guided_page_tour.dart';
import 'page_tour_plan.dart';

export 'guided_page_tour.dart' show gamesTourAccountProvider;
export 'widgets/games_tour_spotlight.dart' show GamesTourSpotlight;

/// Existing Games API and persisted preference keys remain stable.
class GamesTour extends StatelessWidget {
  const GamesTour({
    super.key,
    required this.page,
    required this.child,
    this.contentReady = true,
  });

  final GamesTourPage page;
  final Widget child;
  final bool contentReady;

  @override
  Widget build(BuildContext context) => GuidedPageTour(
    plan: PageTourPlan(
      id: page.name,
      preferenceNamespace: 'gamesTour',
      elementPrefix: 'tour.games',
      replayPage: page.replayPage,
      routePath: page == GamesTourPage.games ? '/games' : null,
      wide: page == GamesTourPage.games || page == GamesTourPage.studio,
      compactProgress: page == GamesTourPage.games,
      compactFocusStep: page == GamesTourPage.games ? 4 : null,
      stops: (strings) => gamesTourStops(page, strings),
    ),
    contentReady: contentReady,
    child: child,
  );
}
