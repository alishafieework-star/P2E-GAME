typedef PlayMilestone = ({String id, String title, int minutes});
typedef GameAchievements = ({int earned, int total});

final class GamePlayProgress {
  const GamePlayProgress({
    required this.minutesPlayed,
    required this.milestones,
    this.achievements,
  });

  final int minutesPlayed;
  final List<PlayMilestone> milestones;
  final GameAchievements? achievements;

  PlayMilestone get level =>
      milestones.lastWhere((item) => item.minutes <= minutesPlayed);

  PlayMilestone? get nextLevel =>
      milestones.where((item) => item.minutes > minutesPlayed).firstOrNull;

  double get levelFraction {
    final next = nextLevel;
    if (next == null) return 1;
    final start = level.minutes;
    return (minutesPlayed - start) / (next.minutes - start);
  }
}

abstract interface class GamePlayProgressRepository {
  Future<GamePlayProgress?> load({
    required String gameId,
    required String language,
  });
}
