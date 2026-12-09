import '../../../../shared/navigation/push_once.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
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
import 'widgets/mission_surface_card.dart';
import 'widgets/mission_ready_card.dart';
import 'widgets/mission_reward_button.dart';
import 'providers.dart';
import 'mission_page.dart';

import 'package:mygame_p2e/shared/widgets/quest_progress.dart'
    show QuestStepReward;

/// Platform actions from the server. Share stays disabled.
class PlatformScreen extends ConsumerStatefulWidget {
  const PlatformScreen({super.key});

  @override
  ConsumerState<PlatformScreen> createState() => _PlatformScreenState();
}

class _PlatformScreenState extends ConsumerState<PlatformScreen> {
  Result<MissionPage>? _result;
  Map<String, List<String>> _applied = const {};
  Set<String>? _visibleIds;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  Future<void> _load() async {
    final result = await loadMissionPage(ref, 'platform');
    if (mounted) setState(() => _result = result);
  }

  Future<void> _filter() async {
    final result = await openMissionFilter(
      context,
      ref,
      surface: 'platform',
      selection: _applied,
    );
    if (!mounted || result == null) return;
    setState(() {
      _applied = result.selection;
      _visibleIds = result.itemIds.toSet();
    });
  }

  String? _location(PlatformEntry entry) {
    if (entry.intent != PlatformIntent.open) return null;
    if (entry.targetId.startsWith('quest:')) {
      return AppLocations.quest(entry.targetId.substring('quest:'.length));
    }
    if (entry.targetId == 'shop') return AppLocations.shop;
    if (entry.targetId == 'profile') return AppLocations.profile;
    return null;
  }

  Future<void> _run(PlatformEntry entry) async {
    if (_busy) return;
    final location = _location(entry);
    if (location != null) {
      pushOnce(context, location);
      return;
    }
    if (entry.intent == PlatformIntent.launch) {
      await launchMissionTarget(
        context,
        ref,
        targetId: entry.targetId,
        kind: 'html5',
      );
      return;
    }
    if (entry.intent == PlatformIntent.invite) {
      final detail = await ref
          .read(missionsRepositoryProvider)
          .invite(entry.targetId);
      if (!mounted || detail is! Success<InviteDetail>) return;
      final strings = AppLocalizations.of(context);
      await AppSheet.show<void>(
        context: context,
        elementId: 'missions.platform.invite',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(detail.value.code),
            Text(detail.value.description),
            Text(detail.value.progressLabel),
            Text(detail.value.timing),
            AppButton(
              elementId: 'missions.platform.invite.copy',
              label: strings.missionCopyCode,
              onPressed: () =>
                  Clipboard.setData(ClipboardData(text: detail.value.code)),
            ),
            AppButton(
              elementId: 'missions.platform.invite.share',
              label: strings.missionShare,
              onPressed: null,
            ),
          ],
        ),
      );
      return;
    }
    if (entry.intent != PlatformIntent.claim) return;
    setState(() => _busy = true);
    final result = await claimMissionReward(
      context,
      ref,
      rewardId: entry.targetId,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (result != null) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final result = _result;
    return MissionPageFrame(
      elementId: 'missions.platform',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: switch (result) {
              null => const Center(child: CircularProgressIndicator()),
              Failure() => MissionLoadFailure(onRetry: _load),
              Success(:final value) => ListView(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: MissionMetrics.pageInset,
                ),
                children: [
                  MissionHeading(
                    title: value.title.isEmpty
                        ? strings.missionPlatformTitle
                        : value.title,
                    subtitle: value.subtitle,
                    action: MissionFilterButton(
                      elementId: 'missions.platform.filter-open',
                      label: strings.shopFilter,
                      onPressed: _filter,
                    ),
                  ),
                  for (final module in value.modules)
                    if (module is MissionSliderModule)
                      missionSlider(context, module)
                    else if (module is MissionPlatformModule) ...[
                      Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          vertical: MissionMetrics.pageInset,
                          horizontal: MissionMetrics.gap,
                        ),
                        child: Text(
                          module.title,
                          style: MissionText.sectionHeading,
                        ),
                      ),
                      for (final entry in module.entries)
                        if (_visibleIds == null ||
                            _visibleIds!.contains(entry.id))
                          if (entry.quest != null)
                            _questCard(context, entry)
                          else
                            MissionSurfaceCard(
                              title: entry.content.heading.isEmpty
                                  ? entry.title
                                  : entry.content.heading,
                              subtitle: entry.content.subtitle,
                              leading: missionArtwork(entry.content.iconUrl),
                              bodyPresentation:
                                  MissionCardBodyPresentation.precomposed,
                              body: missionPanels(
                                context,
                                entry.content.panels,
                              ),
                              actions: [
                                if (entry.intent == PlatformIntent.claim)
                                  MissionRewardButton(
                                    elementId:
                                        'missions.platform.entry.${entry.id}',
                                    label: entry.title,
                                    onPressed: _busy ? null : () => _run(entry),
                                  )
                                else
                                  AppButton(
                                    elementId:
                                        'missions.platform.entry.${entry.id}',
                                    label: entry.title,
                                    type: AppButtonType.tonal,
                                    size: AppButtonSize.small,
                                    family: AppButtonFamily.fill,
                                    onPressed:
                                        _busy ||
                                            (entry.intent ==
                                                    PlatformIntent.open &&
                                                _location(entry) == null)
                                        ? null
                                        : () => _run(entry),
                                  ),
                              ],
                            ),
                    ],
                ],
              ),
            },
          ),
        ],
      ),
    );
  }

  Widget _questCard(BuildContext context, PlatformEntry entry) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final quest = entry.quest!;
    String count(int n) => formatCount(n, languageCode: language);
    return MissionReadyQuestCard(
      elementId: 'missions.platform.quest.${entry.id}',
      leading: missionArtwork(entry.content.iconUrl),
      gameName: entry.content.heading,
      creator: entry.content.subtitle,
      rewards: [
        for (final step in quest.steps)
          QuestStepReward(
            amount: step.completed
                ? formatGain(step.rewardPoints, languageCode: language)
                : count(step.rewardPoints),
            unit: strings.homePointsUnit,
          ),
      ],
      completed: quest.completedSteps,
      started: quest.started,
      status: strings.missionQuestProgress(
        count(quest.completedSteps),
        count(quest.steps.length),
      ),
      earned: count(quest.earnedPoints),
      possible: count(quest.possiblePoints),
      unit: strings.homePointsUnit,
      actionLabel: entry.title,
      onAction: _busy ? null : () => _run(entry),
    );
  }
}
