import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import 'games_component_identity.dart';
import 'games_item_parts.dart';

import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';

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
    this.showMark = false,
    this.onFollow,
    this.runtimeLocator,
  });

  final String elementId, name, tagline, followLabel, notifyLabel;
  final ImageProvider logo;
  final List<StudioStat> stats;
  final bool isFollowing, showMark;
  final VoidCallback? onFollow;
  final UiRuntimeLocator? runtimeLocator;

  @override
  Widget build(BuildContext context) => gamesComponentIdentity(
    context,
    elementId: elementId,
    componentId: 'games.studio-hero',
    sourceNode: isFollowing ? '19469:26509' : '23168:200850',
    sourceName: 'Studio Hero',
    locator: runtimeLocator,
    variants: {'following': isFollowing.toString()},
    child: _content(context),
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
        DecoratedBox(
          decoration: BoxDecoration(
            color: GamesComponentPaints.studioLogoScrim
                .resolve(context)
                .withValues(
                  alpha: GamesComponentMetrics.studioLogoScrimOpacity,
                ),
            borderRadius: const BorderRadiusDirectional.all(
              Radius.circular(GamesComponentMetrics.studioLogoRadius),
            ),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(
              GamesComponentMetrics.studioLogoInset,
            ),
            child: GamesItemImage(
              image: logo,
              extent:
                  GamesComponentMetrics.heroLogo -
                  GamesComponentMetrics.studioLogoInset * 2,
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(height: GameDetailsTokens.cardGap),
        Text.rich(
          TextSpan(
            text: name,
            children: [
              if (showMark)
                TextSpan(
                  text: ' ®',
                  style: GamesComponentText.studioMeta.copyWith(
                    color: GameDetailsRoles.emphasis.resolve(context),
                  ),
                ),
            ],
          ),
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
                        if (stat.icon != null)
                          const AssetAppIcon(
                            AppIconId.star,
                            style: AppIconStyle.fill,
                            size: GamesComponentMetrics.studioStatStar,
                            color: HtmlJourneyTokens.gold,
                            decorative: true,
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
                size: AppButtonSize.large,
                tone: isFollowing ? AppButtonTone.source : AppButtonTone.accent,
                backgroundColor: isFollowing
                    ? const ThemedRole(
                        dark: 'Surface Container/High',
                        light: 'Surface Container/High',
                      ).resolve(context)
                    : null,
                foregroundColor: isFollowing
                    ? const ThemedRole(
                        dark: 'Alpha/White',
                        light: 'Alpha/White',
                      ).resolve(context)
                    : null,
                icon: AssetAppIcon(
                  isFollowing ? AppIconId.check : AppIconId.add,
                ),
                iconMode: ButtonIconMode.outline,
                onPressed: onFollow,
              ),
            ),
            const SizedBox(width: GameDetailsTokens.cardGap),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(
                  Radius.circular(GamesComponentMetrics.studioActionRadius),
                ),
                border: isFollowing
                    ? Border.all(
                        color: const ThemedRole(
                          dark: 'Action/Accent',
                          light: 'Action/Accent',
                        ).resolve(context),
                        width: GamesComponentMetrics.studioNotifyBorder,
                      )
                    : null,
              ),
              child: AppButton(
                elementId: '$elementId.notify',
                runtimeLocator: runtimeLocator?.slot('notify'),
                label: notifyLabel,
                family: AppButtonFamily.icon,
                size: AppButtonSize.large,
                backgroundColor: isFollowing
                    ? GamesComponentPaints.studioNotifyPlate.resolve(context)
                    : const ThemedRole(
                        dark: 'Surface Container/High',
                        light: 'Surface Container/High',
                      ).resolve(context),
                foregroundColor: isFollowing
                    ? const ThemedRole(
                        dark: 'Surface/Base',
                        light: 'Surface/Base',
                      ).resolve(context)
                    : const ThemedRole(
                        dark: 'Alpha/White',
                        light: 'Alpha/White',
                      ).resolve(context),
                icon: AssetAppIcon(
                  AppIconId.notifications,
                  style: isFollowing ? AppIconStyle.fill : AppIconStyle.outline,
                ),
                iconMode: isFollowing
                    ? ButtonIconMode.fill
                    : ButtonIconMode.outline,
                onPressed: null,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
