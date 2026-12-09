import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mygame_p2e/shared/widgets/player_avatar.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/auth_entry_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';

/// One ranked player drawn by [LeaderboardPodiumPlayer] and [LeaderboardRankRow].
///
/// Callers pass display-ready rank and points text. This model only carries
/// the avatar and the name-skeleton width (D-162).
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.letter,
    required this.theme,
    required this.nameWidth,
    this.character,
  });

  final String letter;
  final int theme;

  /// Width of the gray name bar when the row has no name.
  final double nameWidth;

  /// Null shows [letter]. Otherwise an index into [playerAvatarNames].
  final int? character;
}

/// `.lbchip`: crown plate, points and the unit.
class LeaderboardPointsTag extends StatelessWidget {
  const LeaderboardPointsTag({
    super.key,
    required this.points,
    required this.unit,
    this.valueKey,
  });

  final String points;
  final String unit;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: roles.surfaceContainerBase,
        borderRadius: BorderRadius.circular(HtmlJourneyTokens.obChipRadius),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: HtmlJourneyTokens.obChipPadStart,
          end: HtmlJourneyTokens.obChipPadEnd,
          top: HtmlJourneyTokens.obChipPadV,
          bottom: HtmlJourneyTokens.obChipPadV,
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: HtmlJourneyTokens.obChipCrownGap,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: HomeRoles.totalPlate.resolve(context),
                  borderRadius: BorderRadius.circular(
                    HtmlJourneyTokens.obChipRadius,
                  ),
                ),
                child: SizedBox.square(
                  dimension: HtmlJourneyTokens.obChipIcon,
                  child: Center(
                    child: AssetAppIcon(
                      AppIconId.crown,
                      style: AppIconStyle.fill,
                      size: HtmlJourneyTokens.obChipCrown,
                      color: HomeRoles.totalArtwork.resolve(context),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: HtmlJourneyTokens.obChipGap,
              ),
              child: Text(
                points,
                key: valueKey,
                textDirection: TextDirection.ltr,
                style:
                    _LeaderboardType.semibold(
                      HtmlJourneyTokens.obChipFont,
                      HtmlJourneyTokens.obChipLine,
                    ).copyWith(
                      color: roles.onSurfaceEmphasis,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
              ),
            ),
            Text(
              unit,
              style: _LeaderboardType.regular(
                HtmlJourneyTokens.obChipFont,
                HtmlJourneyTokens.obChipLine,
                spacing: -0.04,
              ).copyWith(color: roles.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// A pair of laurel leaves tinted with [color].
class _Leaf extends StatelessWidget {
  const _Leaf({
    required this.asset,
    required this.width,
    required this.height,
    required this.color,
    this.mirror = false,
  });

  final String asset;
  final double width;
  final double height;
  final Color color;
  final bool mirror;

  @override
  Widget build(BuildContext context) {
    final leaf = SvgPicture.asset(
      asset,
      width: width,
      height: height,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      excludeFromSemantics: true,
    );
    return mirror
        // PHYSICAL: the laurel is drawn as a mirrored pair in every direction.
        ? Transform.flip(flipX: true, child: leaf)
        : leaf;
  }
}

/// `.laurel` around a podium avatar.
class _PodiumLaurel extends StatelessWidget {
  const _PodiumLaurel({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    const asset = 'assets/images/onboarding/laurel.svg';
    return SizedBox(
      width: HtmlJourneyTokens.obLaurelWidth,
      height: HtmlJourneyTokens.obLaurelLeafH,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        // PHYSICAL: the two leaves stay a mirrored pair in LTR and RTL.
        textDirection: TextDirection.ltr,
        children: [
          _Leaf(
            asset: asset,
            width: HtmlJourneyTokens.obLaurelLeafW,
            height: HtmlJourneyTokens.obLaurelLeafH,
            color: color,
          ),
          const SizedBox(width: HtmlJourneyTokens.obLaurelGap),
          _Leaf(
            asset: asset,
            width: HtmlJourneyTokens.obLaurelLeafW,
            height: HtmlJourneyTokens.obLaurelLeafH,
            color: color,
            mirror: true,
          ),
        ],
      ),
    );
  }
}

/// `rankLaurel`: the rank number between two small leaves.
class _RankLaurel extends StatelessWidget {
  const _RankLaurel({required this.rank, required this.color, this.valueKey});

  final String rank;
  final Color color;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    const asset = 'assets/images/onboarding/laurel_small.svg';
    return SizedBox(
      height: HtmlJourneyTokens.obRankLeafH,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        // PHYSICAL: the two leaves stay a mirrored pair in LTR and RTL.
        textDirection: TextDirection.ltr,
        children: [
          _Leaf(
            asset: asset,
            width: HtmlJourneyTokens.obRankLeafW,
            height: HtmlJourneyTokens.obRankLeafH,
            color: color,
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: HtmlJourneyTokens.obRankMinWidth,
            ),
            child: Text(
              rank,
              key: valueKey,
              textAlign: TextAlign.center,
              style: _LeaderboardType.medium(
                HtmlJourneyTokens.obRankFont,
                HtmlJourneyTokens.obRankFont,
              ).copyWith(color: color),
            ),
          ),
          _Leaf(
            asset: asset,
            width: HtmlJourneyTokens.obRankLeafW,
            height: HtmlJourneyTokens.obRankLeafH,
            color: color,
            mirror: true,
          ),
        ],
      ),
    );
  }
}

/// A gray skeleton bar standing in for a player's name.
class _NameSkeleton extends StatelessWidget {
  const _NameSkeleton({
    required this.width,
    required this.color,
    this.top = 0,
    this.bottom = 0,
  });

  final double width;
  final Color color;
  final double top;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(top: top, bottom: bottom),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(HtmlJourneyTokens.obSkelRadius),
        ),
        child: SizedBox(width: width, height: HtmlJourneyTokens.obSkelHeight),
      ),
    );
  }
}

