import '../../../../shared/navigation/push_once.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_motion.g.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../shared/navigation/app_locations.dart';
import '../domain/mission_flow.dart';
import 'mission_actions.dart';
import 'mission_commands.dart';
import 'mission_content.dart';
import 'mission_filter.dart';
import 'widgets/mission_heading.dart';
import 'widgets/mission_filter_button.dart';
import 'mission_page.dart';
import 'widgets/mission_task_card.dart';
import 'widgets/mission_game_row.dart';
import 'widgets/mission_games_tabs.dart';

/// Games lists. The two tabs are one route, and each keeps its own scroll.
class GamesScreen extends ConsumerStatefulWidget {
  const GamesScreen({super.key});

  @override
  ConsumerState<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends ConsumerState<GamesScreen>
    with TickerProviderStateMixin {
  final _offsets = [0.0, 0.0];
  var _tabVersion = 0;
  var _tab = 0;
  final _claiming = <String>{};
  Result<MissionPage>? _forYou;
  Result<MissionPage>? _all;
  Map<String, List<String>> _applied = const {};
  Set<String>? _visibleIds;
  late final AnimationController _handoff = AnimationController(
    vsync: this,
    duration: MissionMotion.gamesPageEnter,
    value: 1,
  );

  @override
  void dispose() {
    _handoff.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() async {
      await _load('games');
      await _load('games-all');
    });
  }

  Duration _enter(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : MissionMotion.gamesPageEnter;

  bool _pageHasSlider(Result<MissionPage>? result) =>
      result is Success<MissionPage> &&
      result.value.modules.any((module) => module is MissionSliderModule);

  void _selectTab(int index) {
    if (_tab == index) return;
    setState(() {
      _tab = index;
      _tabVersion++;
    });
    final target = _pageHasSlider(index == 0 ? _forYou : _all) ? 1.0 : 0.0;
    _handoff.duration = _enter(context);
    _handoff.animateTo(target);
  }

  Future<void> _load(String placement) async {
    final result = await loadMissionPage(ref, placement);
    if (!mounted) return;
    setState(() {
      if (placement == 'games') {
        _forYou = result;
      } else {
        _all = result;
      }
    });
  }

  Future<void> _claim(MissionTask task) async {
    if (!_claiming.add(task.rewardId)) return;
    setState(() {});
    try {
      final result = await claimMissionReward(
        context,
        ref,
        rewardId: task.rewardId,
      );
      if (mounted && result != null) {
        await _load('games');
        if (mounted) await _load('games-all');
      }
    } finally {
      if (mounted) setState(() => _claiming.remove(task.rewardId));
    }
  }

  Future<void> _filter() async {
    final result = await openMissionFilter(
      context,
      ref,
      surface: 'games',
      selection: _applied,
    );
    if (!mounted || result == null) return;
    setState(() {
      _applied = result.selection;
      _visibleIds = result.itemIds.toSet();
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final result = _tab == 0 ? _forYou : _all;
    final selectedTab = _tab;
    final version = _tabVersion;
    final page = result is Success<MissionPage> ? result.value : null;
    final list = _GamesList(
      key: ValueKey(_tab),
      storageKey: _tab == 0 ? 'for-you' : 'all',
      result: result,
      initialOffset: _offsets[_tab],
      onOffset: (value) {
        if (version == _tabVersion) _offsets[selectedTab] = value;
      },
      visibleIds: _visibleIds,
      claiming: _claiming,
      onClaim: _claim,
      onRetry: () => _load(_tab == 0 ? 'games' : 'games-all'),
    );
    return MissionPageFrame(
      elementId: 'missions.games',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (page != null)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: MissionMetrics.pageInset,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MissionHeading(
                    spacing: MissionHeadingSpacing.tabs,
                    title: page.title,
                    subtitle: page.subtitle,
                    action: MissionFilterButton(
                      elementId: 'missions.games.filter-open',
                      label: strings.shopFilter,
                      onPressed: _filter,
                    ),
                  ),
                  _GamesSliderSlot(
                    animation: _handoff,
                    module: _forYou is Success<MissionPage>
                        ? _sliderOf(_forYou as Success<MissionPage>)
                        : null,
                  ),
                  MissionGamesTabs(
                    selected: _tab == 0
                        ? MissionGamesTab.forYou
                        : MissionGamesTab.all,
                    forYouLabel: strings.missionForYou,
                    allLabel: strings.missionAllGames,
                    onChanged: (tab) => _selectTab(tab.index),
                  ),
                  const SizedBox(height: MissionMetrics.pageInset),
                ],
              ),
            ),
          Expanded(
            child: AnimatedSwitcher(
              layoutBuilder: (current, previous) => Stack(
                children: [
                  for (final child in previous) IgnorePointer(child: child),
                  ?current,
                ],
              ),
              duration: _enter(context),
              child: list,
            ),
          ),
        ],
      ),
    );
  }
}

MissionSliderModule? _sliderOf(Success<MissionPage> page) {
  for (final module in page.value.modules) {
    if (module is MissionSliderModule) return module;
  }
  return null;
}

class _GamesSliderSlot extends StatelessWidget {
  const _GamesSliderSlot({required this.animation, required this.module});

  final Animation<double> animation;
  final MissionSliderModule? module;

  @override
  Widget build(BuildContext context) {
    final module = this.module;
    if (module == null) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final factor = animation.value;
        return ClipRect(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: factor,
            child: Opacity(opacity: factor, child: child),
          ),
        );
      },
      child: Column(
        children: [
          const SizedBox(height: MissionMetrics.pageInset),
          missionSlider(context, module),
          const SizedBox(height: MissionMetrics.pageInset),
        ],
      ),
    );
  }
}

