import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_motion.g.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tour/tour_layout_scope.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/mission_reward_feedback.dart';
import '../../../../shared/widgets/event_offer_card.dart';
import '../../../../shared/formatting/numbers.dart';
import '../domain/mission_flow.dart';
import 'mission_actions.dart';
import 'providers.dart';
import 'mission_page.dart';
import 'mission_content.dart';
import 'widgets/mission_story_card.dart';
import 'widgets/mission_panel.dart';

/// One campaign. Join and Continue both use the content width.
class CampaignScreen extends ConsumerStatefulWidget {
  const CampaignScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<CampaignScreen> createState() => _CampaignScreenState();
}

class _CampaignScreenState extends ConsumerState<CampaignScreen> {
  Result<CampaignDetail>? _result;
  var _busy = false;
  int _loadRevision = 0;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  @override
  void didUpdateWidget(CampaignScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id == widget.id) return;
    _result = null;
    _busy = false;
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    final repository = ref.read(missionsRepositoryProvider);
    final epoch = repository.accountEpoch;
    final revision = ++_loadRevision;
    final result = await repository.campaign(widget.id);
    if (mounted &&
        revision == _loadRevision &&
        epoch == repository.accountEpoch) {
      setState(() => _result = result);
    }
  }

  Future<void> _join() async {
    if (_busy) return;
    final id = widget.id;
    final repository = ref.read(missionsRepositoryProvider);
    final epoch = repository.accountEpoch;
    setState(() => _busy = true);
    final result = await repository.joinCampaign(
      campaignId: id,
      requestId: 'join-$id',
    );
    if (!mounted || widget.id != id || epoch != repository.accountEpoch) return;
    if (result case Success(:final value) when value.succeeded) {
      if (value.fresh) {
        showMissionReward(
          context,
          message: AppLocalizations.of(context).missionJoined,
        );
      }
      await _load();
      if (mounted && widget.id == id && epoch == repository.accountEpoch) {
        setState(() => _busy = false);
      }
      return;
    }
    setState(() => _busy = false);
    final strings = AppLocalizations.of(context);
    await AppDialog.show<void>(
      context: context,
      elementId: 'missions.campaign.error',
      title: strings.missionCouldNotJoin,
      body: strings.missionRewardKept,
      actions: [
        AppButton(
          elementId: 'missions.campaign.close',
          label: strings.missionClose,
          type: AppButtonType.tonal,
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
        ),
        AppButton(
          elementId: 'missions.campaign.retry',
          label: strings.shopRetry,
          onPressed: () {
            Navigator.of(context, rootNavigator: true).pop();
            _join();
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final result = _result;
    return MissionPageFrame(
      elementId: 'missions.campaign',
      walletVisible: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (result == null)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else
            switch (result) {
              Failure() => MissionLoadFailure(onRetry: _load),
              Success(:final value) => Expanded(
                child: ListView(
                  scrollCacheExtent: TourLayoutScope.cacheExtentOf(context),
                  key: PageStorageKey('missions.campaign.${value.id}'),
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    MissionMetrics.pageInset,
                    MissionMetrics.statusPadding,
                    MissionMetrics.pageInset,
                    MissionMetrics.pageInset,
                  ),
                  children: [
                    EventOfferCard(
                      elementId: 'missions.campaign.hero',
                      title: value.title,
                      description: value.content.description,
                      fullContent: true,
                      rewardAmount: formatGain(
                        value.content.rewardPoints,
                        languageCode: Localizations.localeOf(context)
                            .languageCode,
                      ),
                      rewardUnit: strings.homePointsUnit,
                      semanticLabel: value.title,
                      image: value.content.iconUrl == null
                          ? null
                          : NetworkImage(value.content.iconUrl.toString()),
                    ),
                    if (value.content.rows.isNotEmpty) ...[
                      const SizedBox(height: MissionMetrics.statusPadding),
                      MissionSection(
                        key: const ValueKey('tour.campaign.details'),
                        title: '',
                        campaignDetails: true,
                        rows: [
                          for (final row in value.content.rows)
                            (label: row.label, value: row.value),
                        ],
                      ),
                    ],
                    if (value.content.panels.isNotEmpty) ...[
                      Padding(
                        key: const ValueKey('tour.campaign.steps'),
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          MissionMetrics.statusPadding,
                          MissionMetrics.pageInset,
                          MissionMetrics.statusPadding,
                          MissionMetrics.gap,
                        ),
                        child: Text(
                          strings.missionCampaignSteps,
                          style: GameDetailsText.labelSmall,
                        ),
                      ),
                      for (final (index, panel) in value.content.panels.indexed)
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            bottom: index == value.content.panels.length - 1
                                ? MissionMetrics.pageInset
                                : MissionMetrics.gap,
                          ),
                          child: MissionPanelCard(
                            key: ValueKey('missions.campaign.step:$index'),
                            campaignStep: true,
                            child: missionPanel(
                              context,
                              panel,
                              campaignStep: true,
                            ),
                          ),
                        ),
                    ],
                    ...missionSections(context, value.content, campaign: true),
                    AnimatedSwitcher(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : MissionMotion.gamesTabCrossfade,
                      child: AppButton(
                        key: ValueKey(value.joined),
                        elementId: value.joined
                            ? 'missions.campaign.continue'
                            : 'missions.campaign.join',
                        label: value.joined
                            ? strings.missionContinueCampaign
                            : strings.missionJoinCampaign,
                        family: AppButtonFamily.fill,
                        tone: AppButtonTone.accent,
                        icon: value.joined
                            ? null
                            : const AssetAppIcon(AppIconId.editSquare),
                        iconMode: value.joined
                            ? ButtonIconMode.none
                            : ButtonIconMode.fill,
                        loading: _busy,
                        loadingSemanticsLabel: strings.missionJoiningCampaign,
                        onPressed: _busy
                            ? null
                            : value.joined
                            ? () => launchMissionTarget(
                                context,
                                ref,
                                targetId: value.launchTargetId,
                                kind: 'html5',
                              )
                            : _join,
                      ),
                    ),
                  ],
                ),
              ),
            },
        ],
      ),
    );
  }
}
