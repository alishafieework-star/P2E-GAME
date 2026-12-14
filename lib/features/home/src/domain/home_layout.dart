/// The server-driven Home (D-495): which modules, in which order, drawn how.
library;

enum HomeSource {
  stories,
  banners,
  eventReels,
  dailyStreak,
  missionQuest,
  tagBlock,
}

enum TagLayout { row, carousel, ranked }

enum TagCard { game, sponsored, expand, reel, rank }

enum SkeletonShape { stories, banner, row, carousel, ranked, streak, quest }

final class HomeSkeletonSpec {
  const HomeSkeletonSpec(this.shape, {this.card, this.count = 1});

  final SkeletonShape shape;
  final TagCard? card;
  final int count;
}

/// What «View All» opens. No value hides the link.
sealed class HomeViewAll {
  const HomeViewAll();
}

final class HomeInfoSheet extends HomeViewAll {
  const HomeInfoSheet({required this.title, required this.items});

  final String title;
  final List<HomeInfoItem> items;
}

final class HomeGamesTab extends HomeViewAll {
  const HomeGamesTab();
}

final class HomeMissionsTab extends HomeViewAll {
  const HomeMissionsTab();
}

final class HomeReelViewer extends HomeViewAll {
  const HomeReelViewer(this.seconds);

  final int seconds;
}

/// [icon] is the server's Material Symbols name; [color] is `0xAARRGGBB`, or
/// null when the server value is not a `#RRGGBB` colour.
final class HomeInfoItem {
  const HomeInfoItem({required this.text, required this.icon, this.color});

  final String text, icon;
  final int? color;
}

final class HomeSection {
  const HomeSection({
    required this.key,
    required this.source,
    required this.request,
    required this.skeleton,
    this.title,
    this.layout,
    this.card,
    this.viewAll,
  });

  /// Stable within one layout version only.
  final String key;
  final HomeSource source;
  final String request;
  final HomeSkeletonSpec skeleton;
  final String? title;
  final TagLayout? layout;
  final TagCard? card;
  final HomeViewAll? viewAll;

  @override
  bool operator ==(Object other) =>
      other is HomeSection &&
      other.key == key &&
      other.request == request &&
      other.source == source;

  @override
  int get hashCode => Object.hash(key, request, source);
}

final class HomeLayout {
  const HomeLayout({required this.version, required this.sections});

  final int version;
  final List<HomeSection> sections;
}

// Section payloads ---------------------------------------------------------

sealed class HomeSectionData {
  const HomeSectionData();

  /// An empty section is hidden.
  bool get isEmpty;
}

/// One circle of the story row with its stories, oldest first.
final class HomeStoryGroup {
  const HomeStoryGroup({
    required this.id,
    required this.name,
    required this.advertising,
    required this.stories,
    this.logo,
  });

  final String id, name;
  final bool advertising;
  final Uri? logo;
  final List<HomeStoryItem> stories;

  int get openedCount => stories.where((story) => story.opened).length;

  /// The viewer starts at the first unopened story, else the first.
  HomeStoryItem get start =>
      stories.firstWhere((story) => !story.opened, orElse: () => stories.first);
}

enum HomeStoryTarget { none, game, campaign, studio }

final class HomeStoryItem {
  const HomeStoryItem({
    required this.id,
    required this.title,
    required this.text,
    required this.image,
    required this.target,
    required this.opened,
    this.targetId,
    this.publishedAt,
    this.active = false,
    this.campaignEndsAt,
  });

  final int id;
  final String title, text;
  final Uri image;
  final HomeStoryTarget target;
  final int? targetId;
  final bool opened, active;
  final DateTime? publishedAt, campaignEndsAt;
}

final class HomeStoriesData extends HomeSectionData {
  const HomeStoriesData(this.groups);

  final List<HomeStoryGroup> groups;

  @override
  bool get isEmpty => groups.isEmpty;
}

enum HomeLinkKind { none, external, game, campaign, mission }

final class HomeBanner {
  const HomeBanner({
    required this.id,
    required this.image,
    required this.linkKind,
    this.label,
    this.url,
    this.targetId,
  });

  final String id;
  final Uri image;
  final HomeLinkKind linkKind;
  final String? label;

