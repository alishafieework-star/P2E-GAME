import 'models.dart';

enum GamesModuleKind {
  hero,
  compact,
  paged,
  sponsored,
  charts,
  reels,
  studios,
  sponsoredStudios,
}

typedef GamesAction = ({String kind, String id, String label});
typedef GamesAdExplanation = ({
  String title,
  String label,
  String confirm,
  List<String> reasons,
});

typedef CatalogAndroidPackage = ({String name, int versionCode, int? fileSize});

typedef CatalogGame = ({
  GameSummary game,
  GamesAction action,
  bool instant,
  String? actionCaption,
  int? installSizeBytes,
  String? chartCategory,
  bool sampleInstalled,
  CatalogAndroidPackage? androidPackage,
});

enum CatalogStudioVariant { iconRow, labeledRow, singleGame, sponsored }

typedef CatalogStudioCard = ({
  String id,
  String studioId,
  CatalogStudioVariant variant,
  Uri? cover,
  String? badgeIcon,
  List<String> games,
  GamesAction? action,
});

typedef CatalogGameAd = ({
  String id,
  String gameId,
  Uri image,
  String title,
  String detail,
  String? badgeLabel,
  String? badgeIcon,
  GamesAction? action,
});

typedef GamesModule = ({
  String id,
  GamesModuleKind kind,
  String title,
  List<String> items,
  List<CatalogGameAd> ads,
  List<CatalogStudioCard> studioCards,
  Map<String, int> ranks,
  GamesAction? action,
  ({Uri background, Uri? foreground, ArtworkBox? box})? artwork,
});

typedef CatalogStudio = ({
  String id,
  String name,
  String tagline,
  Uri logo,
  Uri cover,
  Uri? wallpaper,
  String? summary,
  bool verified,
  List<String> games,
  GamesAction action,
  List<({String label, String value, String? icon})> stats,
  ({String title, String description, String? activeDescription})? perk,
  List<StudioFeatureItem> features,
  List<StudioCatalogSection> sections,
});

enum StudioSectionKind {
  events,
  games,
  popular,
  perk,
  news,
  comingSoon,
  otherStudios,
}

typedef StudioCatalogSection = ({
  String id,
  StudioSectionKind kind,
  String? title,
  List<String> items,
  List<CatalogStudioCard> studioCards,
});

enum StudioFeatureKind { event, news, comingSoon }

typedef StudioFeatureItem = ({
  String id,
  StudioFeatureKind kind,
  String title,
  String timing,
  String? tag,
  String? tagTone,
  String? titleNote,
  String? rewardDetail,
  bool live,
  String? gameId,
  Uri artwork,
  int reward,
  GamesAction? action,
});

typedef CatalogReel = ({
  String id,
  String gameId,
  String? title,
  String caption,
  String? description,
  Uri poster,
  Uri media,
  int views,
  int? likes,
  int? comments,
  GamesAction action,
  GamesAction? gameAction,
});

typedef CatalogChart = ({
  String id,
  String title,
  List<String> items,
  List<String>? preview,
  Map<String, int> ranks,
});

typedef CatalogSearch = ({
  GamesModule? sponsored,
  List<({String id, String gameId, int rank})> suggestions,
  List<
    ({
      String id,
      String title,
      List<String> items,
      String? icon,
      String? palette,
    })
  >
  categories,
  Set<String> sponsoredResults,
});

typedef GamesCatalog = ({
  List<GamesModule> modules,
  Map<String, CatalogGame> games,
  Map<String, CatalogStudio> studios,
  Map<String, CatalogReel> reels,
  Map<String, GamesAction> chrome,
  List<CatalogChart> charts,
  CatalogSearch search,
  String chartsDescription,
  String adLabel,
  Map<String, GamesAdExplanation> adExplanations,
});

/// The Reel destination is available from tiles only.
GamesAction? gamesModuleHeaderAction(GamesModule module) =>
    module.kind == GamesModuleKind.reels ? null : module.action;

GamesAdExplanation? gamesAdExplanation(
  GamesCatalog catalog,
  GamesAction? action,
) => action?.kind == 'whyAd' ? catalog.adExplanations[action!.id] : null;

abstract interface class GamesCatalogRepository {
  Future<GamesCatalog> load(String language);
}
