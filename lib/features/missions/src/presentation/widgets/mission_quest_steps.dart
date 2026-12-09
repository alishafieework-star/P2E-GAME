import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Completed, current and locked source steps. The confirmed model owns state.
class MissionQuestSteps extends StatelessWidget {
  const MissionQuestSteps({super.key, required this.steps});
  final List<({String title, bool done})> steps;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final active = steps.indexWhere((s) => !s.done);
    return ClipRRect(
      borderRadius: BorderRadiusDirectional.circular(
        MissionMetrics.panelRadius,
      ),
      child: ColoredBox(
        color: roles.color('Surface Container/Base'),
        child: Column(
          children: [
            for (final (index, step) in steps.indexed) ...[
              DecoratedBox(
                decoration: BoxDecoration(
                  border: index == 0
                      ? null
                      : Border(
                          top: BorderSide(
                            width: MissionMetrics.choiceStroke,
                            color: roles.color('Surface Container/High'),
                          ),
                        ),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(MissionMetrics.gap),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        'assets/images/missions/quest_${step.done
                            ? 'done'
                            : index == active
                            ? 'active'
                            : 'locked'}.svg',
                        width: MissionMetrics.stepIcon,
                        height: MissionMetrics.stepIcon,
                        excludeFromSemantics: true,
                      ),
                      const SizedBox(width: MissionMetrics.pageInset),
                      Expanded(
                        child: Text(step.title, style: ShopText.bodyStrong),
                      ),
                      if (step.done)
                        SvgPicture.asset(
                          'assets/images/missions/quest_check.svg',
                          width: MissionMetrics.stepIcon,
                          height: MissionMetrics.stepIcon,
                          excludeFromSemantics: true,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