  /// Https only, for [HomeLinkKind.external].
  final Uri? url;
  final int? targetId;
}

final class HomeBannersData extends HomeSectionData {
  const HomeBannersData(this.banners);

  final List<HomeBanner> banners;

  @override
  bool get isEmpty => banners.isEmpty;
}

final class HomeReelEntry {
  const HomeReelEntry({
    required this.id,
    required this.caption,
    required this.gameName,
    required this.studio,
    required this.poster,
    required this.views,
    required this.likes,
    required this.shares,
    required this.liked,
    required this.saved,
    required this.button,
    this.link,
  });

  final int id;
  final String caption, gameName, studio;

  /// D-498 kind B: the server's CTA label, or null for the ARB default.
  final String? button;
  final Uri poster;
  final int views, likes, shares;
  final bool liked, saved;
  final String? link;
}

final class HomeReelsData extends HomeSectionData {
  const HomeReelsData(this.reels);

  final List<HomeReelEntry> reels;

  @override
  bool get isEmpty => reels.isEmpty;
}

/// Server day state: 1 claimed, 2 today, 3 coming.
enum HomeStreakState { claimed, today, coming }

final class HomeStreakEntry {
  const HomeStreakEntry({
    required this.day,
    required this.coins,
    required this.state,
    required this.line,
  });

  final int day, coins;
  final HomeStreakState state;
  final String line;
}

final class HomeStreakData extends HomeSectionData {
  const HomeStreakData({
    required this.enabled,
    required this.today,
    required this.dayNumber,
    required this.claimedToday,
    required this.claimPending,
    required this.todayCoins,
    required this.showPopup,
    required this.days,
    required this.title,
    required this.line,
    required this.secondsToNextDay,
    this.restartedText,
  });

  final bool enabled, claimedToday, claimPending, showPopup;

  /// The server's Tehran day.
  final DateTime today;
  final int dayNumber, todayCoins, secondsToNextDay;
  final List<HomeStreakEntry> days;

  /// D-498 kind B: the server's title, or null for the ARB default.
  final String? title;
  final String line;
  final String? restartedText;

  /// A claim can be sent: the card is on and today is not yet paid.
  bool get canClaim => enabled && !claimedToday;

  @override
  bool get isEmpty => days.isEmpty;
}

final class HomeClaimResult {
  const HomeClaimResult({
    required this.coins,
    required this.title,
    required this.line,
    required this.replayed,
  });

  final int coins;
  final String title, line;
  final bool replayed;
}

enum HomeQuestState { notStarted, inProgress, completed }

final class HomeQuestStep {
  const HomeQuestStep({
    required this.rewardPoints,
    required this.completed,
    required this.locked,
  });

  final int rewardPoints;
  final bool completed, locked;
}

final class HomeQuestData extends HomeSectionData {
  const HomeQuestData({
    required this.id,
    required this.title,
    required this.state,
    required this.steps,
    required this.completedSteps,
    required this.totalPoints,
    this.gameName,
    this.gameId,
    this.endsAt,
  });

  const HomeQuestData.none()
    : id = 0,
      title = '',
      state = HomeQuestState.notStarted,
      steps = const [],
      completedSteps = 0,
      totalPoints = 0,
      gameName = null,
      gameId = null,
      endsAt = null;

  final int id;
  final String title;
  final HomeQuestState state;
  final List<HomeQuestStep> steps;
  final int completedSteps, totalPoints;
  final String? gameName;
  final int? gameId;

  /// Null means the quest has no end: no countdown.
  final DateTime? endsAt;

  @override
  bool get isEmpty => id == 0 || steps.isEmpty;
}

final class HomeTagGame {
  const HomeTagGame({
    required this.id,
    required this.title,
    required this.rank,
    this.studio,
    this.category,
    this.icon,
    this.cover,
    this.rating,
    this.hasInAppPurchases = false,
  });

  final int id, rank;
  final String title;
  final String? studio, category;
  final Uri? icon, cover;

  /// Null when the game has no rating yet.
  final double? rating;
  final bool hasInAppPurchases;
}

final class HomeTagData extends HomeSectionData {
  const HomeTagData(this.games);

  final List<HomeTagGame> games;

  @override
  bool get isEmpty => games.isEmpty;
}
