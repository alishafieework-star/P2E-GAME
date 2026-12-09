import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/formatting/quantities.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/navigation/push_once.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:mygame_p2e/shared/tour/tour_layout_scope.dart';
import 'package:mygame_p2e/shared/widgets/collection_section.dart';
import 'package:mygame_p2e/shared/widgets/game_info_row.dart';
import 'package:mygame_p2e/shared/widgets/player_avatar.dart';
import 'package:mygame_p2e/shared/widgets/reel_card.dart';
import 'package:mygame_p2e/shared/widgets/sponsored_game_card.dart';
import 'package:mygame_p2e/shared/widgets/section_error.dart';
import 'package:p2e_design_system/design_system.dart';

import '../domain/games_catalog.dart';
import 'details/widgets/game_surface.dart';
import 'details/widgets/studio_card.dart';
import 'game_details_providers.dart';
import 'game_labels.dart';
import 'games_catalog_providers.dart';
import 'games_destinations.dart' show GamesBookmarksScreen;
import 'games_navigation.dart';

import 'package:mygame_p2e/shared/widgets/ad_explanation_content.dart';

import 'widgets/game_action_row.dart';
import 'widgets/games_item_parts.dart';
import 'widgets/games_search_icon.dart';

import 'package:mygame_p2e/shared/widgets/game_compact_card.dart';

import 'widgets/game_expand_card.dart';
import 'widgets/games_filter_options.dart';
import 'widgets/home_hero_banner.dart';

class GamesTabScreen extends ConsumerWidget {
  const GamesTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => GamesCatalogContent(
    home: true,
    builder: (context, catalog) => [
      for (final (index, module) in catalog.modules.indexed)
        _GamesSection(
          key: ValueKey(module.id),
          module: module,
          catalog: catalog,
          header: index == 0 && _hasLeadingHero(catalog)
              ? _GamesBar(catalog: catalog)
              : null,
        ),
      if (catalog.chrome['bookmarkPreview'] case final action?)
        AppButton(
          elementId: 'games.bookmarks.preview',
          label: action.label,
          onPressed: gamesAction(context, catalog, action),
        ),
    ],
  );
}

bool _hasLeadingHero(GamesCatalog catalog) {
  final first = catalog.modules.firstOrNull;
  return first != null &&
      first.kind == GamesModuleKind.hero &&
      first.items.any(catalog.games.containsKey);
}

typedef GamesSectionsBuilder = List<Widget> Function(
  BuildContext context,
  GamesCatalog catalog,
);

class GamesCatalogContent extends ConsumerWidget {
  const GamesCatalogContent({
    super.key,
    required this.builder,
    this.home = false,
    this.header,
    this.surfaceRole,
    this.backdrop,
    this.loading,
  });

