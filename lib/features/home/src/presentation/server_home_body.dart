import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/core/time/clock.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/formatting/dates.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/navigation/push_once.dart';
import 'package:mygame_p2e/shared/platform/external_links.dart';
import 'package:mygame_p2e/shared/preferences/device_preferences.dart';
import 'package:mygame_p2e/shared/tour/tour_target.dart';
import 'package:mygame_p2e/shared/widgets/collection_section.dart';
import 'package:mygame_p2e/shared/widgets/countdown.dart';
import 'package:mygame_p2e/shared/widgets/mission_reward_feedback.dart';
import 'package:mygame_p2e/shared/widgets/quest_progress.dart'
    show QuestStepReward;
import 'package:mygame_p2e/shared/widgets/reel_card.dart';
import 'package:mygame_p2e/shared/widgets/section_error.dart';
import 'package:mygame_p2e/shared/widgets/sponsored_game_card.dart';
import 'package:p2e_design_system/design_system.dart';

import '../domain/home_layout.dart';
import 'server_home_providers.dart';
import 'widgets/home_event_banner.dart';
import 'widgets/home_info_sheet.dart';
import 'widgets/home_skeleton.dart';
import 'widgets/home_story_tile.dart';
import 'widgets/home_streak_card.dart';
import 'widgets/home_streak_sheet.dart';

import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';

/// 1x1 transparent PNG: the picture of an item the server sent without one.
final _noImage = MemoryImage(
  Uint8List.fromList(const [
    137,
    80,
    78,
    71,
    13,
    10,
    26,
    10,
    0,
    0,
    0,
    13,
    73,
    72,
    68,
    82,
    0,
    0,
    0,
    1,
    0,
    0,
    0,
    1,
    8,
    6,
    0,
    0,
    0,
    31,
    21,
    196,
    137,
    0,
    0,
    0,
    13,
    73,
    68,
    65,
    84,
    120,
    156,
    99,
    0,
    1,
    0,
    0,
    5,
    0,
    1,
    13,
    10,
    45,
    180,
    0,
    0,
    0,
    0,
    73,
    69,
    78,
    68,
    174,
    66,
    96,
    130,
  ]),
);

ImageProvider _picture(Uri? uri) =>
    uri == null ? _noImage : NetworkImage(uri.toString());

/// D-494: the server's Material Symbols names that have a registry icon. Any
/// other name draws no icon.
const serverIcons = <String, AppIconId>{
  'calendar_today': AppIconId.calendar,
  'check': AppIconId.check,
  'check_circle': AppIconId.check,
  'crown': AppIconId.crown,
  'download': AppIconId.download,
  'emoji_events': AppIconId.trophy,
  'event': AppIconId.calendar,
  'extension': AppIconId.extension,
  'help': AppIconId.help,
  'home': AppIconId.home,
  'info': AppIconId.help,
  'link': AppIconId.link,
  'location_on': AppIconId.location,
  'mail': AppIconId.mail,
  'notifications': AppIconId.notifications,
  'paid': AppIconId.pokerChip,
  'person': AppIconId.person,
  'play_arrow': AppIconId.playArrow,
  'share': AppIconId.share,
  'sports_esports': AppIconId.sportsEsports,
  'star': AppIconId.star,
  'storefront': AppIconId.store,
  'store': AppIconId.store,
  'thumb_up': AppIconId.thumbUp,
  'timer': AppIconId.timer,
  'trophy': AppIconId.trophy,
  'verified': AppIconId.verified,
  'visibility': AppIconId.visibility,
  'warning': AppIconId.warning,
  'workspace_premium': AppIconId.workspacePremium_1,
};

