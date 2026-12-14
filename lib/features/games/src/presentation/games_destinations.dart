import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/formatting/digits.dart';
import 'package:mygame_p2e/shared/formatting/numbers.dart';
import 'package:mygame_p2e/shared/formatting/quantities.dart';
import 'package:mygame_p2e/shared/navigation/app_locations.dart';
import 'package:mygame_p2e/shared/navigation/responsible_game_launch.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:mygame_p2e/shared/widgets/collection_section.dart';
import 'package:mygame_p2e/shared/widgets/player_header_artwork.dart';
import 'package:mygame_p2e/shared/widgets/section_error.dart';
import 'package:p2e_design_system/design_system.dart';

import '../domain/games_catalog.dart';
import '../domain/android_game_installer.dart';
import 'details/widgets/game_surface.dart';
import 'android_install_controller.dart';
import 'game_details_providers.dart';
import 'game_labels.dart';
import 'games_catalog_providers.dart';
import 'games_catalog_screen.dart';
import 'games_navigation.dart';
import 'widgets/follower_perk.dart';
import 'widgets/coming_soon_card.dart';
import 'widgets/download_game_row.dart';
import 'widgets/download_preference_row.dart';
import 'widgets/game_action_row.dart';
import 'widgets/games_back_bar.dart';
import 'widgets/games_component_identity.dart';
import 'widgets/games_filter_options.dart';
import 'widgets/games_search_icon.dart';
import 'widgets/search_category_tile.dart';
import 'widgets/search_suggestion_row.dart';
import 'widgets/studio_hero.dart';
import 'widgets/studio_event_card.dart';
import 'widgets/studio_news_row.dart';
import 'widgets/studio_search_result_row.dart';

Widget gamesBackBar(
  BuildContext context, {
  String elementId = 'games.back-bar',
  AppIcon? trailingArtwork,
  String? trailingLabel,
}) => GamesBackBar(
  elementId: elementId,
  backLabel: MaterialLocalizations.of(context).backButtonTooltip,
  helpLabel: trailingLabel ?? AppLocalizations.of(context).homeHelp,
  trailingArtwork: trailingArtwork,
  onBack: () => context.pop(),
  onHelp: () => context.push(AppLocations.helpFor(department: 'games')),
);

class GamesBookmarksScreen extends ConsumerStatefulWidget {
  const GamesBookmarksScreen({
    super.key,
    this.sheetCatalog,
    this.resolveSheetAction,
  }) : assert((sheetCatalog == null) == (resolveSheetAction == null));

  final GamesCatalog? sheetCatalog;
  final VoidCallback? Function(BuildContext, GamesAction)? resolveSheetAction;

  @override
  ConsumerState<GamesBookmarksScreen> createState() =>
      _GamesBookmarksScreenState();
}

class _GamesBookmarksScreenState extends ConsumerState<GamesBookmarksScreen> {
  int _filter = 0;
  final _pending = <String>{};

