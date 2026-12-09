import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import 'mission_receipt.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

enum MissionResultArtwork { survey, quest }

/// Display-only source result receipt. No balance is inferred from this view.
class MissionSurveyResult extends StatelessWidget {
  const MissionSurveyResult({
    super.key,
    required this.title,
    required this.subtitle,
    required this.completed,
    required this.rows,
    required this.reward,
    required this.rewardLabel,
    this.artwork = MissionResultArtwork.survey,
  });
  final String title, subtitle, reward, rewardLabel;
  final bool completed;
  final MissionResultArtwork artwork;
  final List<({String label, String value})> rows;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: MissionMetrics.pageInset,
          ),
          child: Column(
            children: [
              SizedBox.square(
                dimension: MissionMetrics.resultIcon,
                child: completed
                    ? SvgPicture.asset(
                        'assets/images/missions/${artwork == MissionResultArtwork.quest ? 'quest_result' : 'survey_result'}.svg',
                        excludeFromSemantics: true,
                      )
                    : null,
              ),
              const SizedBox(height: MissionMetrics.ticketNotch),
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  vertical: MissionMetrics.resultTitleInset,
                ),
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: MissionText.resultTitle,
                ),
              ),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: ShopText.body.copyWith(
                  color: roles.color('On Surface/Base'),
                ),
              ),
            ],
          ),
        ),
        MissionReceipt(
          rows: rows,
          reward: reward,
          rewardLabel: rewardLabel,
          surface: MissionReceiptSurface.high,
        ),
      ],
    );
  }
}