/// The slivers of the server-driven Home, in the server's order.
List<Widget> serverHomeSlivers(BuildContext context, WidgetRef ref) {
  final layout = ref.watch(homeLayoutProvider);
  final strings = AppLocalizations.of(context);
  final value = layout.value;
  if (value == null) {
    return [
      if (layout.hasError)
        SliverFillRemaining(
          hasScrollBody: false,
          child: _HomeMessage(
            title: strings.homeLoadFailed,
            body: strings.homeSectionError,
            action: strings.homeRetry,
            onAction: () => refreshHome(ref),
          ),
        )
      else
        SliverToBoxAdapter(
          child: Column(
            children: [
              for (final shape in const [
                HomeSkeletonShape.stories,
                HomeSkeletonShape.banner,
                HomeSkeletonShape.row,
              ])
                HomeSkeletonBlock(
                  shape: shape,
                  count: 4,
                  label: strings.homeStoriesTitle,
                ),
            ],
          ),
        ),
    ];
  }
  if (value.sections.isEmpty) {
    return [
      SliverFillRemaining(
        hasScrollBody: false,
        child: _HomeMessage(
          title: strings.homeEmptyTitle,
          body: strings.homeEmptyBody,
        ),
      ),
    ];
  }
  var tagBlocks = 0;
  return [
    if (layout.hasError)
      SliverToBoxAdapter(child: _OfflineBanner(strings.homeOfflineBanner)),
    for (final section in value.sections)
      SliverToBoxAdapter(
        key: ValueKey('${value.version}:${section.key}'),
        child: _ServerSection(
          section: section,
          tourId: _tourId(
            section,
            section.source == HomeSource.tagBlock ? tagBlocks++ : 0,
          ),
        ),
      ),
  ];
}

String? _tourId(HomeSection section, int tagIndex) => switch (section.source) {
  HomeSource.stories => 'stories',
  HomeSource.banners => 'events',
  HomeSource.eventReels => 'reels',
  HomeSource.dailyStreak => 'streak',
  HomeSource.missionQuest => 'quests',
  HomeSource.tagBlock => switch (section.card) {
    TagCard.sponsored => 'sponsored',
    TagCard.expand => 'featured',
    _ => tagIndex == 0 ? 'score' : (tagIndex == 1 ? 'competition' : null),
  },
};

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: CollectionTokens.sectionPadding,
    ),
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: HomeText.mutedBodySmall.copyWith(
        color: HomeRoles.infoSupporting.resolve(context),
      ),
    ),
  );
}

class _HomeMessage extends StatelessWidget {
  const _HomeMessage({
    required this.title,
    required this.body,
    this.action,
    this.onAction,
  });

  final String title, body;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.all(CollectionTokens.sectionPadding),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: CollectionTokens.sectionContentGap,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: HomeText.cardName.copyWith(
            color: HomeRoles.cardName.resolve(context),
          ),
        ),
        Text(
          body,
          textAlign: TextAlign.center,
          style: HomeText.creator.copyWith(
            color: HomeRoles.infoSupporting.resolve(context),
          ),
        ),
        if (action case final label?)
          AppButton(
            elementId: 'home.message.action',
            label: label,
            family: AppButtonFamily.hug,
            onPressed: onAction,
          ),
      ],
    ),
  );
}

/// Identity ids are lower case with dashes (v1.1).
String _sectionId(HomeSection section) {
  String part(String value) => value
      .replaceAllMapped(RegExp('[A-Z]'), (m) => '-${m[0]}')
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9-]'), '-');
  return 'home.${part(section.source.name)}.k-${part(section.key)}';
}

/// One server section: its own request, placeholder, retry and hiding.
class _ServerSection extends ConsumerWidget {
  const _ServerSection({required this.section, required this.tourId});

