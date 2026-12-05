import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'account_instance_identity.dart';

typedef ProfileLibraryEntry = ({
  String title,
  String category,
  String? rating,
  String? size,
  String? status,
  String action,
  ImageProvider<Object>? image,
  VoidCallback? onOpen,
});

class ProfileGamesList extends StatelessWidget {
  const ProfileGamesList({
    super.key,
    required this.elementId,
    required this.order,
    required this.installedLabel,
    required this.bookmarksLabel,
    required this.installedEmpty,
    required this.bookmarksEmpty,
    required this.installed,
    required this.bookmarks,
  });

  final String elementId,
      installedLabel,
      bookmarksLabel,
      installedEmpty,
      bookmarksEmpty;
  final List<String> order;
  final List<ProfileLibraryEntry> installed, bookmarks;

  @override
  Widget build(BuildContext context) => accountInstanceIdentity(
    context,
    elementId: elementId,
    componentId: 'account.profile-games',
    sourceNode: '23168:224961',
    rawName: 'My games body',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final section in order)
          if (section == 'installed' || section == 'bookmarked')
            _section(
              context,
              section == 'installed' ? installedLabel : bookmarksLabel,
              section == 'installed' ? installed : bookmarks,
              section == 'installed' ? installedEmpty : bookmarksEmpty,
              section == 'bookmarked',
            ),
      ],
    ),
  );

  Widget _section(
    BuildContext context,
    String label,
    List<ProfileLibraryEntry> games,
    String empty,
    bool bookmarks,
  ) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final emptyStyle = bookmarks
        ? SettingsProfileInstanceText.summaryLabel(persian: persian)
        : SettingsProfileInstanceText.preferenceLabel(persian: persian);
    return Padding(
      padding: const EdgeInsetsDirectional.all(
        SettingsProfileInstanceMetrics.sectionPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SettingsProfileInstanceMetrics.bioGap,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: SettingsProfileInstanceMetrics.bioLabelPadding,
            ),
            child: Text(
              label,
              style: SettingsProfileInstanceText.bioLabel(persian: persian)
                  .copyWith(color: roles.onSurfaceEmphasis),
            ),
          ),
          if (games.isEmpty)
            DecoratedBox(
              decoration: BoxDecoration(
                color: roles.surfaceContainerBase,
                borderRadius: BorderRadiusDirectional.circular(
                  SettingsProfileInstanceMetrics.gameRadius,
                ),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal:
                      SettingsProfileInstanceMetrics.preferencePaddingInline,
                  vertical:
                      SettingsProfileInstanceMetrics.preferencePaddingBlock,
                ),
                child: Row(
                  spacing: SettingsProfileInstanceMetrics.preferenceGap,
                  children: [
                    if (bookmarks)
                      AssetAppIcon(
                        AppIconId.bookmark,
                        size: SettingsProfileInstanceMetrics.preferenceIcon,
                        color: roles.onSurfaceBase,
                        decorative: true,
                      ),
                    Expanded(
                      child: Text(
                        empty,
                        style: emptyStyle.copyWith(color: roles.onSurfaceBase),
                      ),
                    ),
                    if (bookmarks)
                      AssetAppIcon(
                        AppIconId.chevronRight,
                        size: SettingsProfileInstanceMetrics.gameActionIcon,
                        color: roles.onSurfaceMuted,
                        decorative: true,
                      ),
                  ],
                ),
              ),
            ),
          for (final (index, game) in games.indexed)
            ProfileGameRow(
              elementId:
                  '$elementId.${bookmarks ? 'bookmarked' : 'installed'}-$index',
              game: game,
            ),
        ],
      ),
    );
  }
}

