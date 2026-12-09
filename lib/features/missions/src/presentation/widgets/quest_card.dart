import 'quest_entrance.dart';

import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:mygame_p2e/shared/widgets/game_info_row.dart';
import 'package:mygame_p2e/shared/widgets/reward_badge.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/countdown.dart';

import 'package:mygame_p2e/shared/widgets/quest_progress.dart';

import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';

/// One piece of the localized quest status. Numbers use the number style.
@immutable
class QuestStatusPart {
  const QuestStatusPart(this.text, {this.numeric = false}) : assert(text != '');
  final String text;
  final bool numeric;
}

/// Display-ready total reward: earned of possible, with one unit.
@immutable
class QuestTotal {
  const QuestTotal({
    required this.earned,
    required this.possible,
    required this.unit,
  });
  final String earned, possible, unit;
}

/// Presentational Mission and Quest card `18457:13272`. Every string arrives
/// display-ready; the caller owns formatting, time and navigation.
class QuestCard extends StatelessWidget {
  const QuestCard({
    super.key,
    required this.elementId,
    required this.icon,
    required this.gameName,
    required this.creator,
    required this.actionLabel,
    required this.rewards,
    required this.completed,
    required this.started,
    required this.progressLabel,
    required this.status,
    required this.total,
    required this.countdown,
    required this.countdownLabel,
    this.caption,
    this.showMark = true,
    this.onAction,
    this.runtimeLocator,
    this.countdownChild,
    this.entranceIndex = 0,
  }) : assert(status.length > 0);

  final String elementId, gameName, creator, actionLabel;
  final ImageProvider icon;
  final List<QuestStepReward> rewards;
  final int completed;
  final bool started;
  final String progressLabel, countdownLabel;
  final List<QuestStatusPart> status;
  final QuestTotal total;
  final List<CountdownUnit> countdown;
  final String? caption;
  final bool showMark;
  final VoidCallback? onAction;
  final UiRuntimeLocator? runtimeLocator;
  final Widget? countdownChild;
  final int entranceIndex;

  static const _radius = BorderRadiusDirectional.all(
    Radius.circular(HomeTokens.questRadius),
  );

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return QuestEntrance(
      index: entranceIndex,
      child: ElementIdentity(
        elementId: elementId,
        runtimeLocator: UiIdentityScope.resolve(
          context,
          override: runtimeLocator,
        ),
        componentId: 'quest.card',
        structureRef: 'quest.card',
        fileKey: DesignSource.legacyDevelopmentFileKey,
        variantId: dark ? '18457:13272' : '18457:15685',
        componentSetId: null,
        rawSetName: 'Game Card',
        rawVariantName: started ? 'started' : 'not-started',
        variants: {'started': started.toString()},
        resolved: const {},
        declared: {'steps': rewards.length, 'completed': completed},
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: HomeStrokes.quest.resolve(context),
            borderRadius: _radius,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: HomeRoles.questSurface.resolve(context),
              borderRadius: _radius,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GameInfoRow(
                  elementId: '$elementId.info',
                  layout: GameInfoLayout.quest,
                  icon: icon,
                  name: gameName,
                  creator: creator,
                  actionLabel: actionLabel,
                  caption: caption,
                  showMark: showMark,
                  onAction: onAction,
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: HomeTokens.questBodyPadHorizontal,
                  ),
                  child: QuestPanel(
                    elementId: elementId,
                    rewards: rewards,
                    completed: completed,
                    started: started,
                    progressLabel: progressLabel,
                    status: status,
                    total: total,
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.all(
                    HomeTokens.questFooterPadding,
                  ),
                  child:
                      countdownChild ??
                      Countdown(
                        elementId: '$elementId.countdown',
                        units: countdown,
                        semanticLabel: countdownLabel,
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

/// Source divider: a centered stroke on the bottom edge of the track area.
class _BottomRule extends CustomPainter {
  _BottomRule(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      Paint()
        ..color = color
        ..strokeWidth = HomeTokens.questDividerWidth,
    );
  }

  @override
  bool shouldRepaint(_BottomRule oldDelegate) => oldDelegate.color != color;
}

/// Shared source body for Home and Mission. Header/footer remain caller-owned.
class QuestPanel extends StatelessWidget {
  const QuestPanel({
    super.key,
    required this.elementId,
    required this.rewards,
    required this.completed,
    required this.started,
    required this.progressLabel,
    required this.status,
    required this.total,
    this.presentation = QuestProgressPresentation.home,
  });
  final String elementId, progressLabel;
  final List<QuestStepReward> rewards;
  final int completed;
  final bool started;
  final List<QuestStatusPart> status;
  final QuestTotal total;
  final QuestProgressPresentation presentation;
  @override
  Widget build(BuildContext context) {
    final statusColor = HomeRoles.questStatus.resolve(context);
    return ClipRRect(
      borderRadius: const BorderRadiusDirectional.all(
        Radius.circular(HomeTokens.questPanelRadius),
      ),
      child: ColoredBox(
        color: HomeRoles.questPanel.resolve(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomPaint(
              foregroundPainter: _BottomRule(
                HomeRoles.questDivider.resolve(context),
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  HomeTokens.questTrackPadHorizontal,
                  presentation == QuestProgressPresentation.mission
                      ? MissionMetrics.readyTrackInsetTop
                      : HomeTokens.questTrackInsetTop,
                  HomeTokens.questTrackPadHorizontal,
                  presentation == QuestProgressPresentation.mission
                      ? MissionMetrics.readyTrackInsetBottom
                      : HomeTokens.questTrackInsetBottom,
                ),
                child: QuestProgress(
                  elementId: '$elementId.progress',
                  rewards: rewards,
                  completed: completed,
                  started: started,
                  semanticLabel: progressLabel,
                  presentation: presentation,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.all(
                HomeTokens.questDetailsPadding,
              ),
              child: MediaQuery.textScalerOf(context).scale(1) > 1
                  ? Wrap(
                      spacing: HomeTokens.questDetailsGap,
                      runSpacing: HomeTokens.questDetailsGap,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Wrap(
                          spacing: HomeTokens.questStatusGap,
                          children: [
                            for (final part in status)
                              Text(
                                part.text,
                                style:
                                    (part.numeric
                                            ? HomeText.questStatusNumber
                                            : HomeText.questStatus)
                                        .copyWith(color: statusColor),
                              ),
                          ],
                        ),
                        RewardBadge(
                          elementId: '$elementId.total',
                          appearance: RewardBadgeAppearance.total,
                          amount: total.earned,
                          secondaryAmount: total.possible,
                          unit: total.unit,
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: HomeTokens.questStatusGap,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              for (final part in status)
                                Text(
                                  part.text,
                                  style:
                                      (part.numeric
                                              ? HomeText.questStatusNumber
                                              : HomeText.questStatus)
                                          .copyWith(color: statusColor),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: HomeTokens.questDetailsGap),
                        RewardBadge(
                          elementId: '$elementId.total',
                          appearance: RewardBadgeAppearance.total,
                          amount: total.earned,
                          secondaryAmount: total.possible,
                          unit: total.unit,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