  final HomeSection section;
  final String? tourId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final state = ref.watch(homeSectionProvider(section));
    final data = state.value;
    final id = _sectionId(section);
    if (data == null) {
      if (state.hasError) {
        return CollectionSection(
          elementId: id,
          header: AppSectionHeader(
            elementId: '$id.header',
            title: _title(strings),
          ),
          content: SectionError(
            elementId: '$id.error',
            message: strings.homeSectionError,
            retryLabel: strings.homeRetry,
            retrying: state.isLoading,
            onRetry: () => ref.invalidate(homeSectionProvider(section)),
          ),
        );
      }
      return HomeSkeletonBlock(
        shape: _skeleton(),
        count: section.skeleton.count,
        label: _title(strings),
      );
    }
    if (data.isEmpty) return const SizedBox.shrink();
    final body = switch (data) {
      HomeStoriesData() => _StoriesModule(data),
      HomeBannersData() => _BannersModule(id, data),
      HomeReelsData() => _ReelsModule(section, id, data, _header(context, ref)),
      HomeStreakData() => _StreakModule(
        section,
        data,
        // A card draws its own heading; a «View All» needs a header.
        section.viewAll == null ? null : _header(context, ref),
      ),
      HomeQuestData() => _QuestModule(data, _header(context, ref), id),
      HomeTagData() => _TagModule(section, id, data, _header(context, ref)),
    };
    final tour = tourId;
    return tour == null ? body : TourTarget(id: tour, child: body);
  }

  HomeSkeletonShape _skeleton() => switch (section.skeleton.shape) {
    SkeletonShape.stories => HomeSkeletonShape.stories,
    SkeletonShape.banner => HomeSkeletonShape.banner,
    SkeletonShape.row => HomeSkeletonShape.row,
    SkeletonShape.carousel => HomeSkeletonShape.carousel,
    SkeletonShape.ranked => HomeSkeletonShape.ranked,
    SkeletonShape.streak => HomeSkeletonShape.streak,
    SkeletonShape.quest => HomeSkeletonShape.quest,
  };

  /// The server title; client copy only when it sends none. Mission and Quest
  /// keeps the Figma heading (D-493).
  String _title(AppLocalizations strings) {
    if (section.source == HomeSource.missionQuest) {
      return strings.homeSectionQuests;
    }
    return section.title ??
        switch (section.source) {
          HomeSource.stories => strings.homeStoriesTitle,
          HomeSource.banners => strings.homeEventsTitle,
          HomeSource.eventReels => strings.homeReelsTitle,
          HomeSource.dailyStreak => strings.homeStreakTitle,
          HomeSource.missionQuest => strings.homeSectionQuests,
          HomeSource.tagBlock => strings.homeSectionRecommended,
        };
  }

  AppSectionHeader _header(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final viewAll = section.viewAll;
    return AppSectionHeader(
      elementId: '${_sectionId(section)}.header',
      title: _title(strings),
      badge: section.card == TagCard.sponsored
          ? AppBadge(
              elementId: '${_sectionId(section)}.ad',
              label: strings.homeAdBadge,
              size: BadgeSize.small,
            )
          : null,
      actionLabel: viewAll == null
          ? null
          : viewAll is HomeInfoSheet
          ? strings.homeWhyThisAd
          : strings.homeViewAll,
      actionChevron: false,
      onAction: viewAll == null ? null : () => _open(context, ref, viewAll),
    );
  }

  void _open(BuildContext context, WidgetRef ref, HomeViewAll viewAll) {
    switch (viewAll) {
      case HomeGamesTab():
        context.go(AppLocations.games);
      case HomeMissionsTab():
        context.go(AppLocations.missions);
      case HomeReelViewer():
        final data = ref.read(homeSectionProvider(section)).value;
        if (data case HomeReelsData(reels: [final first, ...])) {
          pushOnce<void>(context, AppLocations.homeReel('${first.id}'));
        }
      case HomeInfoSheet():
        final strings = AppLocalizations.of(context);
        AppSheet.show<void>(
          context: context,
          elementId: 'home.info-sheet',
          child: HomeInfoSheetContent(
            title: viewAll.title,
            rows: [
              for (final item in viewAll.items)
                HomeInfoRow(
                  text: item.text,
                  icon: serverIcons[item.icon],
                  color: item.color == null
                      ? null
                      : Color(item.color!), // OVERRIDE(O-006): server colour.
                ),
            ],
            confirmLabel: strings.tourGotIt,
            onConfirm: () => Navigator.of(context).pop(),
          ),
        );
    }
  }
}

class _StoriesModule extends ConsumerWidget {
  const _StoriesModule(this.data);

