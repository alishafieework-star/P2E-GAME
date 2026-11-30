/// Server-owned Home modules that are not game shelves or quests (D-184, D-240).
final class HomeStory {
  const HomeStory({
    required this.id,
    required this.title,
    required this.artwork,
    required this.publisher,
    required this.timeLabel,
    required this.meta,
    required this.description,
    required this.ctaLabel,
    required this.ringSegments,
    this.liveLabel,
  }) : assert(ringSegments > 0);

  final String id, title, publisher, timeLabel, meta, description, ctaLabel;
  final String? liveLabel;
  final int ringSegments;
  final Uri artwork;
}

final class HomeEventSlide {
  const HomeEventSlide({
    required this.id,
    required this.image,
    this.destination,
  });

  final String id;
  final Uri image;

  /// Opaque server key. Null means the slide is not tappable.
  final String? destination;
}

final class HomeSponsoredGame {
  const HomeSponsoredGame({
    required this.id,
    required this.title,
    required this.publisher,
    required this.artwork,
    required this.ratingLabel,
  });

  final String id, title, publisher, ratingLabel;
  final Uri artwork;
}

final class HomeReelItem {
  const HomeReelItem({
    required this.id,
    required this.caption,
    required this.poster,
    required this.gameName,
    required this.studio,
    required this.viewLabel,
    required this.ctaLabel,
    required this.gameArtwork,
  });

  final String id, caption, gameName, studio, viewLabel, ctaLabel;
  final Uri poster, gameArtwork;
}

/// Server status of one day on the Home streak card.
enum HomeStreakDayStatus { missed, done, today, upcoming }

final class HomeStreakDay {
  const HomeStreakDay({
    required this.label,
    required this.dateNumber,
    required this.dateSuffix,
    required this.rewardLabel,
    required this.status,
  });

  final String label, dateNumber, dateSuffix, rewardLabel;
  final HomeStreakDayStatus status;
}

final class HomeStreak {
  const HomeStreak({
    required this.description,
    required this.rewardLabel,
    required this.sheetExplanation,
    required this.days,
    required this.claimAvailable,
  });

  final String description, rewardLabel, sheetExplanation;
  final List<HomeStreakDay> days;
  final bool claimAvailable;
}

final class HomeWhyAd {
  const HomeWhyAd({required this.title, required this.paragraphs});

  final String title;
  final List<String> paragraphs;
}

final class HomeExtras {
  const HomeExtras({
    required this.stories,
    required this.events,
    required this.sponsored,
    required this.reels,
    required this.streak,
    required this.whyAd,
  });

  final List<HomeStory> stories;
  final List<HomeEventSlide> events;
  final List<HomeSponsoredGame> sponsored;
  final List<HomeReelItem> reels;
  final HomeStreak streak;
  final HomeWhyAd whyAd;
}
