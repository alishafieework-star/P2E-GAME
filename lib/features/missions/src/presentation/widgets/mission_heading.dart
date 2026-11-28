import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

enum MissionHeadingSpacing { content, tabs }

class MissionHeading extends StatelessWidget {
  const MissionHeading({
    super.key,
    required this.title,
    this.subtitle = '',
    this.action,
    this.spacing = MissionHeadingSpacing.content,
  });
  final String title, subtitle;
  final Widget? action;
  final MissionHeadingSpacing spacing;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        MissionMetrics.headingPadding - MissionMetrics.pageInset,
        MissionMetrics.ticketNotch,
        0,
        MissionMetrics.ticketNotch +
            (spacing == MissionHeadingSpacing.content
                ? MissionMetrics.pageInset
                : 0),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: ShopText.page),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: HomeTokens.rewardAmountUnitGap),
                  Text(
                    subtitle,
                    style: MissionText.subtitle.copyWith(
                      color: roles.color('On Surface/Base'),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: MissionMetrics.gap),
            action!,
          ],
        ],
      ),
    );
  }
}
