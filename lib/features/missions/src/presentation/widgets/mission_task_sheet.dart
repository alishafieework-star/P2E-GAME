import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_motion.g.dart';
import 'package:p2e_design_system/design_system.dart';

import 'mission_receipt.dart';
import 'mission_quest_steps.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// One server-formatted detail line.
class MissionSheetLine {
  const MissionSheetLine(this.label, this.value);

  final String label;
  final String value;
}

/// Task detail body. It renders the selected response and does not claim.
class MissionTaskSheet extends StatelessWidget {
  const MissionTaskSheet({
    super.key,
    required this.title,
    required this.rows,
    required this.steps,
    required this.primaryElementId,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryElementId,
    this.secondaryLabel,
    this.onSecondary,
    this.reward = '',
    this.rewardLabel = '',
  });

  final String title;
  final List<MissionSheetLine> rows;
  final List<({String title, bool done})> steps;
  final String primaryElementId;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryElementId;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final String reward, rewardLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            MissionMetrics.ticketNotch,
            MissionMetrics.gap,
            MissionMetrics.ticketNotch,
            MissionMetrics.pageInset,
          ),
          child: Text(title, style: ShopText.sheet),
        ),
        if (steps.isNotEmpty) MissionQuestSteps(steps: steps),
        if (rows.isNotEmpty || reward.isNotEmpty)
          MissionReceipt(
            surface: MissionReceiptSurface.high,
            rows: [
              for (final row in rows) (label: row.label, value: row.value),
            ],
            reward: reward,
            rewardLabel: rewardLabel,
          ),
        const SizedBox(height: MissionMetrics.sectionGap),
        Row(
          children: [
            if (secondaryLabel != null) ...[
              Expanded(
                child: AppButton(
                  elementId: secondaryElementId!,
                  label: secondaryLabel!,
                  type: AppButtonType.tonal,
                  onPressed: onSecondary,
                ),
              ),
              SizedBox(width: MissionMotion.dialogGap),
            ],
            Expanded(
              child: AppButton(
                elementId: primaryElementId,
                label: primaryLabel,
                tone: AppButtonTone.accent,
                onPressed: onPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
