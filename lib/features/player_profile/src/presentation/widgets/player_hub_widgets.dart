import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../../shared/widgets/game_info_row.dart';
import 'account_chrome.dart';

import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/player_profile.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Prepared presentation input. The widget layer does not import a domain model.
enum PlayerHubBadgeArt { summary, medal, arc }

enum PlayerHubBadgeRarity { neutral, uncommon, rare }

class PlayerHubArtwork extends StatelessWidget {
  const PlayerHubArtwork({
    super.key,
    required this.image,
    required this.size,
    required this.radius,
  });

  final Uri image;
  final double size, radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadiusDirectional.circular(radius),
    child: Image.network(
      image.toString(),
      width: size,
      height: size,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => SizedBox.square(dimension: size),
    ),
  );
}

class PlayerHubReviewLink extends StatelessWidget {
  const PlayerHubReviewLink({
    super.key,
    required this.elementId,
    required this.label,
    required this.onPressed,
    this.inline = false,
  });

  final String elementId, label;
  final VoidCallback? onPressed;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final ink = PlayerProfilePaints.reviewLink.resolve(context);
    return AccountControlIdentity(
      elementId: elementId,
      kind: 'review-link',
      child: Semantics(
        link: inline,
        child: PressAction(
          onPressed: onPressed,
          style: ButtonStyle(
            padding: WidgetStatePropertyAll(
              inline
                  ? EdgeInsets.zero
                  : const EdgeInsetsDirectional.symmetric(
                      horizontal: PlayerProfileMetrics.smallGap,
                    ),
            ),
            minimumSize: WidgetStatePropertyAll(
              inline
                  ? Size.zero
                  : const Size(0, PlayerProfileMetrics.starTarget),
            ),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            label,
            style: PlayerProfileText.reviewLink.copyWith(
              color: ink,
              decoration: inline ? TextDecoration.underline : null,
              decorationColor: ink,
            ),
          ),
        ),
      ),
    );
  }
}

final class PlayerHubTileData {
  const PlayerHubTileData({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.caption,
    required this.value,
    required this.progress,
    this.icon,
    this.cover,
    this.nextLabel = '',
    this.nextValue = '',
    this.progressLabel = '',
    this.actionCaption = '',
    this.badge = PlayerHubBadgeArt.medal,
    this.rarity = PlayerHubBadgeRarity.neutral,
    this.rank = 0,
    this.screenshots = const [],
  });
  final String id, title, subtitle, caption, value, nextLabel, nextValue;
  final String progressLabel, actionCaption;
  final double progress;
  final Uri? icon, cover;
  final PlayerHubBadgeArt badge;
  final PlayerHubBadgeRarity rarity;
  final int rank;
  final List<Uri> screenshots;
}

class PlayerHubGallery extends StatelessWidget {
  const PlayerHubGallery({super.key, required this.images});
  final List<Uri> images;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: PlayerProfileMetrics.galleryHeight,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: images.length,
      separatorBuilder: (_, _) =>
          const SizedBox(width: PlayerProfileMetrics.columnGap),
      itemBuilder: (_, index) => ClipRRect(
        borderRadius: BorderRadiusDirectional.circular(
          PlayerProfileMetrics.inset,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: PlayerProfileMetrics.galleryHeight,
          ),
          child: Image.network(
            images[index].toString(),
            height: PlayerProfileMetrics.galleryHeight,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.square(
              dimension: PlayerProfileMetrics.galleryHeight,
            ),
          ),
        ),
      ),
    ),
  );
}

class PlayerHubReviewMark extends StatelessWidget {
  const PlayerHubReviewMark({super.key});
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: PlayerProfileMetrics.statGlyph,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: PlayerProfilePaints.reviewSuccess.resolve(context),
      ),
      child: Center(
        child: AssetAppIcon(
          AppIconId.check,
          size: PlayerProfileMetrics.reviewGlyph,
          color: PlayerProfilePaints.badgeInk.resolve(context),
          decorative: true,
        ),
      ),
    ),
  );
}

class PlayerHubTapSurface extends StatelessWidget {
  const PlayerHubTapSurface({super.key, required this.child, this.onPressed});
  final Widget child;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => PressAction(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      padding: EdgeInsets.zero,
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: child,
  );
}

enum PlayerHubBoxAppearance { standard, stats, achievement, game }

enum PlayerHubStatKind { level, coins }

class PlayerHubStatArtwork extends StatelessWidget {
  const PlayerHubStatArtwork({super.key, required this.kind});
  final PlayerHubStatKind kind;
  @override
  Widget build(BuildContext context) {
    final coins = kind == PlayerHubStatKind.coins;
    return SizedBox.square(
      dimension: PlayerProfileMetrics.levelArt,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: coins ? PlayerProfilePaints.coinPlate.resolve(context) : null,
          gradient: coins
              ? null
              : RadialGradient(
                  center: const AlignmentDirectional(
                    PlayerProfileMetrics.summaryCenterX,
                    PlayerProfileMetrics.summaryCenterY,
                  ),
                  radius: PlayerProfileMetrics.summaryRadius,
                  colors: [
                    PlayerProfilePaints.statStart.resolve(context),
                    PlayerProfilePaints.statEnd.resolve(context),
                  ],
                ),
        ),
        child: Center(
          child: AssetAppIcon(
            coins ? AppIconId.pokerChip : AppIconId.star,
            style: AppIconStyle.fill,
            size: coins
                ? PlayerProfileMetrics.compactCoinGlyph
                : PlayerProfileMetrics.statGlyph,
            color: coins
                ? PlayerProfilePaints.coinInk.resolve(context)
                : PlayerProfilePaints.statStar.resolve(context),
            decorative: true,
          ),
        ),
      ),
    );
  }
}