  final GamesSectionsBuilder builder;
  final bool home;
  final Widget? header;
  final ThemedRole? surfaceRole;
  final ImageProvider? backdrop;
  final Widget? loading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).languageCode;
    final feed = ref.watch(gamesCatalogProvider(locale));
    final strings = AppLocalizations.of(context);
    final catalog = feed.value;
    final canvas =
        surfaceRole?.resolve(context) ??
        Theme.of(context).scaffoldBackgroundColor;
    final page = Material(
      color: backdrop == null ? canvas : canvas.withValues(alpha: 0),
      child: SafeArea(
        bottom: !home,
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AdaptiveTokens.contentMaxWidth,
            ),
            child: Column(
              children: [
                if (home && catalog != null && !_hasLeadingHero(catalog))
                  _GamesBar(catalog: catalog),
                ?header,
                Expanded(
                  child: catalog != null
                      ? CustomScrollView(
                          scrollCacheExtent: TourLayoutScope.cacheExtentOf(
                            context,
                          ),
                          key: PageStorageKey(
                            home
                                ? 'games.page'
                                : GoRouterState.of(context).uri.path,
                          ),
                          slivers: [
                            SliverList.list(
                              children: builder(context, catalog),
                            ),
                            if (home && catalog.modules.isEmpty)
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: Center(
                                  child: Text(strings.gamesEmptyCatalog),
                                ),
                              ),
                          ],
                        )
                      : Center(
                          child: feed.hasError
                              ? SectionError(
                                  elementId: 'games.catalog.error',
                                  message:
                                      feed.error is OfflineFailure ||
                                          feed.error is NetworkFailure
                                      ? strings.gameOffline
                                      : strings.homeSectionError,
                                  retryLabel: strings.homeRetry,
                                  retrying: feed.isLoading,
                                  onRetry: () => ref.invalidate(
                                    gamesCatalogProvider(locale),
                                  ),
                                )
                              : loading ?? Text(strings.authLoading),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final image = backdrop;
    if (image == null) return page;
    final base = const ThemedRole(
      dark: 'Surface/Base',
      light: 'Surface/Base',
    ).resolve(context);
    final topInset =
        MediaQuery.paddingOf(context).top +
        GamesComponentMetrics.studioBarHeight;
    return Material(
      color: canvas,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Align(
            alignment: AlignmentDirectional.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AdaptiveTokens.contentMaxWidth,
              ),
              child: catalog == null
                  ? Center(
                      child: feed.hasError
                          ? SectionError(
                              elementId: 'games.catalog.error',
                              message:
                                  feed.error is OfflineFailure ||
                                      feed.error is NetworkFailure
                                  ? strings.gameOffline
                                  : strings.homeSectionError,
                              retryLabel: strings.homeRetry,
                              retrying: feed.isLoading,
                              onRetry: () =>
                                  ref.invalidate(gamesCatalogProvider(locale)),
                            )
                          : loading ?? Text(strings.authLoading),
                    )
                  : CustomScrollView(
                      scrollCacheExtent: TourLayoutScope.cacheExtentOf(context),
                      key: PageStorageKey(GoRouterState.of(context).uri.path),
                      slivers: [
                        SliverToBoxAdapter(
                          child: Stack(
                            children: [
                              PositionedDirectional(
                                top: 0,
                                start: 0,
                                end: 0,
                                height:
                                    GamesComponentMetrics.studioWallpaperHeight,
                                child: _StudioWallpaper(
                                  image: image,
                                  base: base,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsetsDirectional.only(
                                  top: topInset,
                                  bottom: MediaQuery.paddingOf(context).bottom,
                                ),
                                child: Column(
                                  children: builder(context, catalog),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          PositionedDirectional(
            top: MediaQuery.paddingOf(context).top,
            start: 0,
            end: 0,
            child: Align(
              alignment: AlignmentDirectional.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AdaptiveTokens.contentMaxWidth,
                ),
                child: header ?? const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StudioWallpaper extends StatelessWidget {
  const _StudioWallpaper({required this.image, required this.base});

  final ImageProvider image;
  final Color base;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Opacity(
          opacity: GamesComponentMetrics.studioWallpaperOpacity,
          child: Image(
            image: image,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.expand(),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                base.withValues(
                  alpha: GamesComponentMetrics.studioWallpaperFade,
                ),
                base.withValues(
                  alpha: GamesComponentMetrics.studioWallpaperFadeEnd,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GamesBar extends ConsumerWidget {
  const _GamesBar({required this.catalog});
  final GamesCatalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final profile = ref.watch(profileProvider).value;
    final name = profile?.displayName.trim() ?? '';
    final avatar = profile?.avatar;
    final initial = name.isEmpty
        ? strings.homeValueUnknown
        : name.characters.first.toUpperCase();
    final balance = ref.watch(balanceProvider).value;
    final bookmarks = ref.watch(gameBookmarksProvider);
    final count = bookmarks.isReloading ? null : bookmarks.value?.length;
    String number(int? value) => value == null
        ? strings.homeValueUnknown
        : formatCount(value, languageCode: language);
    AppBarAction action(String id, String fallback) => AppBarAction(
      label: catalog.chrome[id]?.label ?? fallback,
      onPressed: gamesAction(context, catalog, catalog.chrome[id]),
    );
    final profileChrome = catalog.chrome['profile'];
    return AppBarContent(
      elementId: 'games.app-bar',
      configuration: GamesAppBar(
        avatar: AppBarAvatar(
          text: initial,
          content: avatar?.mode == PlayerAvatarMode.character
              ? PlayerAvatar(
                  letter: initial,
                  theme: avatar!.theme,
                  character: avatar.character,
                  size: PlayerAvatarSize.compact,
                )
              : null,
        ),
        wallet: gamesWallet(context, balance),
        profile: AppBarAction(
          label: profileChrome?.label ?? strings.homeProfile,
          onPressed:
              gamesAction(context, catalog, profileChrome) ??
              () => pushOnce<void>(context, AppLocations.accountMenu),
        ),
        addCoins: action('addCoins', strings.homeAddCoins),
        bookmark: action('bookmark', strings.gameBookmark),
        search: action(
          'search',
          MaterialLocalizations.of(context).searchFieldLabel,
        ),
        searchArtwork: const GamesSearchIcon(),
        bookmarkCount: count == null ? null : number(count),
      ),
    );
  }
}

AppBarWallet gamesWallet(BuildContext context, Balance? balance) {
  final strings = AppLocalizations.of(context);
  final language = Localizations.localeOf(context).languageCode;
  String number(int? value) => value == null
      ? strings.homeValueUnknown
      : formatCount(value, languageCode: language);
  final points = number(balance?.points);
  final coins = number(balance?.coins);
  return AppBarWallet(
    points: points,
    unit: strings.homePointsUnit,
    coins: coins,
    pointsSemanticLabel: strings.homePointsLabel(points),
    coinsSemanticLabel: strings.homeCoinsLabel(coins),
  );
}

VoidCallback? gamesAction(
  BuildContext context,
  GamesCatalog catalog,
  GamesAction? action, {
  String? reelModuleId,
}) {
  if (action == null) return null;
  if (action.kind == 'bookmarksSheet' && action.id == 'saved') {
    final origin = GoRouterState.of(context).uri.path;
    final router = GoRouter.of(context);
    return () => AppSheet.show<void>(
      context: context,
      elementId: 'games.bookmarks-sheet',
      child: GamesBookmarksScreen(
        sheetCatalog: catalog,
        resolveSheetAction: (sheetContext, itemAction) {
          final target = gamesRouteFor(
            origin: origin,
            catalog: catalog,
            action: itemAction,
          );
          if (target == null) return null;
          return () {
            Navigator.of(sheetContext).pop();
            router.push<void>(target);
          };
        },
      ),
    );
  }
  final origin = GoRouterState.of(context).uri.path;
  final target = gamesRouteFor(
    origin: origin,
    catalog: catalog,
    action: action,
    reelModuleId: reelModuleId,
  );
  if (target != null) return () => context.push(target);
  final explanation = gamesAdExplanation(catalog, action);
  if (explanation == null) return null;
  return () => AppSheet.show<void>(
    context: context,
    elementId: 'games.why-ad',
    child: AdExplanationContent(
      elementId: 'games.why-ad.content',
      title: explanation.title,
      rows: [
        for (final reason in explanation.reasons)
          AdExplanationRow(
            icon: const AssetAppIcon(AppIconId.help),
            text: reason,
          ),
      ],
      confirmLabel: explanation.confirm,
      onConfirm: () => Navigator.of(context).pop(),
    ),
  );
}

class _GamesSection extends StatefulWidget {
  const _GamesSection({
    super.key,
    required this.module,
    required this.catalog,
    this.header,
  });
  final GamesModule module;
  final GamesCatalog catalog;
  final Widget? header;

  @override
  State<_GamesSection> createState() => _GamesSectionState();
}

class _GamesSectionState extends State<_GamesSection> {
  int _page = 0;
  String? _chartFilter;

  @override
  Widget build(BuildContext context) {
    final module = widget.module;
    final catalog = widget.catalog;
    final id = gamesElement('games.${module.id}');
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final isCharts = module.kind == GamesModuleKind.charts;
    final charts = isCharts ? catalog.charts : const <Never>[];
    final selectedChart = charts
        .where((chart) => chart.id == _chartFilter)
        .firstOrNull;
    final activeFilter = selectedChart?.id ?? module.action?.id;
    final headerAction = gamesModuleHeaderAction(module);
    final action =
        headerAction != null &&
            headerAction.kind == 'charts' &&
            selectedChart != null
        ? (
            kind: headerAction.kind,
            id: selectedChart.id,
            label: headerAction.label,
          )
        : headerAction;
    final chart = charts.where((chart) => chart.id == activeFilter).firstOrNull;
    final gameIds = chart?.preview ?? selectedChart?.items ?? module.items;
    final ranks = chart?.ranks ?? module.ranks;
    final games = gameIds.map((id) => catalog.games[id]).nonNulls.toList();
    if (module.kind == GamesModuleKind.hero) {
      final item = games.firstOrNull;
      if (item == null) return const SizedBox.shrink();
      final game = item.game;
      final hero = module.artwork;
      final box = hero?.box;
      final chrome = widget.header == null
          ? 0.0
          : AppBarSpec.lookup(
                  AppBarCategory.games,
                  Theme.of(context).brightness,
                )?.contentHeight ??
                0.0;
      return Column(
        children: [
          Stack(
            children: [
              HomeHeroBanner(
                elementId: '$id.banner',
                background: artwork(
                  hero?.background ?? game.banner ?? game.cover,
                ),
                foreground: hero?.foreground == null
                    ? null
                    : artwork(hero!.foreground!),
                foregroundBox: box == null
                    ? null
                    : HeroArtworkBox(
                        left: box.left,
                        top: box.top,
                        width: box.width,
                        height: box.height,
                      ),
                overlap: chrome,
                scroll: Scrollable.maybeOf(context)?.widget.controller,
              ),
              if (widget.header != null)
                PositionedDirectional(
                  top: 0,
                  start: 0,
                  end: 0,
                  child: widget.header!,
                ),
            ],
          ),
          GameInfoRow(
            elementId: '$id.game',
            layout: GameInfoLayout.featured,
            icon: artwork(game.icon ?? game.cover),
            name: game.name,
            creator: game.creator,
            showMark: game.registeredMark,
            actionLabel: item.action.label,
            caption: game.access.label(strings),
            onAction: gamesAction(context, catalog, item.action),
          ),
        ],
      );
    }
    final cards = switch (module.kind) {
      GamesModuleKind.hero => const <Widget>[],
      GamesModuleKind.charts => [
        for (final (index, item) in games.indexed)
          catalogGameRow(
            context,
            catalog,
            item,
            id,
            GameActionRowPresentation.chart,
            rank: ranks[item.game.id] ?? index + 1,
          ),
      ],
      GamesModuleKind.reels => [
        for (final reel in module.items.map((id) => catalog.reels[id]).nonNulls)
          if (catalog.games[reel.gameId] case final game?)
            ReelCard(
              key: ValueKey(reel.id),
              elementId: gamesElement(id, 'reel-${reel.id}'),
              poster: artwork(reel.poster),
              gameIcon: artwork(game.game.icon ?? game.game.cover),
              gameName: game.game.name,
              caption: reel.caption,
              viewCount: formatCompactCount(reel.views, languageCode: language),
              onPressed: gamesAction(
                context,
                catalog,
                reel.action,
                reelModuleId: module.items.contains(reel.action.id)
                    ? module.id
                    : null,
              ),
            ),
      ],
      GamesModuleKind.studios || GamesModuleKind.sponsoredStudios => [
        for (final item in module.studioCards)
          ?catalogStudioCard(context, catalog, item, id),
      ],
      GamesModuleKind.sponsored => [
        ...catalogSponsoredCards(context, catalog, module, id),
      ],
      GamesModuleKind.paged => [
        for (final item in games)
          GameExpandCard(
            key: ValueKey(item.game.id),
            elementId: gamesElement(id, item.game.id),
            banner: artwork(item.game.banner ?? item.game.cover),
            icon: artwork(item.game.icon ?? item.game.cover),
            name: item.game.name,
            creator: item.game.creator,
            showMark: item.game.registeredMark,
            actionLabel: item.action.label,
            rewardAmount: formatGain(
              item.game.rewardPoints,
              languageCode: language,
            ),
            rewardUnit: strings.homePointsUnit,
            caption: item.game.access.label(strings),
            semanticLabel: strings.homeGameCard(
              item.game.name,
              item.game.creator,
            ),
            onPressed: gamesAction(context, catalog, item.action),
            onAction: gamesAction(context, catalog, item.action),
          ),
      ],
      GamesModuleKind.compact => [
        for (final item in games)
          catalogCompactCard(context, catalog, item, id),
      ],
    };
    if (cards.isEmpty) return const SizedBox.shrink();
    final paged = module.kind == GamesModuleKind.paged;
    final page = _page.clamp(0, cards.length - 1);
    return CollectionSection(
      elementId: id,
      header: AppSectionHeader(
        elementId: '$id.header',
        title: module.title,
        badge:
            const {
              GamesModuleKind.sponsored,
              GamesModuleKind.sponsoredStudios,
            }.contains(module.kind)
            ? gamesAdBadge(id, catalog.adLabel)
            : null,
        actionLabel:
            module.action?.label ??
            (module.kind == GamesModuleKind.reels
                ? strings.gamesViewAll
                : null),
        actionChevron: false,
        onAction: gamesAction(context, catalog, action),
      ),
      content: module.kind == GamesModuleKind.charts
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (charts.isNotEmpty)
                  gamesFilterOptions(
                    id: id,
                    presentation: AppFilterChipPresentation.gamesChart,
                    labels: [for (final chart in charts) chart.title],
                    itemIds: [for (final chart in charts) chart.id],
                    selected: charts.indexWhere(
                      (chart) => chart.id == activeFilter,
                    ),
                    revealSelection: true,
                    onSelect: (index) =>
                        setState(() => _chartFilter = charts[index].id),
                  ),
                GamesChartList(
                  chartId: activeFilter ?? module.id,
                  child: gamesChartRows(context, cards),
                ),
              ],
            )
          : AppShelf(
              elementId: '$id.shelf',
              layout: paged ? AppShelfLayout.paged : AppShelfLayout.scroll,
              pageIndex: page,
              onPageChanged: (index) => setState(() => _page = index),
              children: [
                KeyedSubtree(
                  key: ValueKey('$id.tour-card'),
                  child: cards.first,
                ),
                ...cards.skip(1),
              ],
            ),
      footer: paged && cards.length > 1
          ? AppPageIndicator(
              elementId: '$id.pages',
              count: cards.length,
              index: page,
              semanticLabel: strings.homePageLabel(
                formatCount(page + 1, languageCode: language),
                formatCount(cards.length, languageCode: language),
              ),
            )
          : null,
    );
  }
}

class GamesChartList extends StatelessWidget {
  const GamesChartList({super.key, required this.chartId, required this.child});

  final String chartId;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    // D-362: Reduced motion displays the target directly. A zero-duration AnimatedSize
    // can re-dirty its own layout while switching between chart heights.
    if (reduced) return child;
    final motion = Duration(
      milliseconds: GamesComponentMetrics.chartSwap.round(),
    );
    return AnimatedSize(
      duration: motion,
      curve: Curves.easeOutCubic,
      alignment: AlignmentDirectional.topStart,
      child: AnimatedSwitcher(
        duration: motion,
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeOut,
        layoutBuilder: (current, previous) => Stack(
          alignment: AlignmentDirectional.topStart,
          children: [
            for (final fading in previous)
              PositionedDirectional(top: 0, start: 0, end: 0, child: fading),
            ?current,
          ],
        ),
        child: KeyedSubtree(key: ValueKey(chartId), child: child),
      ),
    );
  }
}

Widget gamesChartRows(BuildContext context, List<Widget> rows) {
  if (rows.isEmpty) return const SizedBox.shrink();
  final content = Padding(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: GamesComponentMetrics.chartListInset,
      vertical: GamesComponentMetrics.chartListVertical,
    ),
    child: Column(
      children: [
        for (final (index, row) in rows.indexed) ...[
          if (index != 0)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: GamesComponentMetrics.chartRuleStart,
              ),
              child: ColoredBox(
                color: GameDetailsRoles.reviewDivider.resolve(context),
                child: const SizedBox(
                  width: double.infinity,
                  height: GamesComponentMetrics.chartRuleHeight,
                ),
              ),
            ),
          row,
        ],
      ],
    ),
  );
  return Padding(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: GameDetailsTokens.cardPadding,
    ),
    child: GameSurface(child: content),
  );
}

Widget catalogCompactCard(
  BuildContext context,
  GamesCatalog catalog,
  CatalogGame item,
  String id,
) {
  final strings = AppLocalizations.of(context);
  final language = Localizations.localeOf(context).languageCode;
  final rating = formatRating(item.game.rating, languageCode: language);
  final creator = item.game.creator.isEmpty ? null : item.game.creator;
  return GameCompactCard(
    key: ValueKey(item.game.id),
    elementId: gamesElement(id, item.game.id),
    appearance: creator == null
        ? GameCompactCardAppearance.simple
        : GameCompactCardAppearance.detailed,
    image: artwork(item.game.cover),
    name: item.game.name,
    creator: creator,
    showMark: item.game.registeredMark,
    rating: rating,
    ratingLabel: strings.homeRating(rating),
    rewardAmount: formatGain(item.game.rewardPoints, languageCode: language),
    rewardUnit: strings.homePointsUnit,
    onPressed: gamesAction(context, catalog, item.action),
  );
}

AppBadge gamesAdBadge(String id, String label) => AppBadge(
  elementId: '$id.badge',
  label: label,
  size: BadgeSize.small,
  appearance: BadgeAppearance.tonal,
);

AppIcon? gamesCatalogIcon(String? id) {
  for (final icon in AppIconId.values) {
    if (icon.name == id) return AssetAppIcon(icon);
  }
  return null;
}

List<Widget> catalogSponsoredCards(
  BuildContext context,
  GamesCatalog catalog,
  GamesModule module,
  String scope,
) => [
  for (final ad in module.ads)
    SponsoredGameCard(
      key: ValueKey(ad.id),
      elementId: gamesSlot(scope, 'ad', ad.id),
      image: artwork(ad.image),
      title: ad.title,
      publisher: ad.detail,
      rating: switch (catalog.games[ad.gameId]) {
        final item? => formatRating(
          item.game.rating,
          languageCode: Localizations.localeOf(context).languageCode,
        ),
        null => null,
      },
      adLabel: ad.badgeLabel ?? catalog.adLabel,
      adIcon: gamesCatalogIcon(ad.badgeIcon),
      onPressed: gamesAction(context, catalog, ad.action),
    ),
];

Widget? catalogStudioCard(
  BuildContext context,
  GamesCatalog catalog,
  CatalogStudioCard card,
  String id,
) {
  final studio = catalog.studios[card.studioId];
  if (studio == null) return null;
  final key = gamesSlot(id, 'studio', card.id);
  final items = card.games.map((id) => catalog.games[id]).nonNulls.toList();
  final ad = card.variant == CatalogStudioVariant.sponsored;
  final single = ad || card.variant == CatalogStudioVariant.singleGame;
  if (single && items.length != 1) return null;
  final action = gamesAction(context, catalog, card.action);
  return GestureDetector(
    key: ValueKey(card.id),
    onTap: action,
    child: StudioCard(
      elementId: key,
      cover: artwork(card.cover ?? studio.cover),
      logo: artwork(studio.logo),
      name: studio.name,
      tagline: studio.summary ?? studio.tagline,
      presentation: switch (card.variant) {
        CatalogStudioVariant.iconRow => StudioCardPresentation.iconRow,
        CatalogStudioVariant.labeledRow => StudioCardPresentation.labeledRow,
        CatalogStudioVariant.singleGame => StudioCardPresentation.singleGame,
        CatalogStudioVariant.sponsored => StudioCardPresentation.sponsored,
      },
      showMark: studio.verified,
      sponsorLabel: ad ? catalog.adLabel : null,
      sponsorIcon: ad ? gamesCatalogIcon(card.badgeIcon) : null,
      actionLabel: ad ? null : card.action?.label ?? studio.action.label,
      onAction: ad ? null : action,
      games: [
        for (final item in items)
          if (ad)
            catalogGameRow(
              context,
              catalog,
              item,
              key,
              GameActionRowPresentation.playIcon,
            )
          else if (single)
            StudioListedGame(
              image: artwork(item.game.icon ?? item.game.cover),
              name: item.game.name,
              detail: GamesRatingMetadata(
                category: item.chartCategory ?? item.game.creator,
                rating: formatRating(
                  item.game.rating,
                  languageCode: Localizations.localeOf(context).languageCode,
                ),
                accessLabel: item.instant
                    ? AppLocalizations.of(context).gamesFilterInstant
                    : null,
              ),
            )
          else
            StudioCard.gamePreview(
              name: item.game.name,
              image: artwork(item.game.icon ?? item.game.cover),
              showName: card.variant == CatalogStudioVariant.labeledRow,
              onPressed: gamesAction(context, catalog, item.action),
            ),
      ],
    ),
  );
}

Widget catalogGameRow(
  BuildContext context,
  GamesCatalog catalog,
  CatalogGame item,
  String prefix,
  GameActionRowPresentation presentation, {
  int? rank,
  bool installed = false,
  VoidCallback? onBookmark,
  String? adLabel,
  VoidCallback? Function(GamesAction)? resolveAction,
}) {
  final strings = AppLocalizations.of(context);
  final language = Localizations.localeOf(context).languageCode;
  final game = item.game;
  final bytes = item.installSizeBytes;
  final size = bytes == null || bytes <= 0
      ? null
      : formatBytes(bytes, languageCode: language);
  const bytesPerMegabyte = 1024 * 1024;
  final sized =
      presentation == GameActionRowPresentation.chart ||
      presentation == GameActionRowPresentation.studioCatalog;
  final sizeLabel = sized && bytes != null && bytes >= bytesPerMegabyte
      ? '${formatCount((bytes / bytesPerMegabyte).round(), languageCode: language)} MB'
      : size == null
      ? null
      : '${size.amount} ${size.unit}';
  return GameActionRow(
    key: ValueKey(game.id),
    elementId: gamesSlot(prefix, 'game', game.id),
    presentation: presentation,
    image: artwork(game.icon ?? game.cover),
    title: game.name,
    detail: game.creator,
    metadata: item.chartCategory == null
        ? null
        : presentation == GameActionRowPresentation.chart ||
              presentation == GameActionRowPresentation.studioCatalog
        ? GamesRatingMetadata(
            category: item.chartCategory!,
            rating: formatRating(game.rating, languageCode: language),
            accessLabel: presentation == GameActionRowPresentation.studioCatalog
                ? sizeLabel
                : item.instant
                ? strings.gamesFilterInstant
                : sizeLabel,
            size: presentation == GameActionRowPresentation.studioCatalog
                ? GamesRatingMetadataSize.small
                : GamesRatingMetadataSize.medium,
          )
        : null,
    rank: rank == null ? null : formatCount(rank, languageCode: language),
    actionLabel:
        presentation == GameActionRowPresentation.searchResult ||
            presentation == GameActionRowPresentation.playIcon
        ? null
        : item.action.label,
    onAction: resolveAction == null
        ? gamesAction(context, catalog, item.action)
        : resolveAction(item.action),
    actionCaption: presentation == GameActionRowPresentation.studioCatalog
        ? item.actionCaption ?? sizeLabel
        : null,
    actionAccent: installed,
    adLabel: adLabel,
    bookmarkLabel: presentation == GameActionRowPresentation.bookmark
        ? strings.gameBookmarked
        : null,
    isBookmarked: presentation == GameActionRowPresentation.bookmark,
    onBookmark: onBookmark,
  );
}
