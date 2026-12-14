import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/tour/tour_target.dart';
import 'package:mygame_p2e/shared/formatting/text_direction.dart';

import 'cover_image.dart';

import 'package:mygame_p2e/shared/tokens/game_row_tokens.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';

/// Three source geometries of the same row (E-106).
enum GameInfoLayout { featured, card, quest }

/// Presentational game identity row. Text arrives display-ready.
class GameInfoRow extends StatelessWidget {
  const GameInfoRow({
    super.key,
    required this.elementId,
    required this.layout,
    required this.icon,
    required this.name,
    required this.creator,
    required this.actionLabel,
    this.showMark = true,
    this.onAction,
    this.actionContent,
    this.caption,
    this.captionAnchorId,
    this.runtimeLocator,
  }) : assert(name != '' && creator != '' && actionLabel != ''),
       assert(caption == null || caption != '');

  final String elementId, name, creator, actionLabel;
  final GameInfoLayout layout;
  final ImageProvider icon;
  final bool showMark;
  final VoidCallback? onAction;
  final Widget? actionContent;
  final String? caption;
  final String? captionAnchorId;
  final UiRuntimeLocator? runtimeLocator;

  @override
  Widget build(BuildContext context) {
    final spec = switch (layout) {
      // Master Game Row 19864:50100 (Game Hero Card instance), D-401.
      GameInfoLayout.featured => (
        icon: GameRowTokens.icon,
        padding: HomeTokens.infoFeaturedPadding,
        gap: HomeTokens.infoFeaturedGap,
        textGap: HomeTokens.infoFeaturedTextGap,
        minHeight: HomeTokens.infoFeaturedHeight,
        nameStyle: HomeText.featuredName,
        nameRole: HomeRoles.featuredName,
        source: '19864:50100',
      ),
      GameInfoLayout.card => (
        icon: HomeTokens.infoCardIcon,
        padding: HomeTokens.infoCardPadding,
        gap: HomeTokens.infoCardGap,
        textGap: HomeTokens.infoCardTextGap,
        minHeight: 0.0,
        nameStyle: HomeText.cardName,
        nameRole: HomeRoles.cardName,
        source: '18457:12229',
      ),
      GameInfoLayout.quest => (
        icon: HomeTokens.infoQuestIcon,
        padding: HomeTokens.infoQuestPadding,
        gap: HomeTokens.infoQuestGap,
        textGap: HomeTokens.infoQuestTextGap,
        minHeight: HomeTokens.infoQuestHeight,
        nameStyle: HomeText.questName,
        nameRole: HomeRoles.questName,
        source: '18457:13272',
      ),
    };
    final supporting = HomeRoles.infoSupporting.resolve(context);
    final master = layout != GameInfoLayout.quest;
    final persian = Directionality.of(context) == TextDirection.rtl;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final direction = Directionality.of(context);
    final nameDirection = contentTextDirection(name, direction);
    final creatorDirection = contentTextDirection(creator, direction);
    final picture = ClipRRect(
      borderRadius: const BorderRadiusDirectional.all(
        Radius.circular(HomeTokens.infoIconRadius),
      ),
      child: Image(
        image: resizedCover(context, icon, spec.icon),
        width: spec.icon,
        height: spec.icon,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.low,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => SizedBox.square(dimension: spec.icon),
      ),
    );
    final names = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          textDirection: nameDirection,
          textAlign: nameDirection == direction
              ? TextAlign.start
              : TextAlign.end,
          style: spec.nameStyle.copyWith(color: spec.nameRole.resolve(context)),
        ),
        SizedBox(height: spec.textGap),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                creator,
                textDirection: creatorDirection,
                textAlign: creatorDirection == direction
                    ? TextAlign.start
                    : TextAlign.end,
                style: HomeText.creator.copyWith(color: supporting),
              ),
            ),
            if (showMark) ...[
              const SizedBox(width: HomeTokens.infoMarkGap),
              Text('®', style: HomeText.creator.copyWith(color: supporting)),
            ],
          ],
        ),
      ],
    );
    final action = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        actionContent ??
            AppButton(
              elementId: '$elementId.action',
              label: actionLabel,
              onPressed: onAction,
              family: AppButtonFamily.hug,
              size: AppButtonSize.small,
              type: AppButtonType.tonal,
              backgroundColor: switch (layout) {
                // Master Game Row and Games Expand Card: Surface Container/Low.
                GameInfoLayout.card ||
                GameInfoLayout.featured => roles.color('Surface Container/Low'),
                // v2 Mission Card Continue is Surface Container/High.
                GameInfoLayout.quest => roles.color('Surface Container/High'),
              },
              foregroundColor: roles.color('On Surface/Emphasis'),
              feedback: layout == GameInfoLayout.quest
                  ? AppButtonFeedback.standard
                  : AppButtonFeedback.playNow,
            ),
        if (caption != null) ...[
          const SizedBox(height: HomeTokens.infoActionGap),
          () {
            final captionText = Text(
              caption!,
              style: layout == GameInfoLayout.quest
                  ? HomeText.caption.copyWith(color: supporting)
                  : _masterCaption(context, supporting),
            );
            final anchor = captionAnchorId;
            if (anchor == null) return captionText;
            return TourTarget(id: anchor, child: captionText);
          }(),
        ],
      ],
    );
    final identityRow = Row(
      children: [
        picture,
        SizedBox(width: spec.gap),
        Expanded(child: names),
      ],
    );
    final row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: spec.minHeight),
      child: Padding(
        padding: EdgeInsetsDirectional.all(spec.padding),
        child: MediaQuery.textScalerOf(context).scale(1) > 1
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  identityRow,
                  SizedBox(height: spec.gap),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: action,
                  ),
                ],
              )
            : Row(
                children: [
                  picture,
                  SizedBox(width: spec.gap),
                  Expanded(child: names),
                  SizedBox(width: spec.gap),
                  action,
                ],
              ),
      ),
    );
    final child = layout == GameInfoLayout.featured
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: HomeRoles.featuredSurface.resolve(context),
              borderRadius: const BorderRadiusDirectional.all(
                Radius.circular(HomeTokens.infoFeaturedRadius),
              ),
              // Light-only legacy source shadow; Master Game Row is Dark only
              // (no shadow in Dark), so the Light twin is kept until designed.
              boxShadow: HomeShadows.featured.of(Theme.of(context).brightness),
            ),
            child: row,
          )
        : row;
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'game.info-row',
      structureRef: 'game.info-row',
      fileKey: master
          ? DesignSource.masterFileKey
          : DesignSource.legacyDevelopmentFileKey,
      variantId: switch (layout) {
        GameInfoLayout.featured => persian ? '21058:43856' : '19864:50100',
        GameInfoLayout.card => persian ? '21035:28313' : '18457:12229',
        GameInfoLayout.quest => spec.source,
      },
      componentSetId: switch (layout) {
        GameInfoLayout.featured => '21058:43878',
        GameInfoLayout.card => '18457:14486',
        GameInfoLayout.quest => null,
      },
      rawSetName: switch (layout) {
        GameInfoLayout.featured => 'Game Row',
        GameInfoLayout.card => 'Games Expand Card',
        GameInfoLayout.quest => 'Game Card',
      },
      rawVariantName: master
          ? 'Language=${persian ? 'FA' : 'EN'}'
          : layout.name,
      variants: {'layout': layout.name},
      resolved: {'source': spec.source},
      declared: const {},
      child: child,
    );
  }
}

/// Master Game Row caption (Baseline/Status-Medium SemiBold 10, D-401).
TextStyle _masterCaption(BuildContext context, Color color) {
  final persian = Directionality.of(context) == TextDirection.rtl;
  return BundledTypography.resolve(
    TextStyle(
      fontFamily: BundledTypography.family(persian: persian),
      fontFamilyFallback: BundledTypography.fallbackFor(persian: persian),
      fontSize: GameRowTokens.captionSize,
      fontWeight: FontWeight.w600,
      height:
          GameRowTokens.captionLine(persian: persian) /
          GameRowTokens.captionSize,
      letterSpacing: GameRowTokens.captionTracking(persian: persian),
      color: color,
      decoration: TextDecoration.none,
    ),
  );
}
