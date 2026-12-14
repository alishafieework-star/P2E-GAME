/// Server-owned Home modules that are not game shelves or quests (D-184, D-240).
final class HomeStory {
  const HomeStory({
    required this.id,
    this.segment = 0,
    this.serverId,
    required this.title,
    required this.artwork,
    required this.publisher,
    required this.timeLabel,
    required this.meta,
    required this.description,
    required this.ctaLabel,
    required this.ringSegments,
    this.liveLabel,
    this.headline,
  }) : assert(ringSegments > 0);

  final String id, title, publisher, timeLabel, meta, description, ctaLabel;

  /// Position inside its ring, and the server id to report as opened.
  final int segment;
  final int? serverId;

  /// Viewer title when it differs from the ring label. Null uses [title].
  final String? headline;
  final String? liveLabel;
  final int ringSegments;
  final Uri artwork;
}

final class HomeEventSlide {
  const HomeEventSlide({
    required this.id,
    required this.image,
    this.destination,
    this.displayFor,
  });

  final String id;
  final Uri image;

  /// Server-owned dwell time before the slider advances (D-453). Null lets the
  /// client use its provisional default.
  final Duration? displayFor;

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
    required this.likeLabel,
    required this.commentLabel,
    required this.played,
    required this.ctaLabel,
    this.gameArtwork,
  }) : assert(played >= 0 && played <= 1);

  final String id, caption, gameName, studio, viewLabel, ctaLabel;
  final String likeLabel, commentLabel;

  /// Read-only share of the progress track already played. There is no video.
  final double played;
  final Uri poster;

  /// Null when the server sends no game icon.
  final Uri? gameArtwork;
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
