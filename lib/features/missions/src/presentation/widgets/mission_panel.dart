import 'package:flutter/material.dart';

import 'package:mygame_p2e/shared/widgets/price_tag.dart';

import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Display-ready rewards from a Mission response, on the Master Price Tag
/// (Small Pill, D-392/D-395). Each value arrives as `amount unit`.
class MissionRewardRow extends StatelessWidget {
  const MissionRewardRow({super.key, this.points = '', this.tokens = ''});
  final String points, tokens;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: MissionMetrics.innerGap,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      if (tokens.isNotEmpty)
        _tag('mission.reward.token', tokens, PriceTagType.token),
      if (points.isNotEmpty)
        _tag('mission.reward.points', points, PriceTagType.points),
    ],
  );

  static Widget _tag(String id, String text, PriceTagType type) {
    final split = text.lastIndexOf(' ');
    assert(split > 0, 'Mission reward text carries "<amount> <unit>".');
    return PriceTag(
      elementId: id,
      amount: text.substring(0, split),
      unit: text.substring(split + 1),
      type: type,
      size: PriceTagSize.small,
    );
  }
}

/// Mission progress on the Master Progress Bar (Small, Brand, D-395).
class MissionProgressLine extends StatelessWidget {
  const MissionProgressLine({super.key, required this.value});
  final double value;
  @override
  Widget build(BuildContext context) => AppProgressBar(
    elementId: 'mission.progress',
    value: value.clamp(0, 1).toDouble(),
    height: AppProgressHeight.sm,
    tone: AppProgressTone.brand,
  );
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
            MissionRewardRow(points: points, tokens: tokens),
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
