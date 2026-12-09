import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import 'mission_header_artwork.dart';
import 'mission_panel.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

export 'mission_header_artwork.dart' show MissionCategoryGlyph;

/// Source category 19007:32820. All content is caller-prepared.
class MissionCategoryTile extends StatelessWidget {
  const MissionCategoryTile({
    super.key,
    required this.elementId,
    required this.title,
    required this.detail,
    required this.progress,
    required this.rewards,
    this.tokens = '',
    this.badge = '',
    this.glyph = MissionCategoryGlyph.games,
    this.wide = false,
    this.onPressed,
    this.completed = '',
    this.total = '',
    this.outOf = '',
  });
  final String elementId, title, detail, rewards, tokens, badge;
  final double progress;
  final MissionCategoryGlyph glyph;
  final bool wide;
  final VoidCallback? onPressed;
  final String completed, total, outOf;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final ink = roles.color('On Surface/Emphasis');
    final muted = roles.color('On Surface/Variant');
    final titleRow = ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: MissionMetrics.categoryTitleHeight,
      ),
      child: Row(
        children: [
          Flexible(
            child: Text(title, style: ShopText.title.copyWith(color: ink)),
          ),
          if (badge.isNotEmpty) ...[
            const SizedBox(width: MissionMetrics.innerGap),
            DecoratedBox(
              decoration: BoxDecoration(
                color: ShopPaints.categoryBadgeFill.resolve(context),
                borderRadius: BorderRadiusDirectional.circular(
                  MissionMetrics.panelRadius,
                ),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: MissionMetrics.badgeMinWidth,
                  minHeight: MissionMetrics.badgeMinHeight,
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: MissionMetrics.innerGap,
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      badge,
                      style: ShopText.categoryBadge.copyWith(color: ink),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
    final reward = MissionRewardRow(points: rewards, tokens: tokens);
    final summary = completed.isEmpty || total.isEmpty
        ? Text(detail, style: ShopText.body.copyWith(color: muted))
        : ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: MissionMetrics.categoryTitleHeight,
            ),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: MissionMetrics.rewardPadding,
              children: [
                Text(completed, style: ShopText.title.copyWith(color: ink)),
                Text(outOf, style: ShopText.body.copyWith(color: muted)),
                Text(total, style: ShopText.title.copyWith(color: ink)),
              ],
            ),
          );
    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: PressAction(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusDirectional.circular(
              MissionMetrics.panelRadius,
            ),
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: roles.color('Surface Container/Base'),
            borderRadius: BorderRadiusDirectional.circular(
              MissionMetrics.panelRadius,
            ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: wide
                  ? MissionMetrics.wideCategoryMinHeight
                  : MissionMetrics.categoryMinHeight,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(
                MissionMetrics.categoryPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: MissionMetrics.categoryIcon,
                    height: MissionMetrics.categoryIcon,
                    child: MissionCategoryArtwork(glyph),
                  ),
                  const SizedBox(height: MissionMetrics.gap),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [titleRow, summary],
                          ),
                        ),
                        reward,
                      ],
                    )
                  else ...[
                    titleRow,
                    summary,
                  ],
                  const SizedBox(height: MissionMetrics.gap),
                  MissionProgressLine(value: progress),
                  if (!wide) ...[
                    const SizedBox(height: MissionMetrics.gap),
                    reward,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
