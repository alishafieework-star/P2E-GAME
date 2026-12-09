import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import 'games_component_identity.dart';
import 'games_item_parts.dart';

enum GameActionRowPresentation {
  chart,
  bookmark,
  studioCatalog,
  searchResult,
  playIcon,
}

class GameActionRow extends StatelessWidget {
  const GameActionRow({
    super.key,
    required this.elementId,
    required this.presentation,
    required this.image,
    required this.title,
    required this.detail,
    this.metadata,
    this.rank,
    this.rankMark,
    this.actionLabel,
    this.actionCaption,
    this.onAction,
    this.adLabel,
    this.bookmarkLabel,
    this.actionAccent = false,
    this.isBookmarked = false,
    this.onBookmark,
    this.runtimeLocator,
  }) : assert(
         presentation == GameActionRowPresentation.searchResult ||
                 presentation == GameActionRowPresentation.playIcon
             ? actionLabel == null
             : actionLabel != null,
       ),
       assert(
         rank == null ||
             presentation == GameActionRowPresentation.chart ||
             presentation == GameActionRowPresentation.studioCatalog,
       ),
       assert(
         rankMark == null || presentation == GameActionRowPresentation.chart,
       ),
       assert(
         actionCaption == null ||
             presentation == GameActionRowPresentation.studioCatalog,
       ),
       assert(
         adLabel == null ||
             presentation == GameActionRowPresentation.searchResult,
       ),
       assert(
         (bookmarkLabel != null) ==
             (presentation == GameActionRowPresentation.bookmark),
       );

  final String elementId, title, detail;
  final Widget? metadata;
  final GameActionRowPresentation presentation;
  final ImageProvider image;
  final String? rank, actionLabel, actionCaption, adLabel, bookmarkLabel;
  final AppIcon? rankMark;
  final bool isBookmarked, actionAccent;
  final VoidCallback? onAction, onBookmark;
  final UiRuntimeLocator? runtimeLocator;

