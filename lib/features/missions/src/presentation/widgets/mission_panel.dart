import 'package:flutter/material.dart';

import 'mission_header_artwork.dart';

import 'package:p2e_design_system/design_system.dart';

/// Display-ready rewards from a Mission response. Original artwork is shared
/// with the wallet exports; it is not substituted with a Material glyph.
class MissionRewardRow extends StatelessWidget {
  const MissionRewardRow({
    super.key,
    this.points = '',
    this.tokens = '',
    this.campaign = false,
  });
  final String points, tokens;
  final bool campaign;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: MissionMetrics.innerGap,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      if (tokens.isNotEmpty) _RewardPill(tokens, 'token', campaign: campaign),
      if (points.isNotEmpty) _RewardPill(points, 'points', campaign: campaign),
    ],
  );
}

class _RewardPill extends StatelessWidget {
  const _RewardPill(this.text, this.artwork, {required this.campaign});
  final String text, artwork;
  final bool campaign;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final split = text.lastIndexOf(' ');
    final amount = split < 0 ? text : text.substring(0, split);
    final unit = split < 0 ? '' : text.substring(split + 1);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: roles.color('Surface Container/Highest'),
        borderRadius: BorderRadiusDirectional.circular(
          MissionMetrics.sponsoredRewardRadius,
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          campaign ? MissionMetrics.innerGap : MissionMetrics.rewardPadding,
          MissionMetrics.rewardPadding,
          campaign
              ? MissionMetrics.innerGap
              : MissionMetrics.sponsoredRewardEndInset,
          MissionMetrics.rewardPadding,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: MissionMetrics.rewardIcon,
              child: MissionRewardArtwork(token: artwork == 'token'),
            ),
            const SizedBox(width: MissionMetrics.rewardPadding),
            Flexible(
              child: Text(
                amount,
                textDirection: TextDirection.ltr,
                style: HomeText.rewardAmount.copyWith(
                  color: roles.color('On Surface/Emphasis'),
                ),
              ),
            ),
            if (unit.isNotEmpty) ...[
              const SizedBox(width: MissionMetrics.sponsoredRewardUnitGap),
              Text(
                unit,
                style: MissionText.rewardUnit.copyWith(
                  color: roles.color('On Surface/Base'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Six-pixel gradient source track, with the shared progress settle motion.
class MissionProgressLine extends StatelessWidget {
  const MissionProgressLine({
    super.key,
    required this.value,
    this.platform = false,
  });
  final double value;
  final bool platform;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 1)),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : MissionMotion.gamesTabCrossfade,
      curve: Curves.easeOutCubic,
      builder: (_, fraction, _) => ClipRRect(
        borderRadius: BorderRadiusDirectional.circular(
          MissionMetrics.trackHeight,
        ),
        child: SizedBox(
          width: double.infinity,
          height: MissionMetrics.trackHeight,
          child: Stack(
            children: [
              Positioned.fill(
                child: ColoredBox(
                  color: roles.color('Surface Container/Highest'),
                ),
              ),
              FractionallySizedBox(
                widthFactor: fraction,
                heightFactor: 1,
                alignment: AlignmentDirectional.centerStart,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadiusDirectional.circular(
                      MissionMetrics.trackHeight,
                    ),
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      stops: platform
                          ? [0, MissionMetrics.platformProgressMiddleStop, 1]
                          : null,
                      colors: platform
                          ? [
                              MissionPaints.platformProgressStart.resolve(
                                context,
                              ),
                              MissionPaints.platformProgressMiddle.resolve(
                                context,
                              ),
                              MissionPaints.platformProgressEnd.resolve(
                                context,
                              ),
                            ]
                          : [
                              ShopPaints.plusHeroStart.resolve(context),
                              ShopPaints.plusHeroMiddle.resolve(context),
                              ShopPaints.plusHeroEnd.resolve(context),
                            ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MissionPanel extends StatelessWidget {
  const MissionPanel({
    super.key,
    required this.title,
    this.description = '',
    this.note = '',
    this.points = '',
    this.tokens = '',
    this.progress,
    this.campaignStep = false,
  });
  final String title, description, note, points, tokens;
  final double? progress;
  final bool campaignStep;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: (campaignStep ? GameDetailsText.labelMedium : ShopText.title)
              .copyWith(color: roles.color('On Surface/Emphasis')),
        ),
        if (description.isNotEmpty) ...[
          const SizedBox(height: MissionMetrics.rewardPadding),
          Text(
            description,
            style: (campaignStep ? GameDetailsText.mutedLabel : ShopText.body)
                .copyWith(color: roles.color('On Surface/Variant')),
          ),
        ],
        if (progress != null) ...[
          SizedBox(
            height: campaignStep
                ? MissionMetrics.pageInset
                : MissionMetrics.gap,
          ),
          MissionProgressLine(value: progress!),
        ],
        SizedBox(
          height: campaignStep ? MissionMetrics.pageInset : MissionMetrics.gap,
        ),
        Wrap(
          alignment: campaignStep
              ? WrapAlignment.end
              : WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: MissionMetrics.innerGap,
          runSpacing: MissionMetrics.innerGap,
          children: [
            if (note.isNotEmpty)
              Text(
                note,
                style: ShopText.caption.copyWith(
                  color: roles.color('On Surface/Variant'),
                ),
              ),
            MissionRewardRow(
              points: points,
              tokens: tokens,
              campaign: campaignStep,
            ),
          ],
        ),
      ],
    );
  }
}

class MissionSection extends StatelessWidget {
  const MissionSection({
    super.key,
    required this.title,
    this.rows = const [],
    this.paragraphs = const [],
    this.campaignDetails = false,
  });
  final String title;
  final List<({String label, String value})> rows;
  final List<String> paragraphs;
  final bool campaignDetails;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Padding(
      padding: EdgeInsetsDirectional.only(
        bottom: campaignDetails ? 0 : MissionMetrics.pageInset,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsetsDirectional.all(MissionMetrics.gap),
              child: Text(title, style: ShopText.bodyStrong),
            ),
          ],
          DecoratedBox(
            decoration: BoxDecoration(
              color: roles.color('Surface Container/Base'),
              borderRadius: BorderRadiusDirectional.circular(
                MissionMetrics.panelRadius,
              ),
            ),
            child: Padding(
              padding: campaignDetails
                  ? const EdgeInsetsDirectional.fromSTEB(
                      MissionMetrics.cardRadius,
                      MissionMetrics.gap,
                      MissionMetrics.headingPadding,
                      MissionMetrics.gap,
                    )
                  : const EdgeInsetsDirectional.all(MissionMetrics.gap),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final row in rows)
                    Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        vertical: MissionMetrics.innerGap,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              row.label,
                              style: ShopText.inventoryCaption.copyWith(
                                color: roles.color('On Surface/Variant'),
                              ),
                            ),
                          ),
                          const SizedBox(width: MissionMetrics.gap),
                          Flexible(
                            child: Align(
                              alignment: campaignDetails
                                  ? AlignmentDirectional.topEnd
                                  : AlignmentDirectional.topStart,
                              child: Text(
                                row.value,
                                textAlign: TextAlign.end,
                                style: ShopText.bodyStrong,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  for (final text in paragraphs)
                    Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        vertical: MissionMetrics.innerGap,
                      ),
                      child: Text(text, style: ShopText.body),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
