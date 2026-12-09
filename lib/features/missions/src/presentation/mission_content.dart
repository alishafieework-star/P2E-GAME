import 'widgets/mission_tap_surface.dart';
import '../../../../shared/navigation/push_once.dart';

import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../shared/navigation/app_locations.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../domain/mission_flow.dart';
import 'widgets/mission_panel.dart';
import 'widgets/mission_carousel.dart';
import 'widgets/mission_campaign_banner.dart';
import 'widgets/mission_story_card.dart';
import 'widgets/mission_survey_instructions.dart';
import 'widgets/mission_receipt.dart';

import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

Widget? missionArtwork(Uri? uri) {
  if (uri == null) return null;
  return SizedBox.square(
    dimension: HomeTokens.infoQuestIcon,
    child: uri.path.endsWith('.svg')
        ? SvgPicture.network(
            uri.toString(),
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          )
        : Image.network(
            uri.toString(),
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
  );
}

Widget missionPanels(BuildContext context, List<MissionPanelContent> panels) =>
    Column(
      children: [
        for (final (index, panel) in panels.indexed) ...[
          if (index > 0) const SizedBox(height: MissionMetrics.actionRadius),
          if (panel.action case final action?
              when action.intent == MissionIntent.open &&
                  _panelLocation(action.targetId) != null)
            MissionTapSurface(
              onPressed: () =>
                  pushOnce(context, _panelLocation(action.targetId)!),
              child: MissionPanelCard(child: missionPanel(context, panel)),
            )
          else
            MissionPanelCard(child: missionPanel(context, panel)),
        ],
      ],
    );

String? _panelLocation(String target) => switch (target) {
  'profile' => AppLocations.profile,
  'games' => AppLocations.games,
  'shop' => AppLocations.shop,
  final id when id.startsWith('quest:') => AppLocations.quest(id.substring(6)),
  _ => null,
};

Widget missionSlider(BuildContext context, MissionSliderModule module) =>
    MissionCarousel(
      elementId: 'missions.${module.id}',
      children: [
        for (final slide in module.slides)
          MissionCampaignBanner(
            elementId: 'missions.slide.${slide.id}',
            title: slide.title,
            caption: slide.caption,
            description: slide.description,
            image: slide.imageUrl.hasScheme
                ? NetworkImage(slide.imageUrl.toString())
                : null,
            onPressed: slide.action.intent == MissionIntent.open
                ? () => pushOnce(
                    context,
                    AppLocations.campaign(slide.action.targetId),
                  )
                : null,
          ),
      ],
    );

Widget missionPanel(
  BuildContext context,
  MissionPanelContent panel, {
  bool campaignStep = false,
}) {
  final language = Localizations.localeOf(context).languageCode;
  return MissionPanel(
    campaignStep: campaignStep,
    title: panel.title,
    description: panel.description,
    note: panel.note,
    progress: panel.progress,
    points: panel.rewardPoints == 0
        ? ''
        : '${formatGain(panel.rewardPoints, languageCode: language)} ${AppLocalizations.of(context).homePointsUnit}',
    tokens: panel.rewardTokens == 0
        ? ''
        : '${formatGain(panel.rewardTokens, languageCode: language)} ${AppLocalizations.of(context).missionTokenUnit}',
  );
}

List<Widget> missionSections(
  BuildContext context,
  MissionCardContent content, {
  bool campaign = false,
}) => [
  for (final section in content.sections)
    if (section.presentation == MissionSectionPresentation.surveyInstructions)
      MissionSurveyInstructions(title: section.title, notes: section.paragraphs)
    else if (section.presentation == MissionSectionPresentation.instructions)
      MissionInstructions(
        title: section.title,
        items: [
          for (final item in section.instructions)
            (
              artwork: MissionInstructionArtwork.values.byName(item.kind.name),
              text: item.text,
            ),
        ],
      )
    else if (section.presentation == MissionSectionPresentation.receipt)
      Padding(
        padding: campaign
            ? const EdgeInsetsDirectional.only(
                bottom: MissionMetrics.headingPadding,
              )
            : const EdgeInsetsDirectional.symmetric(
                vertical: MissionMetrics.pageInset,
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (section.title.isNotEmpty) ...[
              Text(section.title, style: ShopText.bodyStrong),
              const SizedBox(height: MissionMetrics.pageInset),
            ],
            MissionReceipt(
              rows: [
                for (final row in section.rows)
                  (label: row.label, value: row.value),
              ],
              reward: section.reward,
              rewardLabel: section.rewardLabel,
              cashReward: switch (section.rewardCashIrr) {
                final cash? =>
                  '${formatCount(cash, languageCode: Localizations.localeOf(context).languageCode)} ${AppLocalizations.of(context).shopCashUnit}',
                null => null,
              },
            ),
          ],
        ),
      )
    else
      MissionSection(
        title: section.title,
        rows: [
          for (final row in section.rows) (label: row.label, value: row.value),
        ],
        paragraphs: section.paragraphs,
      ),
];
