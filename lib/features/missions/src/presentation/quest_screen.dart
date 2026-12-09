import 'widgets/mission_quest_terminal_actions.dart';
import 'widgets/mission_survey_result.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
import 'widgets/mission_heading.dart';
import 'widgets/mission_ready_card.dart';
import 'widgets/mission_quest_steps.dart';
import 'providers.dart';
import 'mission_page.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';
import 'package:mygame_p2e/shared/widgets/quest_progress.dart'
    show QuestStepReward;

/// One quest. Finishing it does not claim the reward.
class QuestScreen extends ConsumerStatefulWidget {
  const QuestScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<QuestScreen> createState() => _QuestScreenState();
}

class _QuestScreenState extends ConsumerState<QuestScreen> {
  Result<MissionQuestDetail>? _result;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  Future<void> _load() async {
    final result = await ref.read(missionsRepositoryProvider).quest(widget.id);
    if (mounted) setState(() => _result = result);
  }

  Future<void> _claim(MissionQuestDetail detail) async {
    final rewardId = detail.rewardId;
    if (_busy || rewardId == null || detail.rewardClaimed) return;
    setState(() => _busy = true);
    try {
      final result = await claimMissionReward(context, ref, rewardId: rewardId);
      if (mounted && result != null) await _load();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    if (result case Success<MissionQuestDetail>(:final value)
        when value.state == MissionQuestState.completed) {
      final strings = AppLocalizations.of(context);
      final language = Localizations.localeOf(context).languageCode;
      return MissionPageFrame(
        elementId: 'missions.quest.completed',
        terminal: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: MissionMetrics.pageInset,
                ),
                children: [
                  MissionSurveyResult(
                    title: strings.missionQuestCompleted,
                    subtitle: strings.missionAllStepsComplete(
                      value.content.heading.isEmpty
                          ? value.quest.game.name
                          : value.content.heading,
                      formatCount(
                        value.checklist.length,
                        languageCode: language,
                      ),
                    ),
                    completed: true,
                    artwork: MissionResultArtwork.quest,
                    rows: [
                      for (final row in value.content.rows)
                        (label: row.label, value: row.value),
                    ],
                    reward:
                        '${formatCount(value.content.rewardPoints, languageCode: language)} ${strings.homePointsUnit}',
                    rewardLabel: strings.missionFinalReward,
                  ),
                ],
              ),
            ),
            MissionQuestTerminalActions(
              viewLabel: strings.missionViewQuests,
              claimLabel: value.rewardClaimed
                  ? strings.missionClaimed
                  : strings.missionClaimReward,
              onView: () => context.go(AppLocations.missionGames),
              onClaim: _busy || value.rewardClaimed || value.rewardId == null
                  ? null
                  : () => _claim(value),
            ),
          ],
        ),
      );
    }
    return MissionPageFrame(
      elementId: 'missions.quest',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (result == null)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else
            switch (result) {
              Failure() => MissionLoadFailure(onRetry: _load),
              Success(:final value) => Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsetsDirectional.all(
                    MissionMetrics.pageInset,
                  ),
                  child: _QuestBody(
                    detail: value,
                    busy: _busy,
                    onPlay: value.state == MissionQuestState.active
                        ? () => launchMissionTarget(
                            context,
                            ref,
                            targetId: value.quest.game.gameId,
                            kind: 'html5',
                          )
                        : null,
                    onClaim:
                        value.state == MissionQuestState.completed &&
                            !value.rewardClaimed &&
                            value.rewardId != null
                        ? () => _claim(value)
                        : null,
                    onViewQuests: value.state == MissionQuestState.completed
                        ? () => context.go(AppLocations.missionGames)
                        : null,
                  ),
                ),
              ),
            },
        ],
      ),
    );
  }
}

class _QuestBody extends StatelessWidget {
  const _QuestBody({
    required this.detail,
    required this.busy,
    required this.onPlay,
    required this.onClaim,
    required this.onViewQuests,
  });

  final MissionQuestDetail detail;
  final bool busy;
  final VoidCallback? onPlay;
  final VoidCallback? onClaim;
  final VoidCallback? onViewQuests;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final quest = detail.quest;
    String count(int value) => formatCount(value, languageCode: language);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MissionHeading(
          title: detail.content.heading.isEmpty
              ? quest.game.name
              : detail.content.heading,
          subtitle: detail.content.subtitle,
        ),
        MissionReadyQuestCard(
          elementId: 'missions.quest.card',
          icon: NetworkImage(quest.game.icon.toString()),
          gameName: quest.game.name,
          creator: quest.game.creator,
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
            count(
              detail.checklist.isEmpty
                  ? quest.completedSteps
                  : detail.checklist.where((step) => step.done).length,
            ),
            count(
              detail.checklist.isEmpty
                  ? quest.steps.length
                  : detail.checklist.length,
            ),
          ),
          earned: count(quest.earnedPoints),
          possible: count(quest.possiblePoints),
          unit: strings.homePointsUnit,
          actionLabel: detail.rewardClaimed
              ? strings.missionClaimed
              : onClaim != null
              ? strings.missionClaimReward
              : strings.missionPlayGame(quest.game.name),
          onAction: busy ? null : onClaim ?? onPlay,
        ),
        ...missionSections(context, detail.content),
        if (detail.checklist.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.all(
              MissionMetrics.ticketNotch,
            ),
            child: Text(strings.missionStepsTitle, style: ShopText.bodyStrong),
          ),
        if (detail.checklist.isNotEmpty)
          MissionQuestSteps(
            steps: [
              for (final step in detail.checklist)
                (title: step.title, done: step.done),
            ],
          ),
        if (onViewQuests != null)
          AppButton(
            elementId: 'missions.quest.view',
            label: strings.missionViewQuests,
            type: AppButtonType.text,
            onPressed: onViewQuests,
          ),
      ],
    );
  }
}
