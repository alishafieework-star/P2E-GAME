import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/balance/balance.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../shared/navigation/app_locations.dart';
import '../../../../shared/widgets/mission_reward_feedback.dart';
import '../domain/mission_flow.dart';
import '../domain/models.dart';
import 'providers.dart';
import 'mission_commands.dart';
import 'mission_page.dart';
import 'widgets/mission_carousel.dart';
import 'widgets/mission_campaign_banner.dart';
import 'widgets/mission_category_tile.dart';
import 'widgets/mission_ready_card.dart';
import 'widgets/mission_task_card.dart';
import 'widgets/mission_task_sheet.dart';
import 'widgets/mission_surface_card.dart';
import 'widgets/mission_task_carousel.dart';

/// Mission tab and its drill-down placements.
///
/// Module order comes from [MissionPage]. A repeated tap does not push twice.
class MissionScreen extends ConsumerStatefulWidget {
  const MissionScreen({super.key, this.placement = 'mission'});

  final String placement;

  @override
  ConsumerState<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends ConsumerState<MissionScreen> {
  var _opening = false;

  void _celebrate(int points) {
    final strings = AppLocalizations.of(context);
    final amount = formatGain(
      points,
      languageCode: Localizations.localeOf(context).languageCode,
    );
    showMissionReward(context, message: strings.missionRewardAdded(amount));
  }

  Future<void> _openTask(MissionTask task) async {
    if (_opening) return;
    setState(() => _opening = true);
    final operation = await AppSheet.show<MissionOperation>(
      context: context,
      elementId: 'missions.task.detail',
      child: _TaskDetailLoader(taskId: task.id),
    );
    if (!mounted) return;
    setState(() => _opening = false);
    if (operation != null && operation.succeeded) {
      ref.invalidate(balanceProvider);
      ref.invalidate(questBoardProvider);
      ref.invalidate(missionPageProvider);
      if (operation.fresh) _celebrate(operation.rewardPoints);
    }
  }

  Future<void> _open(String location) async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      await context.push(location);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  Future<void> _claim(MissionTask task) async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      await claimMissionReward(context, ref, rewardId: task.rewardId);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final page = ref.watch(missionPageProvider(widget.placement));
    final root = widget.placement == 'mission';
    return MissionPageFrame(
      elementId: 'missions.page',
      root: root,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: page.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => _MissionMessage(
                message: strings.missionCouldNotLoad,
                action: strings.shopRetry,
                onPressed: () =>
                    ref.invalidate(missionPageProvider(widget.placement)),
              ),
              data: (value) {
                if (value.modules.isEmpty) {
                  return _MissionMessage(message: strings.missionEmpty);
                }
                return ListView.builder(
                  key: PageStorageKey('missions.${widget.placement}'),
                  padding: const EdgeInsetsDirectional.all(
                    MissionMetrics.pageInset,
                  ),
                  itemCount: value.modules.length + 1,
                  itemBuilder: (_, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: MissionMetrics.ticketNotch,
                          bottom: MissionMetrics.carouselGap,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: MissionMetrics.rootHeadingHeight,
                          ),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              root
                                  ? strings.navMission
                                  : widget.placement == 'ready'
                                  ? strings.missionReadyTitle
                                  : strings.missionWaitingTitle,
                              style: ShopText.page,
                            ),
                          ),
                        ),
                      );
                    }
                    final moduleIndex = index - 1;
                    return Padding(
                      padding: EdgeInsetsDirectional.only(
                        bottom: moduleIndex == value.modules.length - 1
                            ? 0
                            : MissionMetrics.sectionGap,
                      ),
                      child: _module(
                        strings,
                        value,
                        value.modules[moduleIndex],
                        moduleIndex,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _taskCard(
    AppLocalizations strings,
    MissionPage page,
    MissionTask task,
    int moduleIndex,
    int taskIndex,
    String language, {
    MissionCardSpacing spacing = MissionCardSpacing.list,
  }) {
    Quest? quest;
    for (final candidate in page.quests.quests) {
      if (candidate.id == task.questId) quest = candidate;
    }
    if (quest != null &&
        (task.state == MissionTaskState.ready ||
            task.state == MissionTaskState.claimed)) {
      return MissionReadyQuestCard(
        claimed: task.state == MissionTaskState.claimed,
        spacing: spacing,
        elementId: 'missions.ready.quest:${quest.id}',
        icon: NetworkImage(quest.game.icon.toString()),
        gameName: quest.game.name,
        creator: quest.game.creator,
        rewards: [
          for (final step in quest.steps)
            QuestStepReward(
              amount: step.completed
                  ? formatGain(step.rewardPoints, languageCode: language)
                  : formatCount(step.rewardPoints, languageCode: language),
              unit: strings.homePointsUnit,
            ),
        ],
        completed: quest.completedSteps,
        started: quest.started,
        status: strings.missionQuestProgress(
          formatCount(quest.completedSteps, languageCode: language),
          formatCount(quest.steps.length, languageCode: language),
        ),
        earned: formatCount(quest.earnedPoints, languageCode: language),
        possible: formatCount(quest.possiblePoints, languageCode: language),
        unit: strings.homePointsUnit,
        actionLabel: task.state == MissionTaskState.claimed
            ? strings.missionClaimed
            : strings.missionClaimReward,
        onAction: _opening || task.state != MissionTaskState.ready
            ? null
            : () => _claim(task),
      );
    }
    return MissionTaskCard(
      spacing: spacing,
      elementId: 'missions.task.row:$moduleIndex-$taskIndex',
      title: task.content.heading.isEmpty ? task.title : task.content.heading,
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
      onOpen: _opening ? null : () => _openTask(task),
      actionLabel: switch (task.state) {
        MissionTaskState.waiting => strings.missionPending,
        MissionTaskState.claimed => strings.missionClaimed,
        _ => strings.missionClaimReward,
      },
      onAction: task.state == MissionTaskState.ready && !_opening
          ? () => _claim(task)
          : null,
    );
  }

  Widget _module(
    AppLocalizations strings,
    MissionPage page,
    MissionModule module,
    int index,
  ) {
    final language = Localizations.localeOf(context).languageCode;
    return switch (module) {
      MissionSliderModule(:final slides) => MissionCarousel(
        elementId: 'missions.${module.id}',
        children: [
          for (var i = 0; i < slides.length; i++)
            MissionCampaignBanner(
              elementId: 'missions.slide.item:$i',
              title: slides[i].title,
              caption: slides[i].caption,
              description: slides[i].description,
              image: slides[i].imageUrl.hasScheme
                  ? NetworkImage(slides[i].imageUrl.toString())
                  : null,
              onPressed:
                  _opening || slides[i].action.intent != MissionIntent.open
                  ? null
                  : () =>
                        _open(AppLocations.campaign(slides[i].action.targetId)),
            ),
        ],
      ),
      MissionCategoryModule(:final categories) => LayoutBuilder(
        builder: (context, constraints) => Wrap(
          spacing: MissionMetrics.gap,
          runSpacing: MissionMetrics.gap,
          children: [
            for (final category in categories)
              SizedBox(
                width: category.wide
                    ? constraints.maxWidth
                    : (constraints.maxWidth - MissionMetrics.gap) / 2,
                child: MissionCategoryTile(
                  elementId: 'missions.category.${category.id}',
                  title: category.title,
                  detail: category.summary,
                  completed: category.completedCount == null
                      ? ''
                      : formatCount(
                          category.completedCount!,
                          languageCode: language,
                        ),
                  total: category.totalCount == null
                      ? ''
                      : formatCount(
                          category.totalCount!,
                          languageCode: language,
                        ),
                  outOf: strings.missionOutOf,
                  progress: category.progress,
                  rewards:
                      '${formatGain(category.rewardPoints, languageCode: language)} ${strings.homePointsUnit}',
                  tokens: category.rewardTokens == 0
                      ? ''
                      : '${formatGain(category.rewardTokens, languageCode: language)} ${strings.missionTokenUnit}',
                  badge: category.badge == 0
                      ? ''
                      : formatCount(category.badge, languageCode: language),
                  wide: category.wide,
                  glyph: switch (category.id) {
                    'games' => MissionCategoryGlyph.games,
                    'apps' => MissionCategoryGlyph.apps,
                    'surveys' => MissionCategoryGlyph.surveys,
                    'platform' => MissionCategoryGlyph.platform,
                    _ => MissionCategoryGlyph.qa,
                  },
                  onPressed:
                      _opening || AppLocations.missionChild(category.id) == null
                      ? null
                      : () => _open(AppLocations.missionChild(category.id)!),
                ),
              ),
          ],
        ),
      ),
      MissionTaskModule(:final id, :final tasks) => Column(
        key: ValueKey(id),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.placement == 'mission' &&
              (id == 'ready' || id == 'waiting'))
            AppSectionHeader(
              elementId: 'missions.$id.header',
              title: id == 'ready'
                  ? strings.missionReadyTitle
                  : strings.missionWaitingTitle,
              actionLabel: strings.shopViewAll,
              actionChevron: false,
              onAction: _opening
                  ? null
                  : () => _open(AppLocations.missionChild(id)!),
            ),
          if (widget.placement == 'mission' &&
              (id == 'ready' || id == 'waiting')) ...[
            const SizedBox(height: MissionMetrics.gap),
            MissionTaskCarousel(
              elementId: 'missions.$id',
              presentation: id == 'ready'
                  ? MissionTaskCarouselPresentation.ready
                  : MissionTaskCarouselPresentation.waiting,
              children: [
                for (var i = 0; i < tasks.length; i++)
                  _taskCard(
                    strings,
                    page,
                    tasks[i],
                    index,
                    i,
                    language,
                    spacing: MissionCardSpacing.carousel,
                  ),
              ],
            ),
          ] else
            for (var i = 0; i < tasks.length; i++)
              _taskCard(strings, page, tasks[i], index, i, language),
        ],
      ),
      MissionAppModule(:final title, :final apps) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Text(title), for (final app in apps) Text(app.title)],
      ),
      MissionQaModule(:final items) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final item in items) Text(item.title)],
      ),
      MissionSurveyModule(:final title, :final items) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Text(title), for (final item in items) Text(item.title)],
      ),
      MissionPlatformModule(:final title, :final entries) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Text(title), for (final entry in entries) Text(entry.title)],
      ),
    };
  }
}

