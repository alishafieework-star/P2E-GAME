import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

enum MissionCardBodyPresentation { panel, precomposed }

enum MissionCardSpacing { list, carousel }

enum MissionCardHeaderPresentation { standard, sourceCard }

/// Common source card anatomy. Slots are display-ready and cannot perform I/O.
class MissionSurfaceCard extends StatelessWidget {
  const MissionSurfaceCard({
    super.key,
    required this.title,
    required this.body,
    this.subtitle = '',
    this.subtitleMark = '',
    this.icon,
    this.leading,
    this.trailing,
    this.onHeader,
    this.actions = const [],
    this.bodyPresentation = MissionCardBodyPresentation.panel,
    this.spacing = MissionCardSpacing.list,
    this.headerPresentation = MissionCardHeaderPresentation.standard,
  });
  final String title, subtitle, subtitleMark;
  final ImageProvider? icon;
  final Widget? leading;
  final Widget? trailing;
  final Widget body;
  final VoidCallback? onHeader;
  final List<Widget> actions;
  final MissionCardBodyPresentation bodyPresentation;
  final MissionCardSpacing spacing;
  final MissionCardHeaderPresentation headerPresentation;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final stackTrailing = MediaQuery.textScalerOf(context).scale(1) > 1;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        bottom: spacing == MissionCardSpacing.list ? MissionMetrics.gap : 0,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: roles.color('Surface Container/Base'),
          borderRadius: BorderRadiusDirectional.circular(
            MissionMetrics.cardRadius,
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(MissionMetrics.pageInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PressAction(
                onPressed: onHeader,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  children: [
                    if (leading != null) ...[
                      leading!,
                      const SizedBox(width: MissionMetrics.gap),
                    ] else if (icon != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadiusDirectional.circular(
                          headerPresentation ==
                                  MissionCardHeaderPresentation.sourceCard
                              ? MissionMetrics.sponsoredIconRadius
                              : MissionMetrics.categoryIconRadius,
                        ),
                        child: Image(
                          image: icon!,
                          width: HomeTokens.infoQuestIcon,
                          height: HomeTokens.infoQuestIcon,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox.square(
                            dimension: HomeTokens.infoQuestIcon,
                          ),
                        ),
                      ),
                      const SizedBox(width: MissionMetrics.gap),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: ShopText.sheet.copyWith(
                              color: roles.color('On Surface/Emphasis'),
                            ),
                          ),
                          if (subtitle.isNotEmpty) ...[
                            const SizedBox(height: HomeTokens.infoQuestTextGap),
                            Wrap(
                              spacing: HomeTokens.infoQuestTextGap,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  subtitle,
                                  style: ShopText.bodyStrong.copyWith(
                                    color: roles.color('On Surface/Base'),
                                  ),
                                ),
                                if (subtitleMark.isNotEmpty)
                                  Text(
                                    subtitleMark,
                                    style: ShopText.bodyStrong.copyWith(
                                      color: roles.color('On Surface/Base'),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (trailing != null && !stackTrailing) ...[
                      const SizedBox(width: MissionMetrics.innerGap),
                      trailing!,
                    ],
                  ],
                ),
              ),
              if (trailing != null && stackTrailing)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    top: MissionMetrics.innerGap,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: trailing,
                  ),
                ),
              const SizedBox(height: MissionMetrics.pageInset),
              if (bodyPresentation == MissionCardBodyPresentation.precomposed)
                body
              else
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: roles.color('Surface Container/High'),
                    borderRadius: BorderRadiusDirectional.circular(
                      MissionMetrics.panelRadius,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(
                      MissionMetrics.pageInset,
                    ),
                    child: body,
                  ),
                ),
              for (final action in actions) ...[
                const SizedBox(height: MissionMetrics.pageInset),
                action,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
