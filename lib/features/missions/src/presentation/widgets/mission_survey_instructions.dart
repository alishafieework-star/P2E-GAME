import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Fixed three-note source anatomy19171:19463–19485; copy is server-owned.
class MissionSurveyInstructions extends StatelessWidget {
  const MissionSurveyInstructions({
    super.key,
    required this.title,
    required this.notes,
  });
  final String title;
  final List<String> notes;
  @override
  Widget build(BuildContext context) => MissionInstructions(
    title: title,
    items: [
      for (final (index, text) in notes.indexed)
        (
          artwork: [
            MissionInstructionArtwork.time,
            MissionInstructionArtwork.warning,
            MissionInstructionArtwork.privacy,
          ][index % 3],
          text: text,
        ),
    ],
  );
}

enum MissionInstructionArtwork {
  time,
  warning,
  privacy,
  verified,
  download,
  check,
}

class MissionInstructions extends StatelessWidget {
  const MissionInstructions({
    super.key,
    required this.title,
    required this.items,
  });
  final String title;
  final List<({MissionInstructionArtwork artwork, String text})> items;
  String _asset(MissionInstructionArtwork art) => switch (art) {
    MissionInstructionArtwork.verified => 'quest_done',
    MissionInstructionArtwork.download => 'app_download',
    MissionInstructionArtwork.check => 'qa_check',
    _ => 'survey_${art.name}',
  };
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
          child: Text(title, style: ShopText.bodyStrong),
        ),
        ClipRRect(
          borderRadius: BorderRadiusDirectional.circular(
            MissionMetrics.panelRadius,
          ),
          child: ColoredBox(
            color: roles.color('Surface Container/Base'),
            child: Column(
              children: [
                for (final (index, item) in items.indexed) ...[
                  if (index > 0)
                    Divider(
                      height: 0,
                      thickness: HomeTokens.questDividerWidth,
                      color: roles.color('Surface Container/High'),
                    ),
                  Padding(
                    padding: const EdgeInsetsDirectional.all(
                      MissionMetrics.gap,
                    ),
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          'assets/images/missions/${_asset(item.artwork)}.svg',
                          width: MissionMetrics.stepIcon,
                          height: MissionMetrics.stepIcon,
                          excludeFromSemantics: true,
                        ),
                        const SizedBox(width: MissionMetrics.pageInset),
                        Expanded(
                          child: Text(item.text, style: ShopText.bodyStrong),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