  final HomeStoriesData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return SizedBox(
      key: const ValueKey('home.stories'),
      height: HomeTokens.v2StorySectionHeight * scale,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: HomeTokens.v2PageInset,
          vertical: HomeTokens.v2PageInset,
        ),
        itemCount: data.groups.length,
        separatorBuilder: (_, _) =>
            const SizedBox(width: HomeTokens.v2StoryGap),
        itemBuilder: (context, index) {
          final group = data.groups[index];
          final count = group.stories.length.clamp(1, 10);
          return HomeStoryTile(
            elementId: 'home.stories.${group.id}',
            title: group.name,
            artwork: _picture(group.logo ?? group.start.image),
            ringSegments: count,
            openedSegments: group.openedCount.clamp(0, count),
            liveLabel: group.advertising ? strings.homeAdBadge : null,
            onPressed: () => pushOnce<void>(
              context,
              AppLocations.homeStory('s${group.start.id}'),
            ),
          );
        },
      ),
    );
  }
}

class _BannersModule extends ConsumerWidget {
  const _BannersModule(this.id, this.data);

  final String id;
  final HomeBannersData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return HomeEventBanner(
      elementId: id,
      pageLabel: (index, count) => strings.homePageLabel(
        formatCount(index, languageCode: language),
        formatCount(count, languageCode: language),
      ),
      slides: [
        for (final banner in data.banners)
          HomeEventSlideView(
            id: banner.id,
            label: banner.label ?? banner.id,
            image: _picture(banner.image),
            // Game, campaign and mission pages are not connected yet: their
            // banners stay closed rather than open an unrelated screen.
            onOpen: switch ((banner.linkKind, banner.url)) {
              (HomeLinkKind.external, final url?) =>
                () => ref.read(externalLinkPortProvider).openUri(url),
              _ => null,
            },
          ),
      ],
    );
  }
}

class _ReelsModule extends StatelessWidget {
  const _ReelsModule(this.section, this.id, this.data, this.header);

  final HomeSection section;
  final String id;
  final HomeReelsData data;
  final AppSectionHeader header;

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    return CollectionSection(
      elementId: id,
      header: header,
      content: AppShelf(
        elementId: '$id.shelf',
        layout: AppShelfLayout.scroll,
        children: [
          for (final reel in data.reels)
            ReelCard(
              key: ValueKey(reel.id),
              elementId: '$id.reel:${reel.id}',
              caption: reel.caption,
              viewCount: formatCompactCount(reel.views, languageCode: language),
              gameName: reel.gameName,
              poster: _picture(reel.poster),
              onPressed: () =>
                  pushOnce<void>(context, AppLocations.homeReel('${reel.id}')),
            ),
        ],
      ),
    );
  }
}

class _TagModule extends StatefulWidget {
  const _TagModule(this.section, this.id, this.data, this.header);

  final HomeSection section;
  final String id;
  final HomeTagData data;
  final AppSectionHeader header;

  @override
  State<_TagModule> createState() => _TagModuleState();
}

