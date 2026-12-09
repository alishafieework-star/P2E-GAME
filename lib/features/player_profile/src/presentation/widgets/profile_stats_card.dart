import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef ProfileStatDisplay = ({String label, String value});

/// Fixed three-slot source presentation with caller-formatted server values.
class ProfileStatsCard extends StatelessWidget {
  const ProfileStatsCard({
    super.key,
    required this.elementId,
    required this.level,
    required this.points,
    required this.coins,
  });

  final String elementId;
  final ProfileStatDisplay level, points, coins;

  @override
  Widget build(BuildContext context) {
    final persian = Directionality.of(context) == TextDirection.rtl;
    final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
    final stats = [level, points, coins];
    final valueStyle = SettingsProfileInstanceText.statValue(persian: persian)
        .copyWith(color: roles.color('On Surface/Emphasis'));
    final labelStyle = SettingsProfileInstanceText.statLabel(persian: persian)
        .copyWith(color: roles.color('On Surface/Variant'));
    Widget cell(ProfileStatDisplay stat) => Column(
      mainAxisSize: MainAxisSize.min,
      spacing: SettingsProfileInstanceMetrics.statGap,
      children: [
        Text(stat.value, textAlign: TextAlign.center, style: valueStyle),
        Text(stat.label, textAlign: TextAlign.center, style: labelStyle),
      ],
    );
    double widthOf(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.profile-stats',
      sourceNode: '23168:224368',
      rawName: 'Stats Card',
      sourcePath:
          'design/figma/2026-12-01_settings-profile-instances/appearance.json',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: roles.surfaceContainerBase,
          borderRadius: const BorderRadiusDirectional.all(
            Radius.circular(SettingsProfileInstanceMetrics.statRadius),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: SettingsProfileInstanceMetrics.statPaddingInline,
            vertical: SettingsProfileInstanceMetrics.statPaddingBlock,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columnWidth =
                  (constraints.maxWidth -
                      (stats.length - 1) *
                          SettingsProfileInstanceMetrics.statDividerWidth) /
                  stats.length;
              // D-044: grow vertically when scaled content cannot fit. Do not
              // shrink the font or split ordinary account amounts into lines.
              final stacked = stats.any(
                (stat) =>
                    widthOf(stat.value, valueStyle) > columnWidth ||
                    widthOf(stat.label, labelStyle) > columnWidth,
              );
              if (stacked) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, stat) in stats.indexed) ...[
                      if (index > 0)
                        SizedBox(
                          height:
                              SettingsProfileInstanceMetrics.statDividerWidth,
                          child: ColoredBox(color: roles.color('Surface/Base')),
                        ),
                      cell(stat),
                    ],
                  ],
                );
              }
              return Row(
                children: [
                  for (final (index, stat) in stats.indexed) ...[
                    if (index > 0)
                      SizedBox(
                        width: SettingsProfileInstanceMetrics.statDividerWidth,
                        height:
                            SettingsProfileInstanceMetrics.statDividerHeight,
                        child: ColoredBox(color: roles.color('Surface/Base')),
                      ),
                    Expanded(child: cell(stat)),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
