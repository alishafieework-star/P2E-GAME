import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'games_component_identity.dart';
import 'games_item_parts.dart';

@immutable
class StudioStat {
  const StudioStat({required this.label, required this.value, this.icon});

  final String label, value;
  final AppIcon? icon;
}

class StudioHero extends StatelessWidget {
  const StudioHero({
    super.key,
    required this.elementId,
    required this.logo,
    required this.name,
    required this.tagline,
    required this.stats,
    required this.isFollowing,
    required this.followLabel,
    required this.notifyLabel,
    this.wallpaper,
    this.onFollow,
    this.runtimeLocator,
  });

  final String elementId, name, tagline, followLabel, notifyLabel;
  final ImageProvider logo;
  final ImageProvider? wallpaper;
  final List<StudioStat> stats;
  final bool isFollowing;
  final VoidCallback? onFollow;
  final UiRuntimeLocator? runtimeLocator;

  @override
  Widget build(BuildContext context) => gamesComponentIdentity(
    context,
    elementId: elementId,
    componentId: 'games.studio-hero',
    sourceNode: isFollowing ? '19469:26509' : '19469:26419',
    sourceName: 'Studio Hero',
    locator: runtimeLocator,
    variants: {'following': isFollowing.toString()},
    child: Stack(
      children: [
        if (wallpaper case final ImageProvider image)
          Positioned.fill(
            child: Image(
              image: image,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        _content(context),
      ],
    ),
  );

  Widget _content(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(
      GameDetailsTokens.cardPadding,
      GamesComponentMetrics.heroTop,
      GameDetailsTokens.cardPadding,
      GamesComponentMetrics.heroBottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GamesItemImage(
          image: logo,
          extent: GamesComponentMetrics.heroLogo,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: GameDetailsTokens.cardGap),
        Text(
          name,
          style: GamesComponentText.studioTitle.copyWith(
            color: GameDetailsRoles.emphasis.resolve(context),
          ),
          textAlign: TextAlign.center,
        ),
        Text(
          tagline,
          style: GamesComponentText.studioMeta.copyWith(
            color: GameDetailsRoles.variant.resolve(context),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: GameDetailsTokens.cardGap),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: GamesComponentMetrics.heroStatsGap,
          children: [
            for (final stat in stats)
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: GamesComponentMetrics.introGap,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: GamesComponentMetrics.sponsoredGroupGap,
                      children: [
                        Text(
                          stat.value,
                          style: GamesComponentText.studioStat.copyWith(
                            color: GameDetailsRoles.emphasis.resolve(context),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (stat.icon case final AppIcon icon)
                          ExcludeSemantics(
                            child: SizedBox.square(
                              dimension: GamesComponentMetrics.reelViewIcon,
                              child: icon,
                            ),
                          ),
                      ],
                    ),
                    Text(
                      stat.label,
                      style: GamesComponentText.studioMeta.copyWith(
                        color: GameDetailsRoles.variant.resolve(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: GameDetailsTokens.cardGap),
        Row(
          children: [
            Expanded(
              child: AppButton(
                elementId: '$elementId.follow',
                runtimeLocator: runtimeLocator?.slot('follow'),
                label: followLabel,
                family: AppButtonFamily.fill,
                icon: AssetAppIcon(
                  isFollowing ? AppIconId.check : AppIconId.add,
                ),
                iconMode: ButtonIconMode.fill,
                onPressed: onFollow,
              ),
            ),
            const SizedBox(width: GameDetailsTokens.cardGap),
            AppButton(
              elementId: '$elementId.notify',
              runtimeLocator: runtimeLocator?.slot('notify'),
              label: notifyLabel,
              family: AppButtonFamily.icon,
              type: AppButtonType.tonal,
              icon: const AssetAppIcon(AppIconId.notifications),
              iconMode: isFollowing
                  ? ButtonIconMode.fill
                  : ButtonIconMode.outline,
              onPressed: null,
            ),
          ],
        ),
      ],
    ),
  );
}
