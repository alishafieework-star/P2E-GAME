import 'package:mygame_p2e/features/tour/src/presentation/tokens/generated/mission_tours.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';

/// Target kinds of the guided tours. Each sets the grey frame radius of the
/// shared Master focus ring (`TourSpotlight`, D-403).
enum GamesTourFocusShape { section, compactCard, control }

extension GamesTourFocusRadius on GamesTourFocusShape {
  double get greyRadius => switch (this) {
    GamesTourFocusShape.section => GamesComponentMetrics.tourFocusGreyRadius,
    GamesTourFocusShape.compactCard => GamesComponentMetrics.tourCardGreyRadius,
    GamesTourFocusShape.control => MissionTourSources.historyFocusGreyRadius,
  };
}