/// `.pu`: one podium player (avatar with laurel and rank, name bar, points).
class LeaderboardPodiumPlayer extends StatelessWidget {
  const LeaderboardPodiumPlayer({
    super.key,
    required this.entry,
    required this.rank,
    required this.tier,
    required this.points,
    required this.unit,
    required this.hover,
    this.hoverPhase = 0,
    this.avatarKey,
    this.avatarVisible = true,
    this.avatarScale = 1,
  });

  final LeaderboardEntry entry;
  final String rank;
  final Color tier;
  final String points;
  final String unit;

  /// 0..1 wave of the endless bobbing.
  final double hover;

  /// Phase offset added to [hover], in turns (0..1).
  final double hoverPhase;
  final GlobalKey? avatarKey;
  final bool avatarVisible;
  final double avatarScale;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final playerHover = (hover + hoverPhase) % 1.0;
    // Harmonic wave: pure cosine wave is infinitely smooth (C^inf) with zero
    // velocity at both top and bottom extremes, eliminating turnaround stutter.
    final wave = (1 - math.cos(playerHover * 2 * math.pi)) / 2;
    // OVERRIDE(O-002): Increased hover amplitude from 6px to 12px for smooth visibility.
    final lift = Offset(0, -HtmlJourneyTokens.obPuHover * 2.0 * wave);
    return SizedBox(
      width: HtmlJourneyTokens.obPuWidth,
      child: Transform.translate(
        offset: lift,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: HtmlJourneyTokens.avatarExtentMedium,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: HtmlJourneyTokens.obLaurelTop,
                    child: _PodiumLaurel(color: tier),
                  ),
                  Transform.scale(
                    scale: avatarScale,
                    child: Opacity(
                      opacity: avatarVisible ? 1 : 0,
                      child: SizedBox(
                        key: avatarKey,
                        child: PlayerAvatar(
                          letter: entry.letter,
                          theme: entry.theme,
                          character: entry.character,
                          size: PlayerAvatarSize.medium,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -HtmlJourneyTokens.obRankBadgeOutset,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: tier,
                        borderRadius: BorderRadius.circular(
                          HtmlJourneyTokens.obChipRadius,
                        ),
                      ),
                      child: SizedBox.square(
                        dimension: HtmlJourneyTokens.climbBadgeExtent,
                        child: Center(
                          child: Text(
                            rank,
                            style: _LeaderboardType.semibold(
                              HtmlJourneyTokens.obRankBadgeFont,
                              HtmlJourneyTokens.obRankBadgeFont,
                            ).copyWith(color: roles.onSurfaceEmphasis),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: HtmlJourneyTokens.obPuGap),
            _NameSkeleton(
              width: entry.nameWidth,
              color: HtmlJourneyTokens.obSkeletonDark,
              top: HtmlJourneyTokens.obSkelTop,
              bottom: HtmlJourneyTokens.obSkelBottom,
            ),
            const SizedBox(height: HtmlJourneyTokens.obPuGap),
            LeaderboardPointsTag(points: points, unit: unit),
          ],
        ),
      ),
    );
  }
}

/// `.lb-row`: rank laurel, avatar, name (or skeleton) and points.
class LeaderboardRankRow extends StatelessWidget {
  const LeaderboardRankRow({
    super.key,
    required this.rank,
    required this.rankColor,
    required this.entry,
    required this.points,
    required this.unit,
    this.name,
    this.avatarVisible = true,
    this.avatarKey,
    this.border,
    this.shadows = const [],
    this.rankKey,
    this.pointsKey,
  });

