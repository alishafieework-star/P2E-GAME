import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:mygame_p2e/shared/widgets/cover_image.dart';
import 'package:p2e_design_system/design_system.dart';

import 'game_surface.dart';
import '../../widgets/games_component_identity.dart';
import '../../widgets/games_item_parts.dart';

enum StudioCardPresentation {
  moreBy,
  iconRow,
  labeledRow,
  singleGame,
  sponsored,
}

/// More-by-studio card: cover, simple game shelf, identity and action.
class StudioCard extends StatelessWidget {
  const StudioCard({
    super.key,
    required this.elementId,
    required this.cover,
    required this.games,
    required this.logo,
    required this.name,
    required this.tagline,
    this.actionLabel,
    this.onAction,
    this.presentation = StudioCardPresentation.moreBy,
    this.sponsorLabel,
    this.sponsorIcon,
    this.showMark = true,
    this.runtimeLocator,
  }) : assert(
         presentation == StudioCardPresentation.sponsored
             ? sponsorLabel != null && actionLabel == null && onAction == null
             : actionLabel != null && sponsorLabel == null,
       ),
       assert(
         (presentation != StudioCardPresentation.singleGame &&
                 presentation != StudioCardPresentation.sponsored) ||
             games.length == 1,
       );

  final String elementId, name, tagline;
  final String? actionLabel, sponsorLabel;
  final AppIcon? sponsorIcon;
  final StudioCardPresentation presentation;
  final ImageProvider cover, logo;
  final List<Widget> games;
  final bool showMark;
  final VoidCallback? onAction;
  final UiRuntimeLocator? runtimeLocator;