class _GamesList extends ConsumerStatefulWidget {
  const _GamesList({
    super.key,
    required this.storageKey,
    required this.result,
    required this.initialOffset,
    required this.onOffset,
    required this.visibleIds,
    required this.claiming,
    required this.onClaim,
    required this.onRetry,
  });

  final String storageKey;
  final Result<MissionPage>? result;
  final double initialOffset;
  final ValueChanged<double> onOffset;
  final Set<String>? visibleIds;
  final Set<String> claiming;
  final Future<void> Function(MissionTask) onClaim;
  final VoidCallback onRetry;

  @override
  ConsumerState<_GamesList> createState() => _GamesListState();
}

class _GamesListState extends ConsumerState<_GamesList> {
  late final controller = ScrollController(
    initialScrollOffset: widget.initialOffset,
    keepScrollOffset: false,
  )..addListener(_offsetChanged);
  void _offsetChanged() => widget.onOffset(controller.offset);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  String get storageKey => widget.storageKey;
  Result<MissionPage>? get result => widget.result;
  Set<String>? get visibleIds => widget.visibleIds;
  Set<String> get claiming => widget.claiming;
  Future<void> Function(MissionTask) get onClaim => widget.onClaim;
  VoidCallback get onRetry => widget.onRetry;
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final result = this.result;
    if (result == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (result is Failure) {
      return Column(
        children: [
          Text(strings.missionCouldNotLoad),
          AppButton(
            elementId: 'missions.games.retry',
            label: strings.shopRetry,
            onPressed: onRetry,
          ),
        ],
      );
    }
    final tasks = [
      for (final module in (result as Success<MissionPage>).value.modules)
        if (module is MissionTaskModule)
          for (final task in module.tasks)
            if (visibleIds == null || visibleIds!.contains(task.id)) task,
    ];
    final language = Localizations.localeOf(context).languageCode;
    return ListView(
      key: PageStorageKey(storageKey),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MissionMetrics.pageInset,
      ),
      controller: controller,
      children: [
        for (final module
            in result.value.modules.whereType<MissionTaskModule>())
          if (module.title.isNotEmpty) ...[
            AppSectionHeader(
              elementId: 'missions.games.${module.id}.header',
              title: module.title,
            ),
            const SizedBox(height: MissionMetrics.gap),
          ],
        if (tasks.isEmpty) Text(strings.missionEmpty),
        if (result.value.modules.whereType<MissionTaskModule>().every(
          (module) => module.variant == 'compact',
        ))
          DecoratedBox(
            decoration: BoxDecoration(
              color: SkinTheme.of(context)
                  .valuesFor(Theme.of(context).brightness)
                  .color('Surface Container/Base'),
              borderRadius: BorderRadiusDirectional.circular(
                MissionMetrics.panelRadius,
              ),
            ),
            child: Column(
              children: [
                for (final (index, task) in tasks.indexed) ...[
                  if (index > 0)
                    Divider(
                      height: MissionMetrics.choiceStroke,
                      color: SkinTheme.of(context)
                          .valuesFor(Theme.of(context).brightness)
                          .color('Surface Container/High'),
                    ),
                  MissionGameRow(
                    title: task.title,
                    icon: task.content.iconUrl == null
                        ? null
                        : NetworkImage(task.content.iconUrl.toString()),
                    onPressed: task.gameId == null
                        ? null
                        : () => pushOnce(
                            context,
                            AppLocations.gameOn(
                              AppLocations.missionGames,
                              task.gameId!,
                            ),
                          ),
                  ),
                ],
              ],
            ),
          )
        else
          for (final (index, task) in tasks.indexed)
            MissionTaskCard(
              elementId: 'missions.games.$storageKey.row:$index',
              title: task.content.heading.isEmpty
                  ? task.title
                  : task.content.heading,
              subtitle: task.content.subtitle,
              description: task.content.description,
              note: task.content.note,
              icon: task.content.iconUrl == null
                  ? null
                  : NetworkImage(task.content.iconUrl.toString()),
              detail:
                  '${formatGain(task.rewardPoints, languageCode: language)} ${strings.homePointsUnit}',
              supportingText: task.content.panels.isEmpty
                  ? ''
                  : task.content.panels.first.description,
              tokens: task.content.rewardTokens == 0
                  ? ''
                  : '${formatGain(task.content.rewardTokens, languageCode: language)} ${strings.missionTokenUnit}',
              progress: task.progress,
              body: task.content.panels.isEmpty
                  ? null
                  : missionPanels(context, task.content.panels),
              rewardAction: task.state == MissionTaskState.ready,
              actionLabel: task.state == MissionTaskState.claimed
                  ? strings.missionClaimed
                  : task.state == MissionTaskState.ready
                  ? strings.missionClaimReward
                  : strings.homePlayNow,
              onOpen: task.questId == null
                  ? null
                  : () => pushOnce(context, AppLocations.quest(task.questId!)),
              onAction: task.state == MissionTaskState.ready
                  ? claiming.contains(task.rewardId)
                        ? null
                        : () => onClaim(task)
                  : task.gameId == null ||
                        task.state == MissionTaskState.claimed ||
                        task.state == MissionTaskState.ended
                  ? null
                  : () => launchMissionTarget(
                      context,
                      ref,
                      targetId: task.gameId!,
                      kind: 'html5',
                    ),
            ),
      ],
    );
  }
}