class ProfileGameRow extends StatelessWidget {
  const ProfileGameRow({
    super.key,
    required this.elementId,
    required this.game,
  });
  final String elementId;
  final ProfileLibraryEntry game;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final metaStyle = SettingsProfileInstanceText.gameMeta(persian: persian)
        .copyWith(color: roles.onSurfaceVariant);
    final image = game.image;
    final titleStyle = SettingsProfileInstanceText.gameTitle(persian: persian)
        .copyWith(color: roles.onSurfaceEmphasis);
    final actionStyle = SettingsProfileInstanceText.gameAction(persian: persian)
        .copyWith(color: roles.onSurfaceEmphasis);
    double measure(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    final minimumContent = [
      for (final word in game.title.split(RegExp(r'\s+')))
        measure(word, titleStyle),
      measure(game.category, metaStyle),
      if (game.size case final size?) measure(size, metaStyle),
      if (game.status case final status?)
        measure(
              status,
              SettingsProfileInstanceText.gameStatus(persian: persian),
            ) +
            SettingsProfileInstanceMetrics.gameBadgePaddingInline * 2,
    ].fold(0.0, math.max);
    final action = PressAction(
      onPressed: game.onOpen,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(
          Size(0, SettingsProfileInstanceMetrics.gameActionHeight),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsetsDirectional.symmetric(
            horizontal: SettingsProfileInstanceMetrics.gameActionPadding,
            vertical: SettingsProfileInstanceMetrics.gameActionPaddingBlock,
          ),
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: WidgetStatePropertyAll(roles.surfaceContainerHigh),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadiusDirectional.all(
              Radius.circular(SettingsProfileInstanceMetrics.gameActionRadius),
            ),
          ),
        ),
      ),
      child: Text(game.action, style: actionStyle),
    );
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.profile-game-row',
      sourceNode: '23168:224973',
      rawName: 'My Game Row',
      variants: {
        'hasStatus': (game.status != null).toString(),
        'enabled': (game.onOpen != null).toString(),
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: roles.surfaceContainerBase,
          borderRadius: BorderRadiusDirectional.circular(
            SettingsProfileInstanceMetrics.gameRadius,
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(
            SettingsProfileInstanceMetrics.gamePadding,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final actionWidth =
                  measure(game.action, actionStyle) +
                  SettingsProfileInstanceMetrics.gameActionPadding * 2;
              final availableContent =
                  constraints.maxWidth -
                  SettingsProfileInstanceMetrics.gameIcon -
                  SettingsProfileInstanceMetrics.gameGap * 2 -
                  actionWidth;
              final stackAction =
                  game.status != null && availableContent < minimumContent;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: SettingsProfileInstanceMetrics.gameGap,
                children: [
                  Row(
                    spacing: SettingsProfileInstanceMetrics.gameGap,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadiusDirectional.circular(
                          SettingsProfileInstanceMetrics.gameIconRadius,
                        ),
                        child: SizedBox.square(
                          dimension: SettingsProfileInstanceMetrics.gameIcon,
                          child: image == null
                              ? null
                              : Image(
                                  image: image,
                                  fit: BoxFit.cover,
                                  excludeFromSemantics: true,
                                  gaplessPlayback: false,
                                  errorBuilder: (_, _, _) =>
                                      const SizedBox.shrink(),
                                ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing:
                              SettingsProfileInstanceMetrics.gameContentGap,
                          children: [
                            Text(game.title, style: titleStyle),
                            Wrap(
                              spacing:
                                  SettingsProfileInstanceMetrics.gameMetaGap,
                              runSpacing:
                                  SettingsProfileInstanceMetrics.gameMetaGap,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (game.category.isNotEmpty)
                                  Text(game.category, style: metaStyle),
                                if (game.rating case final rating?)
                                  Wrap(
                                    spacing: SettingsProfileInstanceMetrics
                                        .gameMetaGap,
                                    runSpacing: SettingsProfileInstanceMetrics
                                        .gameMetaGap,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      if (game.category.isNotEmpty)
                                        Text('·', style: metaStyle),
                                      Wrap(
                                        spacing: SettingsProfileInstanceMetrics
                                            .gameRatingGap,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            rating,
                                            style:
                                                SettingsProfileInstanceText.gameRating(
                                                  persian: persian,
                                                ).copyWith(
                                                  color: roles.onSurfaceVariant,
                                                ),
                                          ),
                                          AssetAppIcon(
                                            AppIconId.star,
                                            size: SettingsProfileInstanceMetrics
                                                .gameStar,
                                            color: SettingsProfileInstanceColors
                                                .star,
                                            decorative: true,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                if (game.size case final size?)
                                  Wrap(
                                    spacing: SettingsProfileInstanceMetrics
                                        .gameMetaGap,
                                    runSpacing: SettingsProfileInstanceMetrics
                                        .gameMetaGap,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      if (game.category.isNotEmpty ||
                                          game.rating != null)
                                        Text('·', style: metaStyle),
                                      Text(size, style: metaStyle),
                                    ],
                                  ),
                              ],
                            ),
                            if (game.status case final status?)
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: SettingsProfileInstanceColors
                                      .installedContainer,
                                  borderRadius:
                                      BorderRadiusDirectional.circular(
                                        SettingsProfileInstanceMetrics
                                            .gameBadgeRadius,
                                      ),
                                ),
                                child: Padding(
                                  padding:
                                      const EdgeInsetsDirectional.symmetric(
                                        horizontal:
                                            SettingsProfileInstanceMetrics
                                                .gameBadgePaddingInline,
                                        vertical: SettingsProfileInstanceMetrics
                                            .gameBadgePaddingBlock,
                                      ),
                                  child: Text(
                                    status,
                                    style:
                                        SettingsProfileInstanceText.gameStatus(
                                          persian: persian,
                                        ).copyWith(
                                          color: SettingsProfileInstanceColors
                                              .installed,
                                        ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (game.status != null && !stackAction) action,
                    ],
                  ),
                  if (stackAction)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: action,
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