class _TagModuleState extends State<_TagModule> {
  var _page = 0;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final games = widget.data.games;
    final layout = widget.section.layout!;
    final card = widget.section.card!;
    final fullWidth =
        MediaQuery.sizeOf(context).width - CollectionTokens.sectionPadding * 2;
    final page = _page.clamp(0, games.length - 1);
    Widget build(HomeTagGame game) =>
        _card(context, strings, language, card, game);
    Widget sized(HomeTagGame game) =>
        card == TagCard.expand || card == TagCard.rank
        ? SizedBox(width: fullWidth, child: build(game))
        : build(game);
    final Widget content = switch (layout) {
      TagLayout.row => AppShelf(
        elementId: '${widget.id}.shelf',
        layout: AppShelfLayout.scroll,
        children: [for (final game in games) sized(game)],
      ),
      TagLayout.carousel => AppShelf(
        elementId: '${widget.id}.shelf',
        layout: AppShelfLayout.paged,
        pageIndex: page,
        onPageChanged: (value) => setState(() => _page = value),
        children: [for (final game in games) build(game)],
      ),
      TagLayout.ranked => Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: CollectionTokens.sectionPadding,
        ),
        child: Column(
          spacing: CollectionTokens.sectionContentGap,
          children: [for (final game in games) build(game)],
        ),
      ),
    };
    return CollectionSection(
      elementId: widget.id,
      header: widget.header,
      content: content,
      footer: layout == TagLayout.carousel && games.length > 1
          ? AppPageIndicator(
              elementId: '${widget.id}.pages',
              count: games.length,
              index: page,
              semanticLabel: strings.homePageLabel(
                formatCount(page + 1, languageCode: language),
                formatCount(games.length, languageCode: language),
              ),
            )
          : null,
    );
  }

  /// Every server `(layout, card)` pair draws one of the existing cards
  /// (audit 4 §7). A game page is not connected yet, so cards do not open one.
  Widget _card(
    BuildContext context,
    AppLocalizations strings,
    String language,
    TagCard card,
    HomeTagGame game,
  ) {
    final id = '${widget.id}.game:${game.id}';
    final rating = game.rating == null
        ? strings.homeValueUnknown
        : formatRating(game.rating!, languageCode: language);
    final studio = game.studio;
    final caption = game.hasInAppPurchases ? strings.homeInAppPurchases : null;
    return switch (card) {
      TagCard.game => GameCompactCard(
        elementId: id,
        appearance: studio == null
            ? GameCompactCardAppearance.simple
            : GameCompactCardAppearance.detailed,
        image: _picture(game.cover ?? game.icon),
        name: game.title,
        creator: studio,
        showMark: false,
        rating: rating,
        ratingLabel: strings.homeRating(rating),
      ),
      TagCard.sponsored => SponsoredGameCard(
        elementId: id,
        title: game.title,
        publisher: studio ?? game.category ?? '',
        rating: game.rating == null ? null : rating,
        adLabel: strings.homeSponsoredBadge,
        image: _picture(game.icon ?? game.cover),
      ),
      TagCard.expand => GameExpandCard(
        elementId: id,
        banner: _picture(game.cover ?? game.icon),
        icon: _picture(game.icon ?? game.cover),
        name: game.title,
        creator: studio ?? game.category ?? strings.homeValueUnknown,
        showMark: false,
        actionLabel: strings.homePlayNow,
        caption: caption,
        semanticLabel: strings.homeGameCard(game.title, studio ?? ''),
      ),
      TagCard.reel => ReelCard(
        elementId: id,
        caption: game.title,
        gameName: studio ?? '',
        poster: _picture(game.cover ?? game.icon),
        gameIcon: game.icon == null ? null : _picture(game.icon),
      ),
      TagCard.rank => GameActionRow(
        elementId: id,
        presentation: GameActionRowPresentation.chart,
        image: _picture(game.icon ?? game.cover),
        title: game.title,
        detail: [?game.category, if (game.rating != null) rating].join(' · '),
        rank: formatCount(game.rank, languageCode: language),
        actionLabel: strings.homePlayNow,
      ),
    };
  }
}

class _StreakModule extends ConsumerStatefulWidget {
  const _StreakModule(this.section, this.data, this.header);

  final HomeSection section;
  final HomeStreakData data;
  final AppSectionHeader? header;

  @override
  ConsumerState<_StreakModule> createState() => _StreakModuleState();
}

/// Popups shown in this run; a new process asks the server again.
final _popupShown = <String>{};

