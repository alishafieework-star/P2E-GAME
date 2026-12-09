import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:p2e_design_system/design_system.dart';

import 'player_hub_widgets.dart';

import 'package:mygame_p2e/shared/tokens/generated/player_profile.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

class PlayerHubPlaytimeHeading extends StatelessWidget {
  const PlayerHubPlaytimeHeading({super.key, required this.item});
  final PlayerHubTileData item;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (item.icon != null)
        Image.network(
          item.icon.toString(),
          width: PlayerProfileMetrics.sheetGameIcon,
          height: PlayerProfileMetrics.sheetGameIcon,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      const SizedBox(width: PlayerProfileMetrics.smallGap),
      Flexible(child: Text(item.title, style: ShopText.body)),
    ],
  );
}

class PlayerHubPlaytimeHero extends StatelessWidget {
  const PlayerHubPlaytimeHero({super.key, required this.item});
  final PlayerHubTileData item;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final blue = PlayerProfilePaints.level.resolve(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: roles.color('Outline/Variant'),
            width: PlayerProfileMetrics.heroRule,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          top: PlayerProfileMetrics.heroTop,
          bottom: PlayerProfileMetrics.heroBottom,
        ),
        child: Column(
          children: [
            SvgPicture.asset(
              'assets/images/profile/wing_${item.rank}.svg',
              width: PlayerProfileMetrics.sheetHeroArt,
              height: PlayerProfileMetrics.sheetHeroArt,
              colorFilter: ColorFilter.mode(blue, BlendMode.srcIn),
              excludeFromSemantics: true,
            ),
            Text(
              item.value,
              style: PlayerProfileText.playtimeAmount.copyWith(color: blue),
            ),
            Text(item.caption, style: ShopText.body.copyWith(color: blue)),
            const SizedBox(height: PlayerProfileMetrics.gap),
            Text(
              item.title,
              style: PlayerProfileText.playtimeTitle.copyWith(
                color: roles.color('On Surface/Emphasis'),
              ),
            ),
            Text(
              item.subtitle,
              style: ShopText.body.copyWith(
                color: roles.color('On Surface/Base'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PlayerHubLevelRow extends StatelessWidget {
  const PlayerHubLevelRow({
    super.key,
    required this.item,
    required this.current,
    required this.last,
  });
  final PlayerHubTileData item;
  final bool current, last;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final color = current
        ? PlayerProfilePaints.level.resolve(context)
        : roles.color('On Surface/Base');
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (!last)
          PositionedDirectional(
            start: PlayerProfileMetrics.rankConnectorStart,
            top: PlayerProfileMetrics.rankConnectorTop,
            bottom: -(current
                ? PlayerProfileMetrics.rankCurrentConnectorEnd
                : PlayerProfileMetrics.rankConnectorEnd),
            child: Container(
              width: PlayerProfileMetrics.rankConnectorWidth,
              decoration: BoxDecoration(
                color: current
                    ? color
                    : roles.color('Surface Container/Highest'),
                borderRadius: BorderRadiusDirectional.circular(
                  PlayerProfileMetrics.rankConnectorRadius,
                ),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: PlayerProfileMetrics.rankPadding,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: PlayerProfileMetrics.rankWidth,
                child: Center(
                  child: SvgPicture.asset(
                    'assets/images/profile/wing_${item.rank}.svg',
                    width: PlayerProfileMetrics.rankArt,
                    height: PlayerProfileMetrics.rankArt,
                    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                    excludeFromSemantics: true,
                  ),
                ),
              ),
              const SizedBox(width: PlayerProfileMetrics.inset),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    top: PlayerProfileMetrics.rankTextTop,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: PlayerProfileText.rank.copyWith(
                          color: roles.color('On Surface/Emphasis'),
                        ),
                      ),
                      SizedBox(
                        height: current
                            ? PlayerProfileMetrics.rankCurrentGap
                            : PlayerProfileMetrics.badgeTextLift,
                      ),
                      Text(
                        current
                            ? '${item.value} ${item.caption}'
                            : item.subtitle,
                        style: ShopText.body.copyWith(color: color),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