/// HTML44px radio target with36px artwork and a200ms selection scale.
class PlayerHubRatingStar extends StatelessWidget {
  const PlayerHubRatingStar({
    super.key,
    required this.label,
    required this.selected,
    required this.checked,
    this.onPressed,
  });
  final String label;
  final bool selected, checked;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    checked: checked,
    inMutuallyExclusiveGroup: true,
    child: PressAction(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: SizedBox.square(
        dimension: PlayerProfileMetrics.starTarget,
        child: Center(
          child: AnimatedScale(
            scale: selected ? PlayerProfileMetrics.starSelectedScale : 1,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : PlayerProfileMotion.starChange,
            curve: ShopMotion.spring,
            child: AssetAppIcon(
              AppIconId.star,
              style: selected ? AppIconStyle.fill : AppIconStyle.outline,
              size: PlayerProfileMetrics.starGlyph,
              color: selected
                  ? PlayerProfilePaints.star.resolve(context)
                  : SkinTheme.of(context)
                        .valuesFor(Theme.of(context).brightness)
                        .color('On Surface/Base'),
              decorative: true,
            ),
          ),
        ),
      ),
    ),
  );
}

class PlayerHubProgress extends StatelessWidget {
  const PlayerHubProgress({super.key, required this.value, this.quest = false});
  final double value;
  final bool quest;
  @override
  Widget build(BuildContext context) {
    final height = quest
        ? PlayerProfileMetrics.questBarHeight
        : PlayerProfileMetrics.barHeight;
    final radius = BorderRadiusDirectional.circular(height / 2);
    final white = PlayerProfilePaints.badgeInk.resolve(context);
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          color: quest
              ? white.withValues(alpha: PlayerProfileMetrics.questBarAlpha)
              : SkinTheme.of(context)
                    .valuesFor(Theme.of(context).brightness)
                    .color('Surface Container/High'),
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: value.clamp(0, 1),
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                color: quest
                    ? null
                    : PlayerProfilePaints.level.resolve(context),
                gradient: quest
                    ? LinearGradient(
                        begin: AlignmentDirectional.centerStart,
                        end: AlignmentDirectional.centerEnd,
                        colors: [
                          PlayerProfilePaints.questStart.resolve(context),
                          PlayerProfilePaints.questMiddle.resolve(context),
                          PlayerProfilePaints.questEnd.resolve(context),
                        ],
                        stops: const [
                          0,
                          PlayerProfileMetrics.questGradientMidpoint,
                          1,
                        ],
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PlayerHubBox extends StatelessWidget {
  const PlayerHubBox({
    super.key,
    required this.child,
    this.appearance = PlayerHubBoxAppearance.standard,
  });
  final Widget child;
  final PlayerHubBoxAppearance appearance;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: SkinTheme.of(context)
          .valuesFor(Theme.of(context).brightness)
          .color('Surface Container/Base'),
      borderRadius: BorderRadiusDirectional.circular(
        appearance == PlayerHubBoxAppearance.standard
            ? PlayerProfileMetrics.cardRadius
            : PlayerProfileMetrics.tileRadius,
      ),
    ),
    child: Padding(
      padding: appearance == PlayerHubBoxAppearance.game
          ? const EdgeInsetsDirectional.symmetric(
              horizontal: PlayerProfileMetrics.columnGap,
              vertical: PlayerProfileMetrics.inset,
            )
          : appearance == PlayerHubBoxAppearance.achievement
          ? const EdgeInsetsDirectional.symmetric(
              horizontal: PlayerProfileMetrics.gap,
              vertical: PlayerProfileMetrics.inset,
            )
          : EdgeInsetsDirectional.all(
              appearance == PlayerHubBoxAppearance.stats
                  ? PlayerProfileMetrics.statsPadding
                  : PlayerProfileMetrics.cardPadding,
            ),
      child: DefaultTextStyle(
        style: ShopText.body.copyWith(
          color: SkinTheme.of(context)
              .valuesFor(Theme.of(context).brightness)
              .color('On Surface/Emphasis'),
        ),
        child: child,
      ),
    ),
  );
}

class PlayerHubGame extends StatelessWidget {
  const PlayerHubGame({
    super.key,
    required this.item,
    required this.actionLabel,
    this.onOpen,
    this.onPlay,
  });
  final PlayerHubTileData item;
  final String actionLabel;
  final VoidCallback? onOpen, onPlay;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return ClipRRect(
      borderRadius: BorderRadiusDirectional.circular(
        PlayerProfileMetrics.inset,
      ),
      child: ColoredBox(
        color: roles.color('Surface Container/Base'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (item.cover != null)
              PressAction(
                onPressed: onOpen,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: SizedBox(
                  height: PlayerProfileMetrics.coverHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        item.cover.toString(),
                        fit: BoxFit.cover,
                        alignment: const AlignmentDirectional(
                          0,
                          PlayerProfileMetrics.recentArtworkY,
                        ),
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                      Align(
                        alignment: AlignmentDirectional.topEnd,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.all(
                            PlayerProfileMetrics.smallGap,
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: HomePaints.overlayScrim.resolve(context),
                              borderRadius: BorderRadiusDirectional.circular(
                                PlayerProfileMetrics.actionRadius,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: PlayerProfileMetrics.smallGap,
                                vertical: PlayerProfileMetrics.badgeVertical,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: PlayerProfileMetrics.badgeVertical,
                                children: [
                                  AssetAppIcon(
                                    AppIconId.timer,
                                    style: AppIconStyle.outline,
                                    size: PlayerProfileMetrics.questBadgeGlyph,
                                    color: PlayerProfilePaints.badgeInk.resolve(
                                      context,
                                    ),
                                  ),
                                  Text(
                                    item.caption,
                                    style: PlayerProfileText.badge.copyWith(
                                      color: PlayerProfilePaints.badgeInk
                                          .resolve(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Align(
                        alignment: AlignmentDirectional.bottomCenter,
                        child: ColoredBox(
                          color: HomePaints.overlayScrim.resolve(context),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.all(
                              PlayerProfileMetrics.statsPadding,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                DefaultTextStyle(
                                  style: PlayerProfileText.badge.copyWith(
                                    color: PlayerProfilePaints.badgeInk.resolve(
                                      context,
                                    ),
                                  ),
                                  child: Wrap(
                                    spacing: PlayerProfileMetrics.questLabelGap,
                                    alignment: WrapAlignment.spaceBetween,
                                    children: [
                                      if (item.progressLabel.isNotEmpty)
                                        Text(item.progressLabel),
                                      Text(item.value),
                                    ],
                                  ),
                                ),
                                const SizedBox(
                                  height: PlayerProfileMetrics.smallGap,
                                ),
                                PlayerHubProgress(
                                  value: item.progress,
                                  quest: true,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (item.icon != null)
              GameInfoRow(
                elementId: 'profile.game:${item.id}.info',
                layout: GameInfoLayout.card,
                icon: NetworkImage(item.icon.toString()),
                name: item.title,
                creator: item.subtitle,
                caption: item.actionCaption.isNotEmpty
                    ? item.actionCaption
                    : (item.cover == null && item.caption.isNotEmpty
                          ? item.caption
                          : null),
                actionLabel: actionLabel,
                actionContent: AppButton(
                  elementId: 'profile.game:${item.id}.info.action',
                  label: actionLabel,
                  size: AppButtonSize.small,
                  backgroundColor: roles.color('Surface/Base'),
                  foregroundColor: roles.color('On Surface/Emphasis'),
                  onPressed: onPlay,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class PlayerHubPlaytime extends StatelessWidget {
  const PlayerHubPlaytime({super.key, required this.item, this.onPressed});
  final PlayerHubTileData item;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => PressAction(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      padding: EdgeInsets.zero,
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: PlayerHubBox(
      child: Row(
        children: [
          SizedBox(
            width: PlayerProfileMetrics.levelWidth,
            child: Column(
              children: [
                SvgPicture.asset(
                  'assets/images/profile/wing_${item.rank}.svg',
                  width: PlayerProfileMetrics.levelArt,
                  height: PlayerProfileMetrics.levelArt,
                  colorFilter: ColorFilter.mode(
                    PlayerProfilePaints.level.resolve(context),
                    BlendMode.srcIn,
                  ),
                  excludeFromSemantics: true,
                ),
                Text(
                  item.value,
                  style: PlayerProfileText.amount.copyWith(
                    color: PlayerProfilePaints.level.resolve(context),
                  ),
                ),
                Text(
                  item.caption,
                  style: ShopText.body.copyWith(
                    color: PlayerProfilePaints.level.resolve(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: PlayerProfileMetrics.inset),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(item.title, style: PlayerProfileText.heading),
                Text(item.subtitle, style: _supporting(context)),
                const SizedBox(height: PlayerProfileMetrics.smallGap),
                PlayerHubProgress(value: item.progress),
                if (item.nextLabel.isNotEmpty) ...[
                  const SizedBox(height: PlayerProfileMetrics.achievementGap),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Text(item.nextLabel, style: _supporting(context)),
                      Text(item.nextValue, style: _supporting(context)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );

  TextStyle _supporting(BuildContext context) =>
      PlayerProfileText.caption.copyWith(
        color: SkinTheme.of(context)
            .valuesFor(Theme.of(context).brightness)
            .color('On Surface/Base'),
      );
}