  final String rank;
  final Color rankColor;
  final LeaderboardEntry entry;
  final String points;
  final String unit;

  /// Null draws the skeleton bar.
  final String? name;
  final bool avatarVisible;
  final GlobalKey? avatarKey;
  final Color? border;
  final List<BoxShadow> shadows;
  final Key? rankKey;
  final Key? pointsKey;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final shown = name;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: roles.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(HtmlJourneyTokens.obBoardRadius),
        border: border == null
            ? null
            : Border.all(
                color: border!,
                width: HtmlJourneyTokens.obBoardBorder,
              ),
        boxShadow: shadows,
      ),
      child: SizedBox(
        height: HtmlJourneyTokens.climbRowExtent,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: HtmlJourneyTokens.obBoardPadH,
          ),
          child: Row(
            children: [
              _RankLaurel(rank: rank, color: rankColor, valueKey: rankKey),
              const SizedBox(width: HtmlJourneyTokens.obBoardGap),
              Opacity(
                opacity: avatarVisible ? 1 : 0,
                child: SizedBox(
                  key: avatarKey,
                  child: PlayerAvatar(
                    letter: entry.letter,
                    theme: entry.theme,
                    character: entry.character,
                    size: PlayerAvatarSize.compact,
                  ),
                ),
              ),
              const SizedBox(width: HtmlJourneyTokens.obBoardGap),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: shown == null
                      ? _NameSkeleton(
                          width:
                              entry.nameWidth +
                              HtmlJourneyTokens.obSkelRowExtra,
                          color: HtmlJourneyTokens.obSkeletonLight,
                        )
                      : Text(
                          shown,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _LeaderboardType.semibold(
                            HtmlJourneyTokens.obNameFont,
                            HtmlJourneyTokens.obNameLine,
                          ).copyWith(color: roles.onSurfaceEmphasis),
                        ),
                ),
              ),
              const SizedBox(width: HtmlJourneyTokens.obBoardGap),
              LeaderboardPointsTag(
                points: points,
                unit: unit,
                valueKey: pointsKey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Outfit text for the leaderboard pieces. Sizes come from HTML tokens; the
/// family and weights come from the Figma named styles (Auth set).
abstract final class _LeaderboardType {
  static TextStyle get _semibold =>
      AuthTextTokens.byName['English/Baseline/Label-Medium']!;
  static TextStyle get _medium =>
      AuthTextTokens.byName['English/Variant/Button-Medium']!;
  static TextStyle get _regular =>
      AuthTextTokens.byName['English/Muted/Label-Medium']!;

  static TextStyle semibold(double size, double line, {double spacing = 0}) =>
      _semibold.copyWith(
        fontSize: size,
        height: line / size,
        letterSpacing: spacing * size,
      );

  static TextStyle medium(double size, double line, {double spacing = 0}) =>
      _medium.copyWith(
        fontSize: size,
        height: line / size,
        letterSpacing: spacing * size,
      );

  static TextStyle regular(double size, double line, {double spacing = 0}) =>
      _regular.copyWith(
        fontSize: size,
        height: line / size,
        letterSpacing: spacing * size,
      );
}
