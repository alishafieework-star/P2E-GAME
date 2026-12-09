import '../../../../shared/navigation/push_once.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/navigation/app_locations.dart';
import '../domain/mission_flow.dart';
import 'providers.dart';
import 'mission_page.dart';
import 'mission_content.dart';
import 'widgets/mission_heading.dart';
import 'widgets/mission_surface_card.dart';
import 'widgets/mission_card_badge.dart';
import 'widgets/mission_filter_button.dart';
import 'widgets/mission_reward_button.dart';

/// QA list. Each card opens the detail for its own id.
class QaScreen extends ConsumerStatefulWidget {
  const QaScreen({super.key});

  @override
  ConsumerState<QaScreen> createState() => _QaScreenState();
}

class _QaScreenState extends ConsumerState<QaScreen> {
  Result<MissionPage>? _result;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  Future<void> _load() async {
    final result = await loadMissionPage(ref, 'qa');
    if (mounted) setState(() => _result = result);
  }

  void _open(String id) => pushOnce(context, AppLocations.missionQaItem(id));

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final result = _result;
    return MissionPageFrame(
      elementId: 'missions.qa',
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
                        ? strings.missionQaTitle
                        : value.title,
                    subtitle: value.subtitle,
                    action: MissionFilterButton(
                      elementId: 'missions.qa.filter',
                      label: strings.shopFilter,
                    ),
                  ),
                  for (final module in value.modules)
                    switch (module) {
                      MissionSliderModule() => Padding(
                        padding: const EdgeInsetsDirectional.only(
                          bottom: MissionMetrics.sectionGap,
                        ),
                        child: missionSlider(context, module),
                      ),
                      MissionQaModule(:final items) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (module.title.isNotEmpty)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: MissionMetrics.gap,
                                bottom: MissionMetrics.gap,
                              ),
                              child: Text(
                                module.title,
                                style: MissionText.sectionHeading,
                              ),
                            ),
                          for (final item in items)
                            MissionSurfaceCard(
                              title: item.title,
                              trailing: item.content.badgeLabel.isEmpty
                                  ? null
                                  : MissionCardBadge(
                                      label: item.content.badgeLabel,
                                      artwork:
                                          item.availability ==
                                              QaAvailability.full
                                          ? MissionBadgeArtwork.full
                                          : MissionBadgeArtwork.timer,
                                    ),
                              subtitle: item.content.subtitle,
                              icon: item.content.iconUrl == null
                                  ? null
                                  : NetworkImage(
                                      item.content.iconUrl.toString(),
                                    ),
                              onHeader:
                                  item.availability == QaAvailability.ended
                                  ? null
                                  : () => _open(item.id),
                              body: item.content.panels.isEmpty
                                  ? const SizedBox.shrink()
                                  : missionPanel(
                                      context,
                                      item.content.panels.first,
                                    ),
                              actions: [
                                if (item.availability == QaAvailability.full)
                                  MissionInactiveAction(
                                    label: strings.missionJoinWaitlist,
                                  )
                                else if (item.availability !=
                                    QaAvailability.ended)
                                  AppButton(
                                    elementId: 'missions.qa.item.${item.id}',
                                    label: strings.missionViewTest,
                                    size: AppButtonSize.small,
                                    family: AppButtonFamily.fill,
                                    type:
                                        item.availability ==
                                                QaAvailability.open &&
                                            item.actionAppearance ==
                                                MissionActionAppearance.accent
                                        ? AppButtonType.filled
                                        : AppButtonType.tonal,
                                    tone:
                                        item.availability ==
                                                QaAvailability.open &&
                                            item.actionAppearance ==
                                                MissionActionAppearance.accent
                                        ? AppButtonTone.accent
                                        : AppButtonTone.source,
                                    onPressed: () => _open(item.id),
                                  ),
                              ],
                            ),
                        ],
                      ),
                      _ => const SizedBox.shrink(),
                    },
                ],
              ),
            },
          ),
        ],
      ),
    );
  }
}

/// QA detail. Join and Waitlist stay disabled.
class QaDetailScreen extends ConsumerStatefulWidget {
  const QaDetailScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<QaDetailScreen> createState() => _QaDetailScreenState();
}

class _QaDetailScreenState extends ConsumerState<QaDetailScreen> {
  Result<QaDetail>? _result;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  Future<void> _load() async {
    final result = await ref.read(missionsRepositoryProvider).qa(widget.id);
    if (mounted) setState(() => _result = result);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final result = _result;
    return MissionPageFrame(
      elementId: 'missions.qa.detail',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          switch (result) {
            null => const Expanded(
              child: Center(child: CircularProgressIndicator()),
            ),
            Failure() => MissionLoadFailure(onRetry: _load),
            Success(:final value) => Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: MissionMetrics.pageInset,
                ),
                children: [
                  MissionHeading(
                    title: value.title,
                    subtitle: value.content.pageSubtitle.isEmpty
                        ? value.content.subtitle
                        : value.content.pageSubtitle,
                  ),
                  ...missionSections(context, value.content),
                ],
              ),
            ),
          },
          if (result case Success<QaDetail>(:final value))
            Padding(
              padding: const EdgeInsetsDirectional.all(
                MissionMetrics.pageInset,
              ),
              child: AppButton(
                elementId: value.availability == QaAvailability.full
                    ? 'missions.qa.detail.waitlist'
                    : 'missions.qa.detail.join',
                label: value.availability == QaAvailability.full
                    ? strings.missionJoinWaitlist
                    : strings.missionJoinTest,
                family: AppButtonFamily.fill,
                onPressed: null,
              ),
            ),
        ],
      ),
    );
  }
}