class _StreakModuleState extends ConsumerState<_StreakModule> {
  var _busy = false;
  String? _failure;
  Timer? _rollover;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(_StreakModule oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.data, widget.data)) _schedule();
  }

  @override
  void dispose() {
    _rollover?.cancel();
    super.dispose();
  }

  /// The day turns at Tehran midnight by the server's clock (audit 2, K6).
  void _schedule() {
    _rollover?.cancel();
    final seconds = widget.data.secondsToNextDay;
    if (seconds <= 0) return;
    _rollover = Timer(Duration(seconds: seconds + 1), () {
      if (mounted) ref.invalidate(homeSectionProvider(widget.section));
    });
  }

  Future<void> _claim() async {
    final repository = ref.read(homeFeedRepositoryProvider);
    if (_busy || repository == null) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    final result = await repository.claimStreak();
    if (!mounted) return;
    final strings = AppLocalizations.of(context);
    setState(() {
      _busy = false;
      if (result is Failure) _failure = strings.homeClaimFailed;
    });
    if (result case Success(:final value)) {
      if (!value.replayed && !MediaQuery.disableAnimationsOf(context)) {
        showMissionConfetti(context);
      }
    }
    // The server state is the only truth after a claim, failed or not.
    ref.invalidate(homeSectionProvider(widget.section));
    ref.invalidate(balanceProvider);
  }

  List<HomeStreakDayView> _days(AppLocalizations strings, String language) => [
    for (final (index, day) in widget.data.days.indexed)
      _dayView(
        strings,
        language,
        day,
        last: index == widget.data.days.length - 1,
      ),
  ];

  HomeStreakDayView _dayView(
    AppLocalizations strings,
    String language,
    HomeStreakEntry day, {
    bool last = false,
  }) {
    final data = widget.data;
    final isToday = day.day == data.dayNumber;
    // D-491: the server sends the day number; the date comes from its "today".
    final date = data.today.add(Duration(days: day.day - data.dayNumber));
    final profile = AppLocaleProfile.of(context);
    return HomeStreakDayView(
      dayLabel: strings.homeStreakDayNumber(
        formatCount(day.day, languageCode: language),
      ),
      last: last,
      label: isToday
          ? strings.homeStreakToday
          : formatWeekdayLabel(date, languageCode: language),
      dateNumber: formatDayOfMonth(date, languageCode: language),
      // English dates carry an ordinal suffix; Persian dates do not.
      dateSuffix: profile.usesArabicScript ? '' : _ordinal(date.day),
      rewardLabel: formatGain(day.coins, languageCode: language),
      kind: isToday
          ? HomeStreakDayKind.today
          : day.state == HomeStreakState.claimed
          ? HomeStreakDayKind.done
          : HomeStreakDayKind.upcoming,
    );
  }

  static String _ordinal(int day) => switch (day % 100) {
    11 || 12 || 13 => 'th',
    _ => switch (day % 10) {
      1 => 'st',
      2 => 'nd',
      3 => 'rd',
      _ => 'th',
    },
  };

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final data = widget.data;
    final days = _days(strings, language);
    final tourPending =
        ref.watch(devicePreferencesProvider).value?.homeTourPending ?? true;
    _maybePopup(data, tourPending);
    final note = _failure ?? [data.line, ?data.restartedText].join('\n');
    final card = Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: CollectionTokens.sectionPadding,
      ),
      child: HomeStreakCard(
        // With a header above, the header carries the admin's title.
        title: widget.header == null
            ? widget.section.title ?? data.title ?? strings.homeStreakTitle
            : data.title ?? strings.homeStreakTitle,
        description: note,
        rewardLabel: formatGain(data.todayCoins, languageCode: language),
        rewardUnit: strings.homeStreakCoinUnit,
        days: days,
        detailsLabel: strings.homeStreakDetails,
        claimLabel: data.claimedToday
            ? strings.homeStreakClaimed
            : strings.homeClaimReward,
        onDetails: () => _details(context, strings, days),
        onClaim: data.canClaim && !_busy ? _claim : null,
        claiming: _busy,
        claimed: data.claimedToday,
      ),
    );
    final header = widget.header;
    if (header == null) return card;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: CollectionTokens.sectionPadding,
          ),
          child: header,
        ),
        card,
      ],
    );
  }

  Future<void> _details(
    BuildContext context,
    AppLocalizations strings,
    List<HomeStreakDayView> days,
  ) => AppSheet.show<void>(
    context: context,
    elementId: 'home.streak.sheet',
    child: HomeStreakSheet(
      title: widget.data.title ?? strings.homeStreakTitle,
      explanation: widget.data.line,
      days: days,
      confirmLabel: strings.tourGotIt,
      onConfirm: () => Navigator.of(context).pop(),
    ),
  );

  /// D-492: the server asks for the popup; it never covers the Home tour.
  void _maybePopup(HomeStreakData data, bool tourPending) {
    if (!data.showPopup || !data.canClaim || tourPending) return;
    final key = '${widget.section.key} ${data.today.toIso8601String()}';
    if (_popupShown.contains(key)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || ModalRoute.isCurrentOf(context) == false) return;
      if (!TickerMode.valuesOf(context).enabled) return;
      if (!_popupShown.add(key)) return;
      final strings = AppLocalizations.of(context);
      unawaited(ref.read(homeFeedRepositoryProvider)?.streakPopupShown());
      final claim = await AppSheet.show<bool>(
        context: context,
        elementId: 'home.streak.popup',
        child: HomeStreakPopupContent(
          title: data.title ?? strings.homeStreakTitle,
          message: data.line,
          claimLabel: strings.homeClaimReward,
          laterLabel: strings.homeStreakLater,
          onClaim: () => Navigator.of(context).pop(true),
          onLater: () => Navigator.of(context).pop(false),
        ),
      );
      if (claim == true && mounted) await _claim();
    });
  }
}

