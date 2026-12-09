import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

class MissionQuestTerminalActions extends StatelessWidget {
  const MissionQuestTerminalActions({
    super.key,
    required this.viewLabel,
    required this.claimLabel,
    this.onView,
    this.onClaim,
  });
  final String viewLabel, claimLabel;
  final VoidCallback? onView, onClaim;
  @override
  Widget build(BuildContext context) {
    final view = AppButton(
      elementId: 'missions.quest.view',
      label: viewLabel,
      type: AppButtonType.tonal,
      backgroundColor: SkinTheme.of(context)
          .valuesFor(Theme.of(context).brightness)
          .color('Surface Container/High'),
      onPressed: onView,
    );
    final claim = AppButton(
      elementId: 'missions.quest.claim',
      label: claimLabel,
      family: AppButtonFamily.fill,
      tone: AppButtonTone.accent,
      onPressed: onClaim,
    );
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        MissionMetrics.pageInset,
        MissionMetrics.pageInset,
        MissionMetrics.pageInset,
        MissionMetrics.resultFooterBottom,
      ),
      child: MediaQuery.textScalerOf(context).scale(1) > 1
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                view,
                const SizedBox(height: MissionMetrics.gap),
                claim,
              ],
            )
          : Row(
              children: [
                view,
                const SizedBox(width: MissionMetrics.gap),
                Expanded(child: claim),
              ],
            ),
    );
  }
}
