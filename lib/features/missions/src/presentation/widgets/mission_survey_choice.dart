import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Survey option19171:19666. Data/selection live in the attempt controller.
class MissionSurveyChoice extends StatelessWidget {
  const MissionSurveyChoice({
    super.key,
    required this.elementId,
    required this.label,
    required this.selected,
    this.onPressed,
  });
  final String elementId, label;
  final bool selected;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final radius = BorderRadiusDirectional.circular(
      MissionMetrics.choiceRadius,
    );
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        bottom: MissionMetrics.choiceGap,
      ),
      child: Semantics(
        selected: selected,
        button: true,
        child: PressAction(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              color: roles.color('Surface Container/Base'),
              gradient: selected
                  ? LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      colors: [
                        MissionPaints.choiceStart.resolve(context),
                        MissionPaints.choiceMiddle.resolve(context),
                        MissionPaints.choiceEnd.resolve(context),
                      ],
                    )
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(
                MissionMetrics.choiceStroke,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: roles.color('Surface Container/Base'),
                  borderRadius: BorderRadiusDirectional.circular(
                    MissionMetrics.choiceRadius - MissionMetrics.choiceStroke,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(
                    MissionMetrics.choicePadding - MissionMetrics.choiceStroke,
                  ),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        'assets/images/missions/survey_choice.svg',
                        width: MissionMetrics.choiceIcon,
                        height: MissionMetrics.choiceIcon,
                        excludeFromSemantics: true,
                      ),
                      const SizedBox(width: MissionMetrics.choiceGap),
                      Expanded(
                        child: Text(
                          label,
                          style: ShopText.title.copyWith(
                            color: roles.color('On Surface/Emphasis'),
                          ),
                        ),
                      ),
                      const SizedBox(width: MissionMetrics.choiceGap),
                      ExcludeSemantics(
                        child: SizedBox(
                          width: MissionMetrics.choiceIcon,
                          child: AppRadioPresentation(
                            label: '',
                            spec: FieldSpec.lookup(
                              FieldFamily.radio,
                              selected
                                  ? FieldVisualState.selected
                                  : FieldVisualState.notSelected,
                              Theme.of(context).brightness,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