class _QuestModule extends ConsumerWidget {
  const _QuestModule(this.data, this.header, this.id);

  final HomeQuestData data;
  final AppSectionHeader header;
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    String count(int value) => formatCount(value, languageCode: language);
    final unit = strings.homePointsUnit;
    final started = data.state != HomeQuestState.notStarted;
    final done = started ? data.completedSteps : 0;
    final earned = data.steps
        .take(done)
        .fold(0, (sum, step) => sum + step.rewardPoints);
    final ends = data.endsAt;
    final card = QuestCard(
      elementId: '$id.${data.id}',
      icon: _noImage,
      gameName:
          data.gameName ??
          (data.title.isEmpty ? strings.homeSectionQuests : data.title),
      creator: data.gameName == null || data.title.isEmpty
          ? strings.homeSectionQuests
          : data.title,
      showMark: false,
      actionLabel: started ? strings.homeQuestContinue : strings.homeQuestStart,
      onAction: () => context.go(AppLocations.missions),
      rewards: [
        for (final (index, step) in data.steps.indexed)
          QuestStepReward(
            amount: index < done
                ? formatGain(step.rewardPoints, languageCode: language)
                : count(step.rewardPoints),
            unit: unit,
          ),
      ],
      completed: done,
      started: started,
      progressLabel: strings.homeQuestProgress(
        count(done),
        count(data.steps.length),
      ),
      status: [
        QuestStatusPart(
          started
              ? strings.homeQuestCompleted(
                  count(done),
                  count(data.steps.length),
                )
              : strings.homeQuestNotStarted,
        ),
      ],
      total: QuestTotal(
        earned: count(earned),
        possible: count(data.totalPoints),
        unit: unit,
      ),
      // A quest without an end shows no countdown (audit 2, Q3).
      countdownChild: ends == null
          ? const SizedBox.shrink()
          : _Countdown(elementId: '$id.countdown', endsAt: ends),
      countdown: const [],
      countdownLabel: '',
    );
    return CollectionSection(
      elementId: id,
      header: header,
      content: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: CollectionTokens.sectionPadding,
        ),
        child: card,
      ),
    );
  }
}

class _Countdown extends ConsumerWidget {
  const _Countdown({required this.elementId, required this.endsAt});

  final String elementId;
  final DateTime endsAt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final ticking = TickerMode.valuesOf(context).enabled;
    final now =
        (ticking ? ref.watch(secondTickerProvider).value : null) ??
        ref.read(clockProvider).now();
    final delta = endsAt.difference(now);
    final left = delta.isNegative ? Duration.zero : delta;
    final days = left.inDays,
        hours = left.inHours % 24,
        minutes = left.inMinutes % 60,
        seconds = left.inSeconds % 60;
    String two(int value) => formatTwoDigits(value, languageCode: language);
    return Countdown(
      elementId: elementId,
      semanticLabel: strings.homeCountdownLabel(days, hours, minutes, seconds),
      units: [
        CountdownUnit(digits: two(days), label: strings.homeCountdownDay),
        CountdownUnit(digits: two(hours), label: strings.homeCountdownHour),
        CountdownUnit(digits: two(minutes), label: strings.homeCountdownMinute),
        CountdownUnit(digits: two(seconds), label: strings.homeCountdownSecond),
      ],
    );
  }
}
