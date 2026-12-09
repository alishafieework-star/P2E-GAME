import 'widgets/mission_survey_terminal_actions.dart';
import '../../../../shared/navigation/push_once.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_motion.g.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../shared/navigation/app_locations.dart';
import '../../../../shared/widgets/confirmation_toast.dart';
import '../domain/mission_flow.dart';
import 'providers.dart';
import 'mission_page.dart';
import 'mission_content.dart';
import 'widgets/mission_heading.dart';
import 'widgets/mission_surface_card.dart';
import 'widgets/mission_filter_button.dart';
import 'widgets/mission_survey_choice.dart';
import 'widgets/mission_survey_result.dart';
import 'widgets/mission_receipt.dart';
import 'widgets/mission_card_badge.dart';
import 'widgets/mission_reward_button.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Survey groups in the server's order. Full entries do not open.
class SurveysScreen extends ConsumerStatefulWidget {
  const SurveysScreen({super.key});

  @override
  ConsumerState<SurveysScreen> createState() => _SurveysScreenState();
}

class _SurveysScreenState extends ConsumerState<SurveysScreen> {
  Result<MissionPage>? _result;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  Future<void> _load() async {
    final result = await loadMissionPage(ref, 'surveys');
    if (mounted) setState(() => _result = result);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final result = _result;
    return MissionPageFrame(
      elementId: 'missions.surveys',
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
                        ? strings.missionSurveysTitle
                        : value.title,
                    subtitle: value.subtitle,
                    action: MissionFilterButton(
                      elementId: 'missions.surveys.filter',
                      label: strings.shopFilter,
                    ),
                  ),
                  for (final module in value.modules)
                    if (module is MissionSliderModule)
                      missionSlider(context, module)
                    else if (module is MissionSurveyModule) ...[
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
                      for (final item in module.items)
                        MissionSurfaceCard(
                          title: item.title,
                          trailing: item.content.badgeLabel.isEmpty
                              ? null
                              : MissionCardBadge(
                                  label: item.content.badgeLabel,
                                  artwork: item.listing == SurveyListing.full
                                      ? MissionBadgeArtwork.full
                                      : MissionBadgeArtwork.timer,
                                ),
                          leading: missionArtwork(item.content.iconUrl),
                          subtitle: item.content.subtitle,
                          onHeader:
                              item.listing == SurveyListing.full ||
                                  item.listing == SurveyListing.review
                              ? null
                              : () => pushOnce(
                                  context,
                                  AppLocations.missionSurveyIntro(item.id),
                                ),
                          body: item.content.panels.isEmpty
                              ? const SizedBox.shrink()
                              : missionPanel(
                                  context,
                                  item.content.panels.first,
                                ),
                          actions: [
                            if (item.listing == SurveyListing.review)
                              MissionInactiveAction(
                                label: strings.missionWaitingForReview,
                              )
                            else if (item.listing != SurveyListing.full)
                              AppButton(
                                elementId: 'missions.surveys.item.${item.id}',
                                size: AppButtonSize.small,
                                label: item.listing == SurveyListing.inProgress
                                    ? strings.missionContinue
                                    : item.listing == SurveyListing.review
                                    ? strings.missionPending
                                    : strings.missionStart,
                                family: AppButtonFamily.fill,
                                type:
                                    item.actionAppearance ==
                                        MissionActionAppearance.accent
                                    ? AppButtonType.filled
                                    : AppButtonType.tonal,
                                tone:
                                    item.actionAppearance ==
                                        MissionActionAppearance.accent
                                    ? AppButtonTone.accent
                                    : AppButtonTone.source,
                                onPressed:
                                    item.listing == SurveyListing.full ||
                                        item.listing == SurveyListing.review
                                    ? null
                                    : () => pushOnce(
                                        context,
                                        AppLocations.missionSurveyIntro(
                                          item.id,
                                        ),
                                      ),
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
}

/// Intro for one survey id. There is no extra confirmation checkbox.
class SurveyIntroScreen extends ConsumerStatefulWidget {
  const SurveyIntroScreen({super.key, required this.surveyId});

  final String surveyId;

  @override
  ConsumerState<SurveyIntroScreen> createState() => _SurveyIntroScreenState();
}

class _SurveyIntroScreenState extends ConsumerState<SurveyIntroScreen> {
  SurveyItem? _item;
  var _missing = false;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  Future<void> _load() async {
    final result = await loadMissionPage(ref, 'surveys');
    if (!mounted) return;
    SurveyItem? item;
    if (result case Success(:final value)) {
      for (final module in value.modules) {
        if (module is! MissionSurveyModule) continue;
        for (final candidate in module.items) {
          if (candidate.id == widget.surveyId) item = candidate;
        }
      }
    }
    setState(() {
      _item = item;
      _missing = item == null;
    });
  }

  Future<void> _start() async {
    if (_busy) return;
    setState(() => _busy = true);
    final result = await ref
        .read(missionsRepositoryProvider)
        .startSurvey(
          surveyId: widget.surveyId,
          requestId: 'start-${widget.surveyId}',
        );
    if (!mounted) return;
    setState(() => _busy = false);
    if (result case Success(:final value)) {
      pushOnce(context, AppLocations.missionSurveyAttempt(value.id));
    } else {
      ConfirmationToast.show(
        context,
        message: AppLocalizations.of(context).missionCouldNotLoad,
        onDismiss: () {},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final item = _item;
    return MissionPageFrame(
      elementId: 'missions.survey.intro',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_missing)
            MissionLoadFailure(onRetry: _load)
          else if (item == null)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else ...[
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: MissionMetrics.pageInset,
                ),
                children: [
                  MissionHeading(
                    title: item.title,
                    subtitle: item.content.subtitle,
                  ),
                  for (final section in item.content.sections)
                    if (section.title.isEmpty)
                      MissionReceipt(
                        rows: [
                          for (final row in section.rows)
                            (label: row.label, value: row.value),
                        ],
                        reward:
                            '${formatCount(item.content.rewardPoints, languageCode: Localizations.localeOf(context).languageCode)} ${strings.homePointsUnit}',
                        rewardLabel: strings.missionReward,
                      )
                    else
                      ...missionSections(
                        context,
                        MissionCardContent(sections: [section]),
                      ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.all(
                MissionMetrics.pageInset,
              ),
              child: AppButton(
                elementId: 'missions.survey.intro.start',
                tone: AppButtonTone.accent,
                family: AppButtonFamily.fill,
                label: item.listing == SurveyListing.inProgress
                    ? strings.missionContinue
                    : strings.missionStartSurvey,
                onPressed: _busy ? null : _start,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Step {
  _Step(this.question);

  final SurveyQuestion question;
  String? selected;
  String? submitted;
  int revision = 0;
  String? requestId;
}

/// One attempt. A new question is a state, not a new route.
class SurveyAttemptScreen extends ConsumerStatefulWidget {
  const SurveyAttemptScreen({super.key, required this.attemptId});

  final String attemptId;

  @override
  ConsumerState<SurveyAttemptScreen> createState() =>
      _SurveyAttemptScreenState();
}

class _SurveyAttemptScreenState extends ConsumerState<SurveyAttemptScreen> {
  final _steps = <_Step>[];
  var _index = 0;
  var _count = 0;
  SurveyOutcome? _outcome;
  MissionCardContent _content = const MissionCardContent();
  int _baseIndex = 0;
  bool _requestFailed = false;
  var _missing = false;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  Future<void> _load() async {
    final result = await ref
        .read(missionsRepositoryProvider)
        .surveyAttempt(widget.attemptId);
    if (!mounted) return;
    if (result case Success(:final value) when value.question != null) {
      setState(() {
        _count = value.questionCount;
        _missing = false;
        _baseIndex = value.index - value.answers.length;
        _content = value.content;
        _steps
          ..clear()
          ..addAll(
            value.answers.map(
              (answer) => _Step(answer.question)
                ..selected = answer.optionId
                ..submitted = answer.optionId,
            ),
          )
          ..add(_Step(value.question!));
        _index = _steps.length - 1;
        _outcome = value.outcome;
      });
      return;
    }
    if (result case Success(:final value) when value.outcome != null) {
      setState(() {
        _outcome = value.outcome;
        _content = value.content;
      });
      return;
    }
    setState(() => _missing = true);
  }

  Future<void> _next() async {
    final step = _steps[_index];
    if (_busy || step.selected == null) return;
    if (_index < _steps.length - 1 && step.submitted == step.selected) {
      setState(() => _index++);
      return;
    }
    setState(() {
      _busy = true;
      _requestFailed = false;
    });
    final result = await ref
        .read(missionsRepositoryProvider)
        .answerSurvey(
          attemptId: widget.attemptId,
          questionId: step.question.id,
          optionId: step.selected!,
          requestId: step.requestId ??=
              'answer-${widget.attemptId}-${step.question.id}-${DateTime.now().microsecondsSinceEpoch}',
        );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Success(:final value):
        step.submitted = step.selected;
        _content = value.content;
        if (value.outcome != null) {
          setState(() => _outcome = value.outcome);
          return;
        }
        final question = value.question;
        if (question == null) return;
        setState(() {
          _count = value.questionCount;
          _steps.removeRange(_index + 1, _steps.length);
          _steps.add(_Step(question));
          _index++;
        });
      case Failure():
        setState(() => _requestFailed = true);
        return;
    }
  }

  Future<void> _leave() async {
    final strings = AppLocalizations.of(context);
    await AppDialog.show<void>(
      context: context,
      elementId: 'missions.survey.leave',
      title: strings.missionLeave,
      body: strings.missionQuestionProgress(
        formatCount(
          _baseIndex + _index + 1,
          languageCode: Localizations.localeOf(context).languageCode,
        ),
        formatCount(
          _count,
          languageCode: Localizations.localeOf(context).languageCode,
        ),
      ),
      actions: [
        AppButton(
          elementId: 'missions.survey.leave.keep',
          label: strings.missionKeepAnswering,
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
        ),
        AppButton(
          elementId: 'missions.survey.leave.confirm',
          label: strings.missionLeave,
          onPressed: null,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final outcome = _outcome;
    return PopScope(
      canPop: outcome != null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && outcome == null && _steps.isNotEmpty) _leave();
      },
      child: MissionPageFrame(
        elementId: 'missions.survey.attempt',
        walletVisible: outcome == null,
        terminal: outcome != null,
        onBack: outcome == null ? _leave : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : MissionMotion.gamesTabCrossfade,
                child: ListView(
                  key: ValueKey(
                    outcome ??
                        (_steps.isEmpty
                            ? 'loading'
                            : _steps[_index].question.id),
                  ),
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: MissionMetrics.pageInset,
                  ),
                  children: [
                    if (_missing)
                      MissionLoadFailure(onRetry: _load)
                    else if (outcome != null) ...[
                      MissionSurveyResult(
                        title: outcome == SurveyOutcome.screenedOut
                            ? strings.missionSurveyNotMatch
                            : strings.missionSurveyThanks,
                        subtitle: outcome == SurveyOutcome.screenedOut
                            ? strings.missionSurveyNotMatchNote
                            : strings.missionSurveyReviewNote,
                        completed: outcome != SurveyOutcome.screenedOut,
                        rows: [
                          for (final row in _content.rows)
                            (label: row.label, value: row.value),
                        ],
                        rewardLabel: strings.missionReward,
                        reward:
                            '${formatCount(_content.rewardPoints, languageCode: language)} ${strings.homePointsUnit}',
                      ),
                    ] else if (_steps.isEmpty)
                      const Center(child: CircularProgressIndicator())
                    else ...[
                      MissionHeading(
                        title: strings.missionQuestionProgress(
                          formatCount(
                            _baseIndex + _index + 1,
                            languageCode: language,
                          ),
                          formatCount(_count, languageCode: language),
                        ),
                        subtitle: _steps[_index].question.subtitle,
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: MissionMetrics.pageInset,
                        ),
                        child: Text(
                          _steps[_index].question.title,
                          style: ShopText.bodyStrong,
                        ),
                      ),
                      for (final option in _steps[_index].question.options)
                        MissionSurveyChoice(
                          elementId:
                              'missions.survey.option.${_steps[_index].question.id}.${option.id}',
                          label: option.title,
                          selected: _steps[_index].selected == option.id,
                          onPressed: _busy
                              ? null
                              : () => setState(() {
                                  if (_steps[_index].selected != option.id) {
                                    _steps[_index].selected = option.id;
                                    _steps[_index].revision++;
                                    _steps[_index].requestId = null;
                                  }
                                }),
                        ),
                      if (_requestFailed) Text(strings.missionCouldNotLoad),
                    ],
                  ],
                ),
              ),
            ),
            if (outcome != null)
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: MissionMetrics.pageInset,
                ),
                child: MissionSurveyTerminalActions(
                  moreLabel: strings.missionMoreSurveys,
                  doneLabel: strings.missionDone,
                  onMore: () => context.go(AppLocations.missionSurveys),
                  onDone: () => context.go(AppLocations.missions),
                ),
              )
            else if (_steps.isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: MissionMetrics.pageInset,
                ),
                child: Row(
                  children: [
                    AppButton(
                      elementId: 'missions.survey.previous',
                      label: strings.shellBack,
                      type: AppButtonType.tonal,
                      onPressed: _index == 0
                          ? null
                          : () => setState(() => _index--),
                    ),
                    const SizedBox(width: MissionMetrics.gap),
                    Expanded(
                      child: AppButton(
                        elementId: 'missions.survey.next',
                        label: strings.missionNext,
                        family: AppButtonFamily.fill,
                        tone: AppButtonTone.accent,
                        onPressed: _steps[_index].selected == null || _busy
                            ? null
                            : _next,
                      ),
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