  Future<void> _toggle(String id) async {
    if (_pending.contains(id)) return;
    setState(() => _pending.add(id));
    try {
      await ref.read(gameBookmarksProvider.notifier).toggle(id);
    } catch (_) {
      if (mounted) showGamesError(context);
    } finally {
      if (mounted) setState(() => _pending.remove(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookmarks = ref.watch(gameBookmarksProvider);
    final strings = AppLocalizations.of(context);
    final statusStyle = GamesComponentText.introBody.copyWith(
      color: GameDetailsRoles.body.resolve(context),
    );
    final ids = bookmarks.isReloading
        ? const <String>{}
        : bookmarks.value ?? const <String>{};
    final sheetCatalog = widget.sheetCatalog;
    final scope = sheetCatalog == null
        ? 'games.bookmarks'
        : 'games.bookmarks-sheet';
    List<Widget> sections(BuildContext context, GamesCatalog catalog) => [
      AppPageHeader(
        elementId: '$scope.intro',
        title: strings.accountDetailSaved,
        subtitle: strings.gamesBookmarksDescription,
      ),
      if (sheetCatalog == null)
        gamesFilterOptions(
          id: 'games.bookmarks',
          labels: [
            strings.gamesFilterAll,
            strings.gamesFilterInstant,
            strings.gamesFilterInstall,
          ],
          selected: _filter,
          onSelect: (index) => setState(() => _filter = index),
        ),
      if (bookmarks.hasError)
        _retry(context, () => ref.invalidate(gameBookmarksProvider))
      else if (bookmarks.isLoading && ids.isEmpty)
        Text(strings.gameLoading, style: statusStyle)
      else ...[
        for (final item in ids.map((id) => catalog.games[id]).nonNulls)
          if (_filter == 0 || item.instant == (_filter == 1))
            catalogGameRow(
              context,
              catalog,
              item,
              scope,
              GameActionRowPresentation.bookmark,
              resolveAction: widget.resolveSheetAction == null
                  ? null
                  : (action) => widget.resolveSheetAction!(context, action),
              onBookmark: _pending.contains(item.game.id)
                  ? null
                  : () => _toggle(item.game.id),
            ),
        if (!ids
            .map((id) => catalog.games[id])
            .nonNulls
            .any((item) => _filter == 0 || item.instant == (_filter == 1)))
          Text(
            ids.isEmpty
                ? strings.accountReferenceNoBookmarks
                : strings.gamesEmptyBookmarksFilter,
            style: statusStyle,
          ),
      ],
    ];
    if (sheetCatalog != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: sections(context, sheetCatalog),
      );
    }
    return GamesCatalogContent(
      header: gamesBackBar(context),
      builder: sections,
    );
  }
}

final _downloadsStorageProvider =
    FutureProvider.autoDispose<GameDownloadStorage?>((ref) {
      final installer = ref.watch(androidGameInstallerProvider);
      ref.watch(
        androidInstallsProvider.select((installs) {
          var downloading = 0;
          var installing = 0;
          var installed = 0;
          for (final view in installs.values) {
            if (view.phase == AndroidInstallPhase.downloading) downloading++;
            if (view.phase == AndroidInstallPhase.installing) installing++;
            if (view.isInstalled) installed++;
          }
          return (downloading, installing, installed);
        }),
      );
      return installer is GameDownloadStorageReader
          ? (installer as GameDownloadStorageReader).downloadStorage()
          : null;
    });

final _downloadInventoryProvider = FutureProvider.autoDispose
    .family<void, String>((ref, language) async {
      final catalog = await ref.watch(gamesCatalogProvider(language).future);
      if (!ref.mounted) return;
      final installs = ref.read(androidInstallsProvider.notifier);
      await Future.wait([
        for (final game in catalog.games.values)
          if (game.androidPackage case final package?)
            installs.prime(
              game.game.id,
              packageName: package.name,
              versionCode: package.versionCode,
              refresh: true,
            ),
      ]);
    });

final gamesDownloadsTourReadyProvider = Provider.autoDispose
    .family<bool, String>((ref, language) {
      final inventory = ref.watch(_downloadInventoryProvider(language));
      final storage = ref.watch(_downloadsStorageProvider);
      final preferences = ref.watch(
        gamesAccountIdsProvider('download-preferences'),
      );
      return inventory.hasValue &&
          !inventory.isLoading &&
          !inventory.hasError &&
          !storage.isLoading &&
          preferences.hasValue &&
          !preferences.isLoading &&
          !preferences.hasError;
    });

class GamesDownloadsScreen extends ConsumerStatefulWidget {
  const GamesDownloadsScreen({super.key});

  @override
  ConsumerState<GamesDownloadsScreen> createState() =>
      _GamesDownloadsScreenState();
}

class _GamesDownloadsScreenState extends ConsumerState<GamesDownloadsScreen>
    with WidgetsBindingObserver {
  bool _updating = false;
  bool _savingPreference = false;
  int _preferenceOperation = 0;

  Future<void> _setAutoUpdate(bool enabled) async {
    if (_savingPreference) return;
    final operation = ++_preferenceOperation;
    final epoch = ref.read(gamesAccountEpochProvider);
    setState(() => _savingPreference = true);
    try {
      await ref.read(gamesAccountMutationProvider)(
        'download-preferences',
        'auto_update_wifi',
        enabled,
      );
    } catch (_) {
      if (mounted && ref.read(gamesAccountEpochProvider) == epoch) {
        showGamesError(context);
      }
    } finally {
      if (mounted && operation == _preferenceOperation) {
        setState(() => _savingPreference = false);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    final language = Localizations.localeOf(context).languageCode;
    ref.invalidate(_downloadInventoryProvider(language));
    ref.invalidate(_downloadsStorageProvider);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _updateGames(
    BuildContext context,
    Map<String, CatalogAndroidPackage> games,
  ) async {
    if (_updating) return;
    setState(() => _updating = true);
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final accountEpoch = ref.read(gamesAccountEpochProvider);
    bool current() =>
        mounted &&
        context.mounted &&
        ref.read(gamesAccountEpochProvider) == accountEpoch;
    try {
      for (final entry in games.entries) {
        final gameId = entry.key;
        final package = entry.value;
        final view = ref.read(androidInstallsProvider)[gameId];
        if (view?.updateAvailable != true || view?.isTransferring == true) {
          continue;
        }
        final snapshot = await ref.read(
          gameDetailsProvider(gameId, language).future,
        );
        if (!context.mounted || !current()) return;
        final latest = ref.read(androidInstallsProvider)[gameId];
        if (latest?.updateAvailable != true || latest?.isTransferring == true) {
          continue;
        }
        final release = snapshot.details.androidRelease;
        if (snapshot.offline ||
            snapshot.details.id != gameId ||
            release == null ||
            release.packageName != package.name ||
            release.versionCode < package.versionCode) {
          showGamesError(context);
          return;
        }
        await ref
            .read(androidInstallsProvider.notifier)
            .start(
              gameId,
              release,
              permissionTitle: strings.gameInstallPermissionTitle,
              permissionBody: strings.gameInstallPermissionBody,
              launchIfCurrent: false,
            );
        if (!context.mounted || !current()) return;
        final result = ref.read(androidInstallsProvider)[gameId];
        if (result?.phase == AndroidInstallPhase.failed) {
          showGamesError(context);
          return;
        }
        if (result?.updateAvailable != false) return;
      }
    } catch (_) {
      if (context.mounted && current()) showGamesError(context);
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  Future<void> _openInstalled(
    BuildContext context,
    WidgetRef ref,
    String packageName,
  ) async {
    try {
      if (!await allowResponsibleGameLaunch(context) || !context.mounted) {
        return;
      }
      await ref.read(androidInstallsProvider.notifier).launch(packageName);
    } catch (_) {
      if (context.mounted) showGamesError(context);
    }
  }

  int _compareTransferOrder(
    AndroidInstallView first,
    AndroidInstallView second,
  ) {
    return switch ((first.phase, second.phase)) {
      (AndroidInstallPhase.queued, AndroidInstallPhase.queued) =>
        first.queueOrder.compareTo(second.queueOrder),
      (AndroidInstallPhase.queued, _) => 1,
      (_, AndroidInstallPhase.queued) => -1,
      _ => first.queueOrder.compareTo(second.queueOrder),
    };
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(gamesAccountEpochProvider, (_, _) {
      _preferenceOperation++;
      setState(() => _savingPreference = false);
    });
    final strings = AppLocalizations.of(context);
    final installs = ref.watch(androidInstallsProvider);
    final language = Localizations.localeOf(context).languageCode;
    final inventory = _downloadInventoryProvider(language);
    final inventoryState = ref.watch(inventory);
    final preferences = ref.watch(
      gamesAccountIdsProvider('download-preferences'),
    );
    final storage = ref.watch(_downloadsStorageProvider).value;
    final statusStyle = GamesComponentText.introBody.copyWith(
      color: GameDetailsRoles.body.resolve(context),
    );
    return GamesCatalogContent(
      surfaceRole: GameDetailsRoles.page,
      header: const _GamesWalletHeader.downloads(),
      builder: (context, catalog) {
        final entries = installs.entries
            .where((item) => catalog.games.containsKey(item.key))
            .toList();
        final active =
            entries.where((item) => item.value.isTransferring).toList()..sort(
              (first, second) =>
                  _compareTransferOrder(first.value, second.value),
            );
        final installed = entries
            .where((item) => item.value.isInstalled)
            .toList();
        final updates = installed
            .where(
              (item) =>
                  item.value.updateAvailable && !item.value.isTransferring,
            )
            .toList();
        final current = installed
            .where(
              (item) =>
                  !item.value.updateAvailable && !item.value.isTransferring,
            )
            .toList();
        final updatePackages = {
          for (final item in updates)
            item.key: ?catalog.games[item.key]?.androidPackage,
        };
        final ready = !inventoryState.isLoading && !inventoryState.hasError;
        final percentage = NumberFormat.percentPattern(language);
        String count(int value) => formatCount(value, languageCode: language);
        String updateDetail(CatalogAndroidPackage? package) {
          final bytes = package?.fileSize;
          if (bytes == null) return strings.gamesDownloadUpdateReady;
          final size = formatBytes(bytes, languageCode: language);
          return strings.gamesDownloadUpdateSize(size.amount, size.unit);
        }

        return [
          AppPageHeader(
            elementId: 'games.downloads.intro',
            title: strings.gameDownloads,
            subtitle: ready
                ? strings.gamesDownloadCounts(
                    count(active.length),
                    count(updates.length),
                    count(installed.length),
                  )
                : null,
          ),
          if (storage != null)
            _DownloadStorageCard(storage: storage, language: language),
          if (inventoryState.isLoading)
            Text(strings.gamesDownloadsLoading, style: statusStyle)
          else if (inventoryState.hasError)
            SectionError(
              elementId: 'games.downloads.inventory-error',
              message: strings.homeSectionError,
              retryLabel: strings.homeRetry,
              onRetry: () => ref.invalidate(inventory),
            )
          else if (active.isEmpty && installed.isEmpty)
            Text(strings.accountReferenceNoInstalled, style: statusStyle),
          for (final group in [
            ('active', strings.gameInstallDownloading, active),
            ('updates', strings.gamesDownloadsUpdates, updates),
            ('installed', strings.accountDetailInstalled, current),
          ])
            if (group.$3.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  GameDetailsTokens.pagePadding,
                  GameDetailsTokens.mediaPadVertical,
                  GameDetailsTokens.pagePadding,
                  GameDetailsTokens.statsGap,
                ),
                child: AppSectionHeader(
                  elementId: 'games.downloads.group.${group.$1}',
                  title: strings.gamesDownloadGroupCount(
                    group.$2,
                    count(group.$3.length),
                  ),
                  actionLabel:
                      group.$1 == 'updates' && updatePackages.isNotEmpty
                      ? strings.gamesDownloadsUpdateAll
                      : null,
                  actionChevron: false,
                  onAction:
                      group.$1 == 'updates' &&
                          !_updating &&
                          updatePackages.isNotEmpty
                      ? () => _updateGames(context, updatePackages)
                      : null,
                ),
              ),
              for (final item in group.$3)
                if (catalog.games[item.key] case final game?)
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      GameDetailsTokens.pagePadding,
                      0,
                      GameDetailsTokens.pagePadding,
                      GameDetailsTokens.statsGap,
                    ),
                    child: DownloadGameRow(
                      key: ValueKey(item.key),
                      elementId: gamesSlot('games.downloads', 'game', item.key),
                      state: switch (group.$1) {
                        'installed' => DownloadGameRowState.installed,
                        'updates' => DownloadGameRowState.update,
                        _ => DownloadGameRowState.downloading,
                      },
                      image: artwork(game.game.icon ?? game.game.cover),
                      title: game.game.name,
                      transferProgress: switch (item.value.downloadPercent) {
                        final percent? => (
                          value: percent / 100,
                          label: percentage.format(percent / 100),
                        ),
                        null => null,
                      },
                      detail: switch (group.$1) {
                        'installed' => strings.gamesDownloadUpToDate,
                        'updates' => updateDetail(game.androidPackage),
                        _ =>
                          androidTransferLabel(strings, item.value) ??
                              strings.gameInstallDownloading,
                      },
                      transferActions: !item.value.canControlDownload
                          ? null
                          : (
                              paused: item.value.isDownloadPaused,
                              toggleLabel: item.value.isDownloadPaused
                                  ? strings.gameResumeDownload
                                  : strings.gamePauseDownload,
                              onToggle: () => ref
                                  .read(androidInstallsProvider.notifier)
                                  .setDownloadPaused(
                                    item.key,
                                    paused: !item.value.isDownloadPaused,
                                  ),
                              cancelLabel: strings.gameCancelDownload,
                              onCancel: () => ref
                                  .read(androidInstallsProvider.notifier)
                                  .cancelDownload(item.key),
                            ),
                      actionLabel: switch (group.$1) {
                        'installed' => strings.gameInstallOpen,
                        'updates' => strings.gameInstallUpdate,
                        _ => null,
                      },
                      onAction: switch ((group.$1, game.androidPackage)) {
                        ('installed', final package?) => () => _openInstalled(
                          context,
                          ref,
                          package.name,
                        ),
                        ('updates', final package?) when !_updating =>
                          () => _updateGames(context, {item.key: package}),
                        _ => null,
                      },
                    ),
                  ),
            ],
          DownloadPreferenceRow(
            elementId: 'games.downloads.auto-update',
            label: strings.gamesDownloadsAutoUpdateWifi,
            description: strings.gamesDownloadsAutoUpdateDescription,
            value:
                !preferences.isReloading &&
                (preferences.value?.contains('auto_update_wifi') ?? false),
            onChanged:
                _savingPreference ||
                    preferences.isLoading ||
                    preferences.hasError
                ? null
                : _setAutoUpdate,
          ),
          if (preferences.hasError)
            SectionError(
              elementId: 'games.downloads.preferences-error',
              message: strings.homeSectionError,
              retryLabel: strings.homeRetry,
              onRetry: () => ref.invalidate(
                gamesAccountIdsProvider('download-preferences'),
              ),
            ),
        ];
      },
    );
  }
}

class _DownloadStorageCard extends StatelessWidget {
  const _DownloadStorageCard({required this.storage, required this.language});

  final GameDownloadStorage storage;
  final String language;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    String size(int bytes) {
      final value = formatBytes(bytes, languageCode: language);
      return '${value.amount} ${value.unit}';
    }

    final used = storage.totalBytes - storage.availableBytes;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        GameDetailsTokens.pagePadding,
        GameDetailsTokens.eventBodyGap,
        GameDetailsTokens.pagePadding,
        GameDetailsTokens.mediaPadVertical,
      ),
      child: gamesComponentIdentity(
        context,
        elementId: 'games.downloads.storage',
        componentId: 'games.downloads-storage',
        sourceNode: '23115:71522',
        sourceName: 'Storage',
        child: GameSurface(
          padding: const EdgeInsetsDirectional.all(
            GameDetailsTokens.pagePadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: GameDetailsTokens.statsGap,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.gamesDownloadsStorage,
                      style: GameDetailsText.labelMedium,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      strings.gamesDownloadsStorageUsed(
                        size(used),
                        size(storage.totalBytes),
                      ),
                      style: GameDetailsText.mutedLabel,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
              AppProgressBar(
                elementId: 'games.downloads.storage.progress',
                value: used / storage.totalBytes,
                animated: false,
                height: AppProgressHeight.sm,
              ),
              Text(
                strings.gamesDownloadsStorageFree(size(storage.availableBytes)),
                style: GameDetailsText.mutedLabel,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GamesWalletHeader extends ConsumerWidget {
  const _GamesWalletHeader.downloads()
    : scope = 'games.downloads',
      component = 'games.downloads-header',
      sourceNode = '23115:71515',
      sourceName = 'Downloads app bar';

  const _GamesWalletHeader.charts()
    : scope = 'games.charts',
      component = 'games.charts-header',
      sourceNode = '23115:71627',
      sourceName = 'Top Charts viewport';

  final String scope, component, sourceNode, sourceName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final catalog = ref.watch(gamesCatalogProvider(language)).value;
    final balance = ref.watch(balanceProvider).value;
    final spec = AppBarSpec.lookup(
      AppBarCategory.home,
      Theme.of(context).brightness,
    )!;
    return gamesComponentIdentity(
      context,
      elementId: '$scope.header',
      componentId: component,
      sourceNode: sourceNode,
      sourceName: sourceName,
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(end: spec.actionExtent),
            child: AppBarContent(
              elementId: '$scope.app-bar',
              configuration: HomeAppBar(
                avatar: AppBarAvatar(text: strings.homeValueUnknown),
                wallet: gamesWallet(context, balance),
                leadingArtwork: const PlayerBackArtwork(),
                trailingArtwork: const PlayerHistoryArtwork(),
                profile: AppBarAction(
                  label: strings.shellBack,
                  onPressed: () => context.canPop()
                      ? context.pop()
                      : context.go(AppLocations.games),
                ),
                help: AppBarAction(
                  label: strings.shopHistory,
                  onPressed: () => context.push(AppLocations.shopHistory),
                ),
                addCoins: AppBarAction(
                  label: strings.homeAddCoins,
                  onPressed: catalog == null
                      ? null
                      : gamesAction(
                          context,
                          catalog,
                          catalog.chrome['addCoins'],
                        ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 0,
            bottom: 0,
            end: spec.horizontalPadding,
            width: spec.actionExtent,
            child: Semantics(
              label: strings.homeHelp,
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () =>
                    context.push(AppLocations.helpFor(department: 'games')),
                child: Center(
                  child: AssetAppIcon(
                    AppIconId.help,
                    style: AppIconStyle.outline,
                    size: spec.iconExtent('help'),
                    decorative: true,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GamesChartsScreen extends StatefulWidget {
  const GamesChartsScreen({super.key, this.initialFilter});
  final String? initialFilter;

  @override
  State<GamesChartsScreen> createState() => _GamesChartsScreenState();
}

class _GamesChartsScreenState extends State<GamesChartsScreen> {
  String? _filter;

  @override
  Widget build(BuildContext context) => GamesCatalogContent(
    surfaceRole: GameDetailsRoles.page,
    header: const _GamesWalletHeader.charts(),
    builder: (context, catalog) {
      if (catalog.charts.isEmpty) return [];
      final selected = catalog.charts
          .indexWhere((chart) => chart.id == (_filter ?? widget.initialFilter))
          .clamp(0, catalog.charts.length - 1);
      final games = catalog.charts[selected].items
          .map((id) => catalog.games[id])
          .nonNulls;
      return [
        AppPageHeader(
          elementId: 'games.charts.intro',
          title:
              catalog.modules
                  .where((item) => item.kind.name == 'charts')
                  .firstOrNull
                  ?.title ??
              catalog.charts[selected].title,
          subtitle: catalog.chartsDescription,
        ),
        gamesFilterOptions(
          id: 'games.charts',
          presentation: AppFilterChipPresentation.gamesChart,
          labels: catalog.charts.map((chart) => chart.title).toList(),
          itemIds: catalog.charts.map((chart) => chart.id).toList(),
          selected: selected,
          revealSelection: true,
          onSelect: (index) =>
              setState(() => _filter = catalog.charts[index].id),
        ),
        const SizedBox(height: GamesComponentMetrics.chartListVertical),
        GamesChartList(
          chartId: catalog.charts[selected].id,
          child: gamesChartRows(context, [
            for (final (index, item) in games.indexed)
              catalogGameRow(
                context,
                catalog,
                item,
                'games.charts',
                GameActionRowPresentation.chart,
                rank: catalog.charts[selected].ranks[item.game.id] ?? index + 1,
              ),
          ]),
        ),
      ];
    },
  );
}

class GamesSearchScreen extends ConsumerStatefulWidget {
  const GamesSearchScreen({super.key});

  @override
  ConsumerState<GamesSearchScreen> createState() => _GamesSearchScreenState();
}

class _GamesSearchScreenState extends ConsumerState<GamesSearchScreen> {
  final _controller = TextEditingController();
  String _query = '';
  String? _category;
  bool _historyPending = false;
  bool _waiting = false;
  Timer? _settle;

  Future<void> _updateHistory(String query, bool enabled) async {
    if (_historyPending) return;
    setState(() => _historyPending = true);
    try {
      await ref.read(gamesAccountMutationProvider)(
        'search-history',
        query,
        enabled,
      );
    } catch (_) {
      if (mounted) showGamesError(context);
    } finally {
      if (mounted) setState(() => _historyPending = false);
    }
  }

  @override
  void dispose() {
    _settle?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _scheduleQuery(String value) {
    final next = value.trim().toLowerCase();
    final reduced = MediaQuery.disableAnimationsOf(context);
    _settle?.cancel();
    if (reduced || next == _query) {
      setState(() {
        _category = null;
        _query = next;
        _waiting = false;
      });
      return;
    }
    setState(() {
      _category = null;
      _waiting = true;
    });
    _settle = Timer(GamesComponentMotion.switchChange, () {
      if (!mounted) return;
      setState(() {
        _query = next;
        _waiting = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final material = MaterialLocalizations.of(context);
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final history = ref.watch(gamesAccountIdsProvider('search-history'));
    final recents = history.isReloading
        ? const <String>[]
        : history.value?.toList().reversed.toList() ?? const <String>[];
    final compactDark =
        Theme.of(context).brightness == Brightness.dark &&
        SizeClass.of(context) == SizeClass.compact;
    return GamesCatalogContent(
      surfaceRole: GameDetailsRoles.page,
      loading: const _SearchWait(),
      header: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: GameDetailsTokens.cardPadding,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: GamesComponentMetrics.searchBarHeight,
          ),
          child: Row(
            spacing: GamesComponentMetrics.searchBackGap,
            children: [
              PressAction(
                key: const ValueKey('games.search.back.hit'),
                style: const ButtonStyle(
                  minimumSize: WidgetStatePropertyAll(
                    Size.square(GamesComponentMetrics.searchBackTarget),
                  ),
                  padding: WidgetStatePropertyAll(EdgeInsetsDirectional.zero),
                ),
                onPressed: () => context.pop(),
                child: Semantics(
                  label: material.backButtonTooltip,
                  child: const GameSurface(
                    radius: GamesComponentMetrics.reelBackRadius,
                    child: SizedBox.square(
                      dimension: GamesComponentMetrics.reelBackSize,
                      child: Center(child: AssetAppIcon(AppIconId.arrowLeft)),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: AppSearchField(
                  elementId: 'games.search.field',
                  controller: _controller,
                  hint: strings.gamesSearchHint,
                  clearLabel: material.deleteButtonTooltip,
                  leadingIcon: const GamesSearchIcon(),
                  onChanged: _scheduleQuery,
                  onSubmitted: (value) {
                    final query = value.trim();
                    if (query.isNotEmpty) _updateHistory(query, true);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      builder: (context, catalog) {
        final category = catalog.search.categories
            .where((item) => item.id == _category)
            .firstOrNull;
        final discover = _query.isEmpty && category == null;
        final games = discover
            ? const <CatalogGame>[]
            : (category == null
                      ? catalog.games.values
                      : category.items.map((id) => catalog.games[id]).nonNulls)
                  .where(
                    (item) => item.game.name.toLowerCase().contains(_query),
                  )
                  .toList(growable: false);
        final studios = catalog.studios.values.where(
          (studio) => studio.name.toLowerCase().contains(_query),
        );
        final gameRows = [
          for (final item in games)
            catalogGameRow(
              context,
              catalog,
              item,
              'games.search',
              GameActionRowPresentation.searchResult,
              adLabel: catalog.search.sponsoredResults.contains(item.game.id)
                  ? catalog.adLabel
                  : null,
            ),
        ];
        final sponsored = catalog.search.sponsored;
        const sponsoredId = 'games.search.sponsored';
        final sponsoredCards = discover && sponsored != null
            ? catalogSponsoredCards(context, catalog, sponsored, sponsoredId)
            : const <Widget>[];
        final sections = <Widget>[
          if (discover && recents.isNotEmpty) ...[
            Padding(
              padding: compactDark
                  ? const EdgeInsetsDirectional.only(
                      start: CollectionTokens.sectionPadding,
                      end: CollectionTokens.sectionPadding,
                      top: GamesComponentMetrics.searchRecentTopInset,
                    )
                  : EdgeInsetsDirectional.zero,
              child: AppSectionHeader(
                elementId: 'games.search.recents',
                title: strings.gamesSearchRecents,
                actionLabel: strings.gamesSearchClear,
                actionChevron: !compactDark,
                onAction: _historyPending
                    ? null
                    : () => _updateHistory('', false),
              ),
            ),
            if (compactDark)
              const SizedBox(
                height: GamesComponentMetrics.searchRecentChipsGap,
              ),
            gamesFilterOptions(
              id: 'games.search.recent',
              labels: recents,
              presentation: compactDark
                  ? AppFilterChipPresentation.gamesRecent
                  : AppFilterChipPresentation.standard,
              wrap: true,
              selected: -1,
              dismissLabel: material.deleteButtonTooltip,
              onDismiss: compactDark
                  ? null
                  : (index) => _updateHistory(recents[index], false),
              dismissEnabled: !_historyPending,
              onSelect: (index) {
                final recent = recents[index];
                _controller.text = recent;
                setState(() => _query = recent.toLowerCase());
              },
            ),
            if (compactDark)
              const SizedBox(
                height: GamesComponentMetrics.searchRecentBottomInset,
              ),
          ],
          if (discover && history.hasError)
            _retry(
              context,
              () => ref.invalidate(gamesAccountIdsProvider('search-history')),
            ),
          if (sponsored != null && sponsoredCards.isNotEmpty)
            CollectionSection(
              elementId: sponsoredId,
              compact: !compactDark,
              header: AppSectionHeader(
                elementId: '$sponsoredId.header',
                title: sponsored.title,
                badge: gamesAdBadge(sponsoredId, catalog.adLabel),
                actionLabel: sponsored.action?.label,
                actionChevron: !compactDark,
                onAction: gamesAction(context, catalog, sponsored.action),
              ),
              content: AppShelf(
                elementId: '$sponsoredId.shelf',
                children: sponsoredCards,
              ),
            ),
          if (discover && catalog.search.suggestions.isNotEmpty) ...[
            CollectionSection(
              elementId: 'games.search.top',
              compact: !compactDark,
              header: AppSectionHeader(
                elementId: 'games.search.top.header',
                title: strings.gamesSearchTop,
              ),
              content: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: GameDetailsTokens.cardPadding,
                ),
                child: GameSurface(
                  child: Column(
                    children: [
                      for (final suggestion in catalog.search.suggestions)
                        if (catalog.games[suggestion.gameId] case final item?)
                          SearchSuggestionRow(
                            elementId: gamesElement(
                              'games.search.suggestion',
                              suggestion.id,
                            ),
                            rank: formatCount(
                              suggestion.rank,
                              languageCode: language,
                            ),
                            title: item.game.name,
                            image: artwork(item.game.icon ?? item.game.cover),
                            onPressed: gamesAction(
                              context,
                              catalog,
                              item.action,
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          if (discover && catalog.search.categories.isNotEmpty)
            CollectionSection(
              elementId: 'games.search.categories',
              compact: !compactDark,
              header: AppSectionHeader(
                elementId: 'games.search.categories.header',
                title: strings.gamesSearchCategories,
              ),
              content: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: GameDetailsTokens.cardPadding,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const gap = GamesComponentMetrics.categoryGridGap;
                    final width = (constraints.maxWidth - gap) / 2;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final category in catalog.search.categories)
                          SizedBox(
                            key: ValueKey(category.id),
                            width: width,
                            child: SearchCategoryTile(
                              elementId: gamesElement(
                                'games.search.category',
                                category.id,
                              ),
                              title: category.title,
                              palette: SearchCategoryPalette.values
                                  .where(
                                    (value) => value.name == category.palette,
                                  )
                                  .firstOrNull,
                              countLabel: formatCount(
                                category.items.length,
                                languageCode: language,
                              ),
                              icon:
                                  gamesCatalogIcon(category.icon) ??
                                  const AssetAppIcon(AppIconId.sportsEsports),
                              onPressed: () =>
                                  setState(() => _category = category.id),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          if (category != null)
            AppSectionHeader(
              elementId: 'games.search.category.selected',
              title: category.title,
              actionLabel: strings.gamesSearchClear,
              onAction: () => setState(() => _category = null),
            ),
          if (_query.isNotEmpty && studios.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                top: GamesComponentMetrics.introInset,
                bottom: CollectionTokens.sectionPadding,
              ),
              child: CollectionSection(
                elementId: 'games.search.studios.section',
                compact: true,
                header: AppSectionHeader(
                  elementId: 'games.search.studios',
                  title: strings.gamesSearchStudios,
                ),
                content: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: CollectionTokens.sectionPadding,
                  ),
                  child: Column(
                    spacing: GamesComponentMetrics.searchGap,
                    children: [
                      for (final studio in studios)
                        StudioSearchResultRow(
                          elementId: gamesElement(
                            'games.search.studio',
                            studio.id,
                          ),
                          logo: artwork(studio.logo),
                          name: studio.name,
                          summary: studio.tagline,
                          verificationMark: studio.verified
                              ? const AssetAppIcon(AppIconId.verified)
                              : null,
                          onPressed: gamesAction(
                            context,
                            catalog,
                            studio.action,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          if (_query.isEmpty)
            ...gameRows
          else if (gameRows.isNotEmpty)
            CollectionSection(
              elementId: 'games.search.results',
              header: AppSectionHeader(
                elementId: 'games.search.results.header',
                title: strings.gamesSearchResultCount(
                  games.length,
                  formatCount(games.length, languageCode: language),
                ),
              ),
              content: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: GameDetailsTokens.cardPadding,
                ),
                child: GameSurface(
                  child: Column(
                    children: [
                      for (final (index, row) in gameRows.indexed)
                        DecoratedBox(
                          decoration: BoxDecoration(
                            border: index < games.length - 1
                                ? BorderDirectional(
                                    bottom: BorderSide(
                                      width: GamesComponentMetrics
                                          .suggestionDivider,
                                      color: GameDetailsRoles.reviewDivider
                                          .resolve(context),
                                    ),
                                  )
                                : null,
                          ),
                          child: row,
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ];
        final empty =
            !discover && games.isEmpty && (_query.isEmpty || studios.isEmpty);
        final motion = MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : GamesComponentMotion.switchChange;
        final body = _waiting
            ? const _SearchStage(child: _SearchWait())
            : empty
            ? _SearchStage(
                child: Text(
                  strings.gamesNoSearchResults,
                  textAlign: TextAlign.center,
                  style: GamesComponentText.introBody.copyWith(
                    color: GameDetailsRoles.body.resolve(context),
                  ),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: sections,
              );
        return [
          AnimatedSwitcher(
            duration: motion,
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeOut,
            child: KeyedSubtree(
              key: ValueKey(
                _waiting
                    ? 'wait'
                    : empty
                    ? 'empty'
                    : discover
                    ? 'discover'
                    : 'results:$_query:${category?.id ?? ''}',
              ),
              child: body,
            ),
          ),
        ];
      },
    );
  }
}

class _SearchWait extends StatelessWidget {
  const _SearchWait();

  @override
  Widget build(BuildContext context) {
    return CircularProgressIndicator(
      color: const ThemedRole(
        dark: 'Primary/Purple',
        light: 'Primary/Purple',
      ).resolve(context),
    );
  }
}

class _SearchStage extends StatelessWidget {
  const _SearchStage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final height =
        media.size.height -
        media.padding.vertical -
        GamesComponentMetrics.searchBarHeight;
    return SizedBox(
      height: height > 0 ? height : 0,
      child: Center(child: child),
    );
  }
}

class GamesStudioScreen extends ConsumerStatefulWidget {
  const GamesStudioScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<GamesStudioScreen> createState() => _GamesStudioScreenState();
}

class _GamesStudioScreenState extends ConsumerState<GamesStudioScreen> {
  bool _pending = false;

  Future<void> _follow(bool enabled) async {
    if (_pending) return;
    setState(() => _pending = true);
    try {
      await ref.read(gamesAccountMutationProvider)(
        'following',
        widget.id,
        enabled,
      );
    } catch (_) {
      if (mounted) showGamesError(context);
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gamesAccountIdsProvider('following'));
    final perks = ref.watch(gamesAccountIdsProvider('perks'));
    final language = Localizations.localeOf(context).languageCode;
    final following =
        !state.isReloading && (state.value?.contains(widget.id) ?? false);
    final eligible =
        !perks.isReloading && (perks.value?.contains(widget.id) ?? false);
    final strings = AppLocalizations.of(context);
    final pageStudio = ref
        .watch(gamesCatalogProvider(language))
        .value
        ?.studios[widget.id];
    final followLabel = following
        ? strings.gamesFollowing
        : strings.gamesFollow;
    final onFollow = _pending || state.isLoading || state.hasError
        ? null
        : () => _follow(!following);
    return GamesCatalogContent(
      surfaceRole: GameDetailsRoles.page,
      header: gamesBackBar(
        context,
        trailingArtwork: const AssetAppIcon(
          AppIconId.notifications,
          style: AppIconStyle.outline,
        ),
        trailingLabel: strings.accountDetailNotifications,
      ),
      backdrop: pageStudio?.wallpaper == null
          ? null
          : artwork(pageStudio!.wallpaper!),
      builder: (context, catalog) {
        final studio = catalog.studios[widget.id];
        if (studio == null) {
          return [Text(AppLocalizations.of(context).homeSectionError)];
        }
        return [
          StudioHero(
            elementId: gamesElement('games.studio.hero', studio.id),
            logo: artwork(studio.logo),
            showMark: studio.verified,
            name: studio.name,
            tagline: studio.tagline,
            stats: [
              for (final stat in studio.stats)
                StudioStat(
                  label: stat.label,
                  value: localizedDigits(stat.value, languageCode: language),
                  icon: gamesCatalogIcon(stat.icon),
                ),
            ],
            isFollowing: following,
            followLabel: followLabel,
            notifyLabel: strings.gamesNotify,
            onFollow: onFollow,
          ),
          if (state.hasError)
            _retry(
              context,
              () => ref.invalidate(gamesAccountIdsProvider('following')),
            ),
          for (final section in studio.sections)
            ?_studioTourSection(
              context,
              catalog,
              studio,
              section,
              following: following,
              eligible: eligible,
              followLabel: followLabel,
              onFollow: onFollow,
              installed: (item) {
                final view = ref.watch(androidInstallsProvider)[item.game.id];
                return view != null ? view.isInstalled : item.sampleInstalled;
              },
            ),
        ];
      },
    );
  }
}

Widget? _studioTourSection(
  BuildContext context,
  GamesCatalog catalog,
  CatalogStudio studio,
  StudioCatalogSection section, {
  required bool following,
  required bool eligible,
  required String followLabel,
  required VoidCallback? onFollow,
  required bool Function(CatalogGame item) installed,
}) {
  final id = gamesSlot(
    gamesElement('games.studio', studio.id),
    'section',
    section.id,
  );
  if (section.kind == StudioSectionKind.perk) {
    final perk = studio.perk;
    if (perk == null) return null;
    final unlocked = eligible || following;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: GameDetailsTokens.cardPadding,
      ),
      child: FollowerPerk(
        key: const ValueKey('tour.studio.perk'),
        elementId: id,
        state: unlocked ? FollowerPerkState.active : FollowerPerkState.locked,
        title: perk.title,
        description: unlocked
            ? perk.activeDescription ?? perk.description
            : perk.description,
        icon: unlocked
            ? AssetAppIcon(
                AppIconId.workspacePremium_1,
                style: AppIconStyle.fill,
                color: GamesComponentPaints.perkActive.resolve(context),
              )
            : const StudioPerkLockIcon(),
        followLabel: unlocked ? null : followLabel,
        onFollow: unlocked ? null : onFollow,
      ),
    );
  }
  final games = section.items.map((id) => catalog.games[id]).nonNulls;
  final features = {for (final item in studio.features) item.id: item};
  final children = switch (section.kind) {
    StudioSectionKind.games => [
      for (final (index, item) in games.indexed)
        catalogGameRow(
          context,
          catalog,
          item,
          id,
          GameActionRowPresentation.studioCatalog,
          rank: index + 1,
          installed: installed(item),
        ),
    ],
    StudioSectionKind.popular => [
      for (final item in games) catalogCompactCard(context, catalog, item, id),
    ],
    StudioSectionKind.otherStudios => [
      for (final other in section.studioCards)
        ?catalogStudioCard(context, catalog, other, id),
    ],
    StudioSectionKind.events ||
    StudioSectionKind.news ||
    StudioSectionKind.comingSoon => [
      for (final feature in section.items.map((id) => features[id]).nonNulls)
        _studioFeature(context, catalog, feature, id),
    ],
    StudioSectionKind.perk => const <Widget>[],
  };
  if (children.isEmpty) return null;
  final shelf = const {
    StudioSectionKind.events,
    StudioSectionKind.popular,
    StudioSectionKind.otherStudios,
  }.contains(section.kind);
  final content = switch (section.kind) {
    StudioSectionKind.games => _studioGroup(
      children,
      radius: GamesComponentMetrics.eventRadius,
      dividerInset: 0,
    ),
    StudioSectionKind.news => _studioGroup(
      children,
      radius: GamesComponentMetrics.newsCardRadius,
      dividerInset: GamesComponentMetrics.newsDividerInset,
    ),
    _ when shelf => AppShelf(elementId: '$id.shelf', children: children),
    _ => Column(children: children),
  };
  final title = section.title;
  if (title == null || title.isEmpty) return content;
  return CollectionSection(
    key: section.kind == StudioSectionKind.games
        ? null
        : ValueKey('tour.studio.${section.kind.name}'),
    elementId: id,
    header:
        section.kind == StudioSectionKind.otherStudios ||
            section.kind == StudioSectionKind.games
        ? Text(
            title,
            style: GamesComponentText.studioSectionLabel.copyWith(
              color: section.kind == StudioSectionKind.games
                  ? GameDetailsRoles.variant.resolve(context)
                  : GameDetailsRoles.emphasis.resolve(context),
            ),
          )
        : AppSectionHeader(elementId: '$id.header', title: title),
    content: section.kind == StudioSectionKind.games
        ? KeyedSubtree(key: const ValueKey('tour.studio.games'), child: content)
        : content,
  );
}

Widget _studioGroup(
  List<Widget> children, {
  required double radius,
  required double dividerInset,
}) {
  final line = const ThemedRole(
    dark: 'Outline/Variant',
    light: 'Outline/Variant',
  );
  return Padding(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: GameDetailsTokens.cardPadding,
    ),
    child: GameSurface(
      radius: radius,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: GamesComponentMetrics.newsCardInset,
      ),
      child: Column(
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0)
              Padding(
                padding: EdgeInsetsDirectional.only(start: dividerInset),
                child: Builder(
                  builder: (context) => ColoredBox(
                    color: line.resolve(context),
                    child: const SizedBox(
                      height: GamesComponentMetrics.studioRowDivider,
                      width: double.infinity,
                    ),
                  ),
                ),
              ),
            child,
          ],
        ],
      ),
    ),
  );
}

Widget _studioFeature(
  BuildContext context,
  GamesCatalog catalog,
  StudioFeatureItem feature,
  String sectionId,
) {
  final strings = AppLocalizations.of(context);
  final id = gamesSlot(sectionId, 'item', feature.id);
  final game = catalog.games[feature.gameId]?.game;
  final reward = formatGain(
    feature.reward,
    languageCode: Localizations.localeOf(context).languageCode,
  );
  final action = gamesAction(context, catalog, feature.action);
  return switch (feature.kind) {
    StudioFeatureKind.event when game != null => StudioEventCard(
      elementId: id,
      artwork: artwork(feature.artwork),
      title: feature.title,
      titleNote: feature.titleNote,
      live: feature.live,
      countdown: feature.timing,
      tagLabel: feature.tag,
      gameIcon: artwork(game.cover),
      gameName: game.name,
      rewardAmount: reward,
      rewardUnit: strings.homePointsUnit,
      actionLabel: feature.action?.label ?? strings.homePlayNow,
      onAction: action,
    ),
    StudioFeatureKind.news => StudioNewsRow(
      elementId: id,
      thumbnail: artwork(feature.artwork),
      title: feature.title,
      timeLabel: feature.timing,
      tag: feature.tag,
      tagTone: switch (feature.tagTone) {
        'event' => StudioNewsTagTone.event,
        'patch' => StudioNewsTagTone.patch,
        _ => StudioNewsTagTone.update,
      },
      onPressed: action,
    ),
    StudioFeatureKind.comingSoon => ComingSoonCard(
      elementId: id,
      artwork: artwork(feature.artwork),
      title: feature.title,
      dateLabel: feature.timing,
      tagLabel: feature.tag,
      rewardAmount: reward,
      rewardUnit: strings.homePointsUnit,
      rewardDetail: feature.rewardDetail,
      actionLabel: feature.action?.label ?? strings.authContinue,
      onAction: action ?? () {},
    ),
    _ => const SizedBox.shrink(),
  };
}

Widget _retry(BuildContext context, VoidCallback onRetry) => AppSectionHeader(
  elementId: 'games.state.error',
  title: AppLocalizations.of(context).homeSectionError,
  actionLabel: AppLocalizations.of(context).homeRetry,
  onAction: onRetry,
);

void showGamesError(BuildContext context) {
  final strings = AppLocalizations.of(context);
  AppSheet.show<void>(
    context: context,
    elementId: 'games.action.error',
    child: Text(strings.homeSectionError),
  );
}