  static Widget gamePreview({
    required String name,
    required ImageProvider image,
    required bool showName,
    VoidCallback? onPressed,
  }) => GamesItemAction(
    onPressed: onPressed,
    child: Semantics(
      label: showName ? null : name,
      image: !showName,
      child: SizedBox(
        width: showName
            ? GameDetailsTokens.studioLogo + GameDetailsTokens.cardPadding
            : GamesComponentMetrics.studioPreviewIcon,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: GamesComponentMetrics.sponsoredGroupGap,
          children: [
            GamesItemImage(
              image: image,
              extent: showName
                  ? GameDetailsTokens.studioLogo
                  : GamesComponentMetrics.studioPreviewIcon,
            ),
            if (showName)
              Text(
                name,
                textAlign: TextAlign.center,
                style: GameDetailsText.labelSmall,
              ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (presentation != StudioCardPresentation.moreBy) {
      return _buildGamesCard(context);
    }
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'game.studio-card',
      structureRef: 'game.studio-card',
      fileKey: DesignSource.legacyDevelopmentFileKey,
      variantId: '18530:1911',
      componentSetId: null,
      rawSetName: 'Studio Card',
      rawVariantName: 'more-by',
      variants: const {},
      resolved: const {'source': '18526:12504'},
      declared: const {},
      child: GameSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: GameDetailsTokens.studioCoverHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image(
                    image: resizedCover(
                      context,
                      cover,
                      MediaQuery.sizeOf(context).width,
                    ),
                    fit: dark ? BoxFit.cover : BoxFit.fill,
                    filterQuality: FilterQuality.low,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => const SizedBox.expand(),
                  ),
                  ColoredBox(
                    color: GameDetailsPaints.studioScrim.resolve(context),
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.all(
                      GameDetailsTokens.studioCoverPadding,
                    ),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: games.length,
                      separatorBuilder: (_, _) => const SizedBox(
                        width: GameDetailsTokens.studioShelfGap,
                      ),
                      itemBuilder: (_, index) => games[index],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                GameDetailsTokens.cardPadding,
                GameDetailsTokens.cardPadding,
                GameDetailsTokens.cardPadding,
                0,
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadiusDirectional.all(
                      Radius.circular(GameDetailsTokens.studioLogoRadius),
                    ),
                    child: ColoredBox(
                      color: GameDetailsRoles.studioLogo.resolve(context),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(
                          GameDetailsTokens.studioLogoPadding,
                        ),
                        child: Image(
                          image: resizedCover(
                            context,
                            logo,
                            GameDetailsTokens.studioLogo,
                          ),
                          width:
                              GameDetailsTokens.studioLogo -
                              GameDetailsTokens.studioLogoPadding * 2,
                          height:
                              GameDetailsTokens.studioLogo -
                              GameDetailsTokens.studioLogoPadding * 2,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.low,
                          excludeFromSemantics: true,
                          errorBuilder: (_, _, _) => const SizedBox.square(
                            dimension:
                                GameDetailsTokens.studioLogo -
                                GameDetailsTokens.studioLogoPadding * 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: GameDetailsTokens.studioInfoGap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GameDetailsText.titleSmall.copyWith(
                                  color: GameDetailsRoles.emphasis.resolve(
                                    context,
                                  ),
                                ),
                              ),
                            ),
                            if (showMark)
                              Text(
                                '®',
                                style: GameDetailsText.titleSmall.copyWith(
                                  color: GameDetailsRoles.emphasis.resolve(
                                    context,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        Text(
                          tagline,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GameDetailsText.labelSmall.copyWith(
                            color: GameDetailsRoles.body.resolve(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.all(
                GameDetailsTokens.cardPadding,
              ),
              child: AppButton(
                elementId: '$elementId.action',
                label: actionLabel!,
                family: AppButtonFamily.fill,
                size: AppButtonSize.medium,
                type: AppButtonType.tonal,
                backgroundColor: GameDetailsRoles.studioAction.resolve(context),
                onPressed: onAction,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGamesCard(BuildContext context) {
    final source = switch (presentation) {
      StudioCardPresentation.iconRow => '19249:24727',
      StudioCardPresentation.labeledRow => '19295:23424',
      StudioCardPresentation.singleGame => '19406:24488',
      StudioCardPresentation.sponsored => '19310:23433',
      StudioCardPresentation.moreBy => throw StateError(
        'Use the more-by layout',
      ),
    };
    final locator = UiIdentityScope.resolve(context, override: runtimeLocator);
    return gamesComponentIdentity(
      context,
      elementId: elementId,
      componentId: 'game.studio-card',
      sourceNode: source,
      sourceName: 'Studio Card',
      locator: locator,
      variants: {'presentation': presentation.name},
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: SizedBox(
          width: GamesComponentMetrics.studioCardWidth,
          child: GameSurface(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadiusDirectional.only(
                    topStart: Radius.circular(GameDetailsTokens.cardRadius),
                    topEnd: Radius.circular(GameDetailsTokens.cardRadius),
                  ),
                  child: SizedBox(
                    height: GamesComponentMetrics.studioCardCoverHeight,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image(
                          image: resizedCover(
                            context,
                            cover,
                            GamesComponentMetrics.studioCardWidth,
                          ),
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
                          errorBuilder: (_, _, _) => const SizedBox.expand(),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                const ThemedRole(
                                  dark: 'Surface Container/Base',
                                  light: 'Surface Container/Base',
                                ).resolve(context).withValues(alpha: 0),
                                const ThemedRole(
                                  dark: 'Surface Container/Base',
                                  light: 'Surface Container/Base',
                                ).resolve(context),
                              ],
                            ),
                          ),
                        ),
                        if (sponsorLabel case final String label)
                          PositionedDirectional(
                            top: GameDetailsTokens.cardGap,
                            start: GameDetailsTokens.cardGap,
                            child: AppBadge(
                              elementId: '$elementId.sponsor',
                              runtimeLocator: locator?.slot('sponsor'),
                              label: label,
                              size: BadgeSize.small,
                              icon: sponsorIcon,
                              iconMode: sponsorIcon == null
                                  ? BadgeIconMode.none
                                  : BadgeIconMode.fill,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    GameDetailsTokens.cardGap,
                    GamesComponentMetrics.sponsoredGroupGap,
                    GameDetailsTokens.cardGap,
                    GameDetailsTokens.cardGap,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadiusDirectional.all(
                              Radius.circular(
                                GamesComponentMetrics.studioCardLogoRadius,
                              ),
                            ),
                            child: ColoredBox(
                              color: GamesComponentPaints.studioLogoScrim
                                  .resolve(context)
                                  .withValues(
                                    alpha: GamesComponentMetrics
                                        .studioLogoScrimOpacity,
                                  ),
                              child: GamesItemImage(
                                image: logo,
                                extent: GamesComponentMetrics.studioCardLogo,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(
                            width: GameDetailsTokens.studioInfoGap,
                          ),
                          Expanded(
                            child: GamesItemText(
                              title: name,
                              detail: tagline,
                              markText: showMark ? '®' : null,
                            ),
                          ),
                        ],
                      ),
                      if (games.isNotEmpty) ...[
                        const SizedBox(
                          height: GameDetailsTokens.studioLogoRadius,
                        ),
                        if (presentation == StudioCardPresentation.singleGame ||
                            presentation == StudioCardPresentation.sponsored)
                          games.first
                        else
                          Wrap(
                            spacing:
                                presentation == StudioCardPresentation.iconRow
                                ? GamesComponentMetrics.sponsoredGroupGap
                                : GameDetailsTokens.studioShelfGap,
                            runSpacing: GameDetailsTokens.cardGap,
                            children: games,
                          ),
                      ],
                      if (actionLabel case final String label) ...[
                        const SizedBox(height: GameDetailsTokens.cardGap),
                        AppButton(
                          elementId: '$elementId.action',
                          runtimeLocator: locator?.slot('action'),
                          label: label,
                          family: AppButtonFamily.fill,
                          size: AppButtonSize.small,
                          backgroundColor: const ThemedRole(
                            dark: 'Surface Container/Highest',
                            light: 'Surface Container/Highest',
                          ).resolve(context),
                          foregroundColor: const ThemedRole(
                            dark: 'On Surface/Base',
                            light: 'On Surface/Base',
                          ).resolve(context),
                          onPressed: onAction,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class StudioListedGame extends StatelessWidget {
  const StudioListedGame({
    super.key,
    required this.image,
    required this.name,
    required this.detail,
  });

  final ImageProvider image;
  final String name;
  final Widget detail;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const ThemedRole(
        dark: 'Surface Container/High',
        light: 'Surface Container/High',
      ).resolve(context),
      borderRadius: const BorderRadiusDirectional.all(
        Radius.circular(GameDetailsTokens.studioLogoRadius),
      ),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.all(GameDetailsTokens.cardGap),
      child: Row(
        children: [
          GamesItemImage(
            image: image,
            extent: GamesComponentMetrics.studioListedIcon,
            radius: GamesComponentMetrics.studioCardLogoRadius,
          ),
          const SizedBox(width: GameDetailsTokens.cardGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: GamesComponentText.rowTitle.copyWith(
                    color: GameDetailsRoles.emphasis.resolve(context),
                  ),
                ),
                detail,
              ],
            ),
          ),
          const AssetAppIcon(AppIconId.chevronRight),
        ],
      ),
    ),
  );
}
