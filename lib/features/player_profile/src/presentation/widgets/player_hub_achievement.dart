import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'player_hub_widgets.dart';

import 'package:mygame_p2e/shared/tokens/generated/player_profile.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Effective HTML .achc / .ach-b / .rar, with API-selected supported artwork.
class PlayerHubAchievement extends StatelessWidget {
  const PlayerHubAchievement({super.key, required this.item});
  final PlayerHubTileData item;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final background = switch (item.rarity) {
      PlayerHubBadgeRarity.uncommon =>
        PlayerProfilePaints.uncommonBackground.resolve(context),
      PlayerHubBadgeRarity.rare => PlayerProfilePaints.rareBackground.resolve(
        context,
      ),
      _ => roles.color('Surface Container/High'),
    };
    final ink = switch (item.rarity) {
      PlayerHubBadgeRarity.uncommon => PlayerProfilePaints.uncommonText.resolve(
        context,
      ),
      PlayerHubBadgeRarity.rare => PlayerProfilePaints.rareText.resolve(
        context,
      ),
      _ => roles.color('On Surface/Emphasis'),
    };
    final summary = item.badge == PlayerHubBadgeArt.summary;
    final white = PlayerProfilePaints.badgeInk.resolve(context);
    return SizedBox(
      width: PlayerProfileMetrics.achievementWidth,
      child: PlayerHubBox(
        appearance: PlayerHubBoxAppearance.achievement,
        child: Column(
          children: [
            RepaintBoundary(
              child: ClipOval(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: summary
                        ? RadialGradient(
                            center: const AlignmentDirectional(
                              PlayerProfileMetrics.summaryCenterX,
                              PlayerProfileMetrics.summaryCenterY,
                            ),
                            radius: PlayerProfileMetrics.summaryRadius,
                            colors: [
                              PlayerProfilePaints.summaryStart.resolve(context),
                              PlayerProfilePaints.summaryEnd.resolve(context),
                            ],
                          )
                        : LinearGradient(
                            begin: const AlignmentDirectional(
                              -PlayerProfileMetrics.badgeGradientX,
                              -PlayerProfileMetrics.badgeGradientY,
                            ),
                            end: const AlignmentDirectional(
                              PlayerProfileMetrics.badgeGradientX,
                              PlayerProfileMetrics.badgeGradientY,
                            ),
                            colors: [
                              PlayerProfilePaints.badgeStart.resolve(context),
                              PlayerProfilePaints.badgeEnd.resolve(context),
                            ],
                          ),
                  ),
                  child: SizedBox.square(
                    dimension: PlayerProfileMetrics.achievementArt,
                    child: summary
                        ? Center(
                            child: AssetAppIcon(
                              AppIconId.trophy,
                              style: AppIconStyle.fill,
                              size: PlayerProfileMetrics.achievementGlyph,
                              color: white,
                              decorative: true,
                            ),
                          )
                        : CustomPaint(
                            painter: _BadgeDecor(
                              arc: item.badge == PlayerHubBadgeArt.arc,
                              ink: white,
                              shadow: PlayerProfilePaints.badgeShadow.resolve(
                                context,
                              ),
                            ),
                            child: Center(
                              child: Transform.translate(
                                offset: const Offset(
                                  0,
                                  -PlayerProfileMetrics.badgeTextLift,
                                ),
                                child: Text(
                                  item.value,
                                  style: PlayerProfileText.achievementAmount
                                      .copyWith(color: white),
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: PlayerProfileMetrics.achievementGap),
            Text(
              item.title,
              textAlign: TextAlign.center,
              style: ShopText.title,
            ),
            const SizedBox(height: PlayerProfileMetrics.achievementGap),
            Text(
              item.subtitle,
              textAlign: TextAlign.center,
              maxLines: MediaQuery.textScalerOf(context).scale(1) > 1
                  ? null
                  : 1,
              overflow: MediaQuery.textScalerOf(context).scale(1) > 1
                  ? null
                  : TextOverflow.ellipsis,
              style: PlayerProfileText.caption.copyWith(
                color: roles.color('On Surface/Base'),
              ),
            ),
            const SizedBox(height: PlayerProfileMetrics.achievementGap),
            DecoratedBox(
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadiusDirectional.circular(
                  PlayerProfileMetrics.badgeRadius,
                ),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: PlayerProfileMetrics.badgeHeight,
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: PlayerProfileMetrics.columnGap,
                    vertical: PlayerProfileMetrics.badgeVertical,
                  ),
                  child: Text(
                    item.caption,
                    textAlign: TextAlign.center,
                    style: PlayerProfileText.badge.copyWith(color: ink),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgeDecor extends CustomPainter {
  const _BadgeDecor({
    required this.arc,
    required this.ink,
    required this.shadow,
  });
  final bool arc;
  final Color ink, shadow;
  @override
  void paint(Canvas canvas, Size size) {
    final outer = Offset.zero & size;
    final mask = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(outer.inflate(size.width))
      ..addOval(
        outer.shift(const Offset(0, -PlayerProfileMetrics.shadowOffset)),
      );
    canvas.drawPath(
      mask,
      Paint()
        ..color = shadow.withValues(alpha: PlayerProfileMetrics.shadowAlpha)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          PlayerProfileMetrics.shadowSigma,
        ),
    );
    if (!arc) return;
    final top =
        size.height *
        (1 + PlayerProfileMetrics.arcBottom - PlayerProfileMetrics.arcHeight);
    final paint = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = PlayerProfileMetrics.arcStroke;
    canvas.drawOval(
      Rect.fromLTWH(
        size.width * PlayerProfileMetrics.arcInset,
        top,
        size.width * (1 - 2 * PlayerProfileMetrics.arcInset),
        size.height * PlayerProfileMetrics.arcHeight,
      ),
      paint,
    );
    canvas.drawLine(
      Offset(size.width / 2, top - PlayerProfileMetrics.arcStemInset),
      Offset(
        size.width / 2,
        top -
            PlayerProfileMetrics.arcStemInset +
            size.height *
                PlayerProfileMetrics.arcHeight *
                PlayerProfileMetrics.arcStemLength,
      ),
      paint..strokeWidth = PlayerProfileMetrics.arcStemWidth,
    );
  }

  @override
  bool shouldRepaint(_BadgeDecor old) =>
      old.arc != arc || old.ink != ink || old.shadow != shadow;
}