  @override
  Widget build(BuildContext context) {
    final source = switch (presentation) {
      GameActionRowPresentation.chart => '19295:23479',
      GameActionRowPresentation.bookmark => '19391:24253',
      GameActionRowPresentation.studioCatalog => '19469:26459',
      GameActionRowPresentation.searchResult => '19218:25085',
      GameActionRowPresentation.playIcon => '19295:23452',
    };
    final search = presentation == GameActionRowPresentation.searchResult;
    final play = presentation == GameActionRowPresentation.playIcon;
    final chart = presentation == GameActionRowPresentation.chart;
    final studio = presentation == GameActionRowPresentation.studioCatalog;
    final compactAction =
        chart || studio || presentation == GameActionRowPresentation.bookmark;
    final gap = chart
        ? GamesComponentMetrics.chartRowGap
        : GameDetailsTokens.cardGap;
    final insets = switch (presentation) {
      GameActionRowPresentation.chart => const EdgeInsetsDirectional.symmetric(
        vertical: GamesComponentMetrics.chartRowInset,
      ),
      GameActionRowPresentation.bookmark =>
        const EdgeInsetsDirectional.symmetric(
          vertical: GameDetailsTokens.cardGap,
        ),
      GameActionRowPresentation.studioCatalog =>
        const EdgeInsetsDirectional.symmetric(
          vertical: GameDetailsTokens.cardGap,
        ),
      GameActionRowPresentation.searchResult ||
      GameActionRowPresentation.playIcon => const EdgeInsetsDirectional.all(
        GamesComponentMetrics.categoryPadding,
      ),
    };
    final row = Padding(
      padding: insets,
      child: Row(
        children: [
          if (rank case final String label) ...[
            if (rankMark != null)
              ExcludeSemantics(child: rankMark!)
            else if (presentation == GameActionRowPresentation.chart)
              ChartRankMark(rank: label)
            else
              Text(
                label,
                style:
                    (presentation == GameActionRowPresentation.studioCatalog
                            ? GamesComponentText.perkTitle
                            : GamesComponentText.rowTitle)
                        .copyWith(
                          color:
                              presentation ==
                                  GameActionRowPresentation.studioCatalog
                              ? GameDetailsRoles.variant.resolve(context)
                              : GameDetailsRoles.emphasis.resolve(context),
                        ),
              ),
            SizedBox(width: gap),
          ],
          GamesItemImage(
            image: image,
            extent: switch (presentation) {
              GameActionRowPresentation.chart =>
                GamesComponentMetrics.chartGameIcon,
              GameActionRowPresentation.bookmark =>
                GamesComponentMetrics.bookmarkGameIcon,
              GameActionRowPresentation.searchResult ||
              GameActionRowPresentation.playIcon =>
                GamesComponentMetrics.suggestionIcon,
              _ => GameDetailsTokens.studioLogo,
            },
          ),
          SizedBox(width: gap),
          Expanded(
            child: GamesItemText(
              title: title,
              detail: detail,
              detailContent: metadata,
              titleStyle:
                  presentation == GameActionRowPresentation.studioCatalog
                  ? GamesComponentText.perkTitle
                  : null,
            ),
          ),
          SizedBox(width: gap),
          if (adLabel case final String label)
            AppBadge(
              elementId: '$elementId.ad',
              runtimeLocator: runtimeLocator?.slot('ad'),
              label: label,
              size: BadgeSize.small,
              appearance: BadgeAppearance.outlined,
            ),
          if (search)
            const SizedBox.square(
              dimension: GamesComponentMetrics.suggestionIcon,
              child: Center(child: AssetAppIcon(AppIconId.chevronRight)),
            )
          else if (play)
            AppButton(
              elementId: '$elementId.action',
              runtimeLocator: runtimeLocator?.slot('action'),
              label: title,
              family: AppButtonFamily.icon,
              size: AppButtonSize.small,
              type: AppButtonType.tonal,
              icon: const AssetAppIcon(AppIconId.playArrow),
              iconMode: ButtonIconMode.fill,
              onPressed: onAction,
            )
          else
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstrainedBox(
                  constraints: compactAction
                      ? BoxConstraints(
                          maxHeight: MediaQuery.textScalerOf(context).scale(
                            studio
                                ? GamesComponentMetrics.studioRowActionHeight
                                : GamesComponentMetrics.chartActionHeight,
                          ),
                        )
                      : const BoxConstraints(),
                  child: AppButton(
                    elementId: '$elementId.action',
                    runtimeLocator: runtimeLocator?.slot('action'),
                    label: actionLabel!,
                    size: AppButtonSize.small,
                    type:
                        actionAccent ||
                            presentation ==
                                GameActionRowPresentation.studioCatalog
                        ? AppButtonType.filled
                        : AppButtonType.tonal,
                    tone: actionAccent
                        ? AppButtonTone.accent
                        : AppButtonTone.source,
                    backgroundColor: actionAccent
                        ? null
                        : presentation ==
                              GameActionRowPresentation.studioCatalog
                        ? const ThemedRole(
                            dark: 'Surface Container/High',
                            light: 'Surface Container/High',
                          ).resolve(context)
                        : chart && onAction != null
                        ? const ThemedRole(
                            dark: 'Surface Container/Highest',
                            light: 'Surface Container/Highest',
                          ).resolve(context)
                        : null,
                    foregroundColor:
                        presentation ==
                                GameActionRowPresentation.studioCatalog &&
                            !actionAccent
                        ? const ThemedRole(
                            dark: 'Alpha/White',
                            light: 'Alpha/White',
                          ).resolve(context)
                        : null,
                    onPressed: onAction,
                  ),
                ),
                if (actionCaption case final String caption)
                  // Master Studio Game Row 20229:132405 (Muted/Status-Medium).
                  Text(
                    caption,
                    style: GamesComponentText.studioRowCaption.copyWith(
                      color: GameDetailsRoles.variant.resolve(context),
                    ),
                  ),
              ],
            ),
          if (bookmarkLabel case final String label)
            Semantics(
              toggled: isBookmarked,
              child: AppButton(
                elementId: '$elementId.bookmark',
                runtimeLocator: runtimeLocator?.slot('bookmark'),
                label: label,
                family: AppButtonFamily.icon,
                size: AppButtonSize.small,
                type: AppButtonType.tonal,
                iconMode: isBookmarked
                    ? ButtonIconMode.fill
                    : ButtonIconMode.outline,
                icon: const AssetAppIcon(AppIconId.bookmark),
                onPressed: onBookmark,
              ),
            ),
        ],
      ),
    );
    return gamesComponentIdentity(
      context,
      elementId: elementId,
      componentId: 'games.game-action-row',
      sourceNode: source,
      sourceName: 'Game action row',
      locator: runtimeLocator,
      variants: {'presentation': presentation.name},
      child: search
          ? GamesItemAction(onPressed: onAction, child: row)
          : ButtonHitRegion(child: row),
    );
  }
}