class _MissionMessage extends StatelessWidget {
  const _MissionMessage({required this.message, this.action, this.onPressed});

  final String message;
  final String? action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(message),
        if (action != null)
          AppButton(
            elementId: 'missions.page.retry',
            label: action!,
            onPressed: onPressed,
          ),
      ],
    );
  }
}

class _TaskDetailLoader extends ConsumerStatefulWidget {
  const _TaskDetailLoader({required this.taskId});

  final String taskId;

  @override
  ConsumerState<_TaskDetailLoader> createState() => _TaskDetailLoaderState();
}

class _TaskDetailLoaderState extends ConsumerState<_TaskDetailLoader> {
  Result<MissionTaskDetail>? _result;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  Future<void> _load() async {
    final result = await ref
        .read(missionsRepositoryProvider)
        .task(widget.taskId);
    if (mounted) setState(() => _result = result);
  }

  Future<void> _claim(MissionTaskDetail detail) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await claimMissionReward(
        context,
        ref,
        rewardId: detail.rewardId,
        feedback: false,
      );
      if (mounted && result != null) Navigator.of(context).pop(result);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final result = _result;
    if (result == null) {
      return const Padding(
        padding: EdgeInsetsDirectional.all(MissionMotion.dialogGap),
        child: CircularProgressIndicator(),
      );
    }
    if (result case Failure()) {
      return MissionTaskSheet(
        title: strings.missionCouldNotLoad,
        rows: const [],
        steps: const [],
        primaryElementId: 'missions.task.detail.close',
        primaryLabel: strings.missionClose,
        onPrimary: () => Navigator.of(context).pop(),
      );
    }
    final detail = (result as Success<MissionTaskDetail>).value;
    final waiting = detail.state == MissionTaskState.waiting;
    final ready = detail.state == MissionTaskState.ready && !_busy;
    return MissionTaskSheet(
      title: detail.title,
      rewardLabel: strings.missionReward,
      reward:
          '${formatCount(detail.rewardPoints, languageCode: Localizations.localeOf(context).languageCode)} ${strings.homePointsUnit}',
      steps: [
        for (final step in detail.steps) (title: step.title, done: step.done),
      ],
      rows: [
        for (final row in detail.rows) MissionSheetLine(row.label, row.value),
      ],
      primaryElementId: waiting
          ? 'missions.task.detail.got-it'
          : ready
          ? 'missions.task.detail.claim'
          : 'missions.task.detail.close',
      primaryLabel: waiting
          ? strings.missionGotIt
          : ready
          ? strings.missionClaimReward
          : strings.missionClose,
      onPrimary: waiting || !ready
          ? () => Navigator.of(context).pop()
          : () => _claim(detail),
      secondaryElementId: ready ? 'missions.task.detail.close' : null,
      secondaryLabel: ready ? strings.missionClose : null,
      onSecondary: ready ? () => Navigator.of(context).pop() : null,
    );
  }
}
