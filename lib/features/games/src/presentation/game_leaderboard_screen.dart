import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/formatting/initials.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:mygame_p2e/shared/widgets/leaderboard_board.dart';
import 'package:mygame_p2e/shared/widgets/section_error.dart';
import 'package:p2e_design_system/design_system.dart';

import '../domain/game_leaderboard.dart';
import 'games_catalog_providers.dart';
import 'games_destinations.dart';
import 'games_navigation.dart';
import 'widgets/games_component_identity.dart';
import 'widgets/games_filter_options.dart';

class GameLeaderboardScreen extends ConsumerStatefulWidget {
  const GameLeaderboardScreen({super.key, required this.gameId});

  final String gameId;

  @override
  ConsumerState<GameLeaderboardScreen> createState() =>
      _GameLeaderboardScreenState();
}

class GameLeaderboardPreview extends ConsumerWidget {
  const GameLeaderboardPreview({
    super.key,
    required this.gameId,
    required this.onOpen,
  });

  final String gameId;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final provider = gameLeaderboardProvider((
      gameId: gameId,
      filter: gameId,
      language: Localizations.localeOf(context).languageCode,
    ));
    final state = ref.watch(provider);
    final statusStyle = GamesComponentText.introBody.copyWith(
      color: GameDetailsRoles.body.resolve(context),
    );
    return gamesComponentIdentity(
      context,
      elementId: 'game.details.leaderboard',
      componentId: 'games.leaderboard-preview',
      sourceNode: '23115:72777',
      sourceName: 'Installed game leaderboard',
      child: Padding(
        padding: const EdgeInsetsDirectional.all(GameDetailsTokens.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSectionHeader(
              elementId: 'game.details.leaderboard.header',
              title: strings.gameLeaderboard,
              actionLabel: strings.gameSeeAll,
              onAction: onOpen,
            ),
            const SizedBox(height: GameDetailsTokens.cardGap),
            state.when(
              skipLoadingOnRefresh: false,
              skipLoadingOnReload: false,
              loading: () =>
                  Text(strings.gameLeaderboardLoading, style: statusStyle),
              error: (error, _) => SectionError(
                elementId: 'game.details.leaderboard.error',
                message: _rankingError(strings, error),
                retryLabel: strings.homeRetry,
                onRetry: () => ref.invalidate(provider),
              ),
              data: (board) {
                final featured = board.rows
                    .where((row) => row.rank <= 3)
                    .toList();
                final player = board.position?.player;
                if (player != null &&
                    !featured.any((row) => row.id == player.id)) {
                  featured.add(player);
                }
                return featured.isEmpty
                    ? Text(strings.missionEmpty, style: statusStyle)
                    : _RankingRows(
                        rows: featured,
                        scope: 'game.details.leaderboard',
                      );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _GameLeaderboardScreenState extends ConsumerState<GameLeaderboardScreen> {
  String? _filter;
  ((String, String, int, SessionStatus), List<GameLeaderboardFilter>)?
  _knownFilters;

  @override
  void didUpdateWidget(covariant GameLeaderboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.gameId != widget.gameId) _filter = null;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final query = (
      gameId: widget.gameId,
      filter: _filter ?? widget.gameId,
      language: Localizations.localeOf(context).languageCode,
    );
    final provider = gameLeaderboardProvider(query);
    final state = ref.watch(provider);
    final scope = (
      query.gameId,
      query.language,
      ref.watch(gamesAccountEpochProvider),
      ref.watch(sessionControllerProvider),
    );
    if (_knownFilters?.$1 != scope) _knownFilters = null;
    if (state.asData case final data?
        when !state.isLoading && !state.hasError) {
      _knownFilters = (scope, data.value.filters);
    }
    final filters = _knownFilters?.$2;
    return PageScaffold(
      elementId: 'game.leaderboard.page',
      layout: PageScaffoldLayout.viewport,
      child: SafeArea(
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AdaptiveTokens.contentMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                gamesBackBar(context),
                AppSectionHeader(
                  elementId: 'game.leaderboard.title',
                  title: strings.gameLeaderboard,
                ),
                if (filters != null)
                  gamesFilterOptions(
                    id: 'game.leaderboard',
                    labels: [for (final filter in filters) filter.label],
                    itemIds: [for (final filter in filters) filter.id],
                    selected: filters.indexWhere(
                      (filter) => filter.id == query.filter,
                    ),
                    onSelect: (index) =>
                        setState(() => _filter = filters[index].id),
                  ),
                Expanded(
                  child: state.when(
                    skipLoadingOnRefresh: false,
                    skipLoadingOnReload: false,
                    loading: () => Text(strings.gameLeaderboardLoading),
                    error: (error, _) => SectionError(
                      elementId: 'game.leaderboard.error',
                      message: _rankingError(strings, error),
                      retryLabel: strings.homeRetry,
                      onRetry: () => ref.invalidate(provider),
                    ),
                    data: (board) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            key: PageStorageKey(board.selectedFilter),
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: GameDetailsTokens.pagePadding,
                            ),
                            child: Column(
                              children: [
                                if (board.rows.isEmpty)
                                  Text(strings.missionEmpty),
                                _RankingPodium(
                                  rows: board.rows
                                      .where((row) => row.rank <= 3)
                                      .toList(),
                                ),
                                _RankingRows(
                                  rows: board.rows
                                      .where((row) => row.rank > 3)
                                      .toList(),
                                  scope: 'game.leaderboard',
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (board.position != null)
                          AppButton(
                            elementId: 'game.leaderboard.position.open',
                            label: strings.gameLeaderboardPosition,
                            onPressed: () => AppSheet.show<void>(
                              elementId: 'game.leaderboard.position',
                              context: context,
                              child: _PositionSheet(query: query),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _rankingError(AppLocalizations strings, Object error) =>
    error is OfflineFailure || error is NetworkFailure
    ? strings.gameLeaderboardUnavailableOffline
    : strings.homeSectionError;

class _RankingPodium extends StatelessWidget {
  const _RankingPodium({required this.rows});

  final List<GameLeaderboardPlayer> rows;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: GameDetailsTokens.cardGap,
      runSpacing: GameDetailsTokens.cardGap,
      children: [
        for (final rank in const [2, 1, 3])
          for (final player in rows.where((row) => row.rank == rank))
            Semantics(
              label: player.name,
              child: LeaderboardPodiumPlayer(
                entry: LeaderboardEntry(
                  letter: profileInitial(player.name),
                  theme: player.avatarTheme,
                  nameWidth: 0,
                ),
                rank: formatCount(rank, languageCode: language),
                tier: switch (rank) {
                  1 => HtmlJourneyTokens.gold,
                  2 => HtmlJourneyTokens.silver,
                  _ => HtmlJourneyTokens.bronze,
                },
                points: formatCount(player.points, languageCode: language),
                unit: strings.homePointsUnit,
                hover: 0,
              ),
            ),
      ],
    );
  }
}

class _PositionSheet extends ConsumerStatefulWidget {
  const _PositionSheet({required this.query});

  final GameLeaderboardQuery query;

  @override
  ConsumerState<_PositionSheet> createState() => _PositionSheetState();
}

class _PositionSheetState extends ConsumerState<_PositionSheet> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final provider = gameLeaderboardProvider(widget.query);
    final state = ref.watch(provider);
    final statusStyle = GamesComponentText.introBody.copyWith(
      color: GameDetailsRoles.body.resolve(context),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          elementId: 'game.leaderboard.position.title',
          title: strings.gameLeaderboardPosition,
        ),
        state.when(
          skipLoadingOnRefresh: false,
          skipLoadingOnReload: false,
          loading: () =>
              Text(strings.gameLeaderboardLoading, style: statusStyle),
          error: (error, _) => SectionError(
            elementId: 'game.leaderboard.position.error',
            message: _rankingError(strings, error),
            retryLabel: strings.homeRetry,
            onRetry: () => ref.invalidate(provider),
          ),
          data: (board) => switch (board.position) {
            final position? => _positionContent(
              context,
              strings,
              position,
              statusStyle,
            ),
            null => Text(strings.missionEmpty, style: statusStyle),
          },
        ),
      ],
    );
  }

  Widget _positionContent(
    BuildContext context,
    AppLocalizations strings,
    GameLeaderboardPosition position,
    TextStyle statusStyle,
  ) {
    final language = Localizations.localeOf(context).languageCode;
    final needle = _search.text.trim().toLowerCase();
    final matches = position.nearby
        .where((row) => row.name.toLowerCase().contains(needle))
        .toList();
    final valueStyle = GameDetailsText.labelMedium.copyWith(
      color: GameDetailsRoles.emphasis.resolve(context),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: GameDetailsTokens.cardGap,
          runSpacing: GameDetailsTokens.cardGap,
          children: [
            for (final (label, value) in [
              (strings.gameLeaderboardRank, position.player.rank),
              (strings.gameLeaderboardPoints, position.player.points),
              (strings.gameLeaderboardNextRank, position.pointsToNextRank),
            ])
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value == null
                        ? strings.homeValueUnknown
                        : formatCount(value, languageCode: language),
                    style: valueStyle,
                  ),
                  Text(label, style: statusStyle),
                ],
              ),
          ],
        ),
        const SizedBox(height: GameDetailsTokens.cardGap),
        AppSearchField(
          elementId: 'game.leaderboard.position.search',
          controller: _search,
          hint: strings.gameLeaderboardSearchPlayers,
          clearLabel: strings.gamesSearchClear,
          onChanged: (_) => setState(() {}),
        ),
        if (matches.isEmpty) Text(strings.missionEmpty, style: statusStyle),
        _RankingRows(rows: matches, scope: 'game.leaderboard.position'),
      ],
    );
  }
}

class _RankingRows extends StatelessWidget {
  const _RankingRows({required this.rows, required this.scope});

  final List<GameLeaderboardPlayer> rows;
  final String scope;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final color = GameDetailsRoles.emphasis.resolve(context);
    return Column(
      children: [
        for (final player in rows)
          Padding(
            key: ValueKey(gamesSlot(scope, 'player', player.id)),
            padding: const EdgeInsetsDirectional.only(
              bottom: GameDetailsTokens.cardGap,
            ),
            child: LeaderboardRankRow(
              rank: formatCount(player.rank, languageCode: language),
              rankColor: color,
              entry: LeaderboardEntry(
                letter: profileInitial(player.name),
                theme: player.avatarTheme,
                nameWidth: 0,
              ),
              points: formatCount(player.points, languageCode: language),
              unit: strings.homePointsUnit,
              name: player.name,
            ),
          ),
      ],
    );
  }
}
