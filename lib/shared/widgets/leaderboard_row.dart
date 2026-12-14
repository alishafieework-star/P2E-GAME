import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mygame_p2e/shared/tokens/leaderboard_row_tokens.dart';
import 'package:mygame_p2e/shared/widgets/player_avatar.dart';
import 'package:mygame_p2e/shared/widgets/price_tag.dart';
import 'package:p2e_design_system/design_system.dart';

export 'package:mygame_p2e/shared/tokens/leaderboard_row_tokens.dart'
    show LeaderboardRowState;

/// Master Leaderboard Row (`20247:143755`): rank laurel, avatar, name (or the
/// loading skeleton) and a points Price Tag.
///
/// Presentational (L2): rank, name, points and unit arrive display-ready
/// (D-049). Additive: `LeaderboardRankRow` keeps its HTML appearance for
/// onboarding (D-135) and the games ranking rows migrate separately.
class LeaderboardRow extends StatelessWidget {
  const LeaderboardRow({
    super.key,
    required this.elementId,
    required this.rank,
    required this.avatarLetter,
    required this.points,
    required this.pointsUnit,
    this.name,
    this.avatarTheme = 0,
    this.runtimeLocator,
  }) : assert(rank != '' && points != '' && pointsUnit != '');

  final String elementId, rank, avatarLetter, points, pointsUnit;

  /// Null draws the Skeleton state.
  final String? name;
  final int avatarTheme;
  final UiRuntimeLocator? runtimeLocator;

  static const _laurel = 'assets/images/onboarding/laurel_small.svg';

  @override
  Widget build(BuildContext context) {
    final persian = AppLocaleProfile.of(context).usesArabicScript;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final family = BundledTypography.family(persian: persian);
    final skeleton = name == null;
    final base = roles.color('On Surface/Base');
    Widget branch({required bool mirror}) {
      final svg = SvgPicture.asset(
        _laurel,
        width: LeaderboardRowTokens.branchWidth,
        height: LeaderboardRowTokens.rankHeight,
        colorFilter: ColorFilter.mode(base, BlendMode.srcIn),
        excludeFromSemantics: true,
      );
      // PHYSICAL: the laurel is a mirrored pair in every direction.
      return mirror ? Transform.flip(flipX: true, child: svg) : svg;
    }

    final rankCell = SizedBox(
      width: LeaderboardRowTokens.rankWidth,
      height: LeaderboardRowTokens.rankHeight,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          PositionedDirectional(
            start: -LeaderboardRowTokens.branchOverhang,
            child: branch(mirror: false),
          ),
          PositionedDirectional(
            end: -LeaderboardRowTokens.branchOverhang,
            child: branch(mirror: true),
          ),
          SizedBox(
            width: LeaderboardRowTokens.rankLabelWidth,
            child: Text(
              rank,
              key: const ValueKey('leaderboard-rank'),
              textAlign: TextAlign.center,
              maxLines: 1,
              // D-448: Master sets two-digit ranks in the same 18px label on one
              // line; wrapping here cut "26" to "2".
              softWrap: false,
              overflow: TextOverflow.visible,
              textDirection: TextDirection.ltr,
              style: BundledTypography.resolve(
                TextStyle(
                  fontFamily: family,
                  fontFamilyFallback: BundledTypography.fallbackFor(
                    persian: persian,
                  ),
                  fontSize: LeaderboardRowTokens.rankFont(persian: persian),
                  fontWeight: FontWeight.w500,
                  height:
                      LeaderboardRowTokens.rankLine /
                      LeaderboardRowTokens.rankFont(persian: persian),
                  color: base,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    final nameWidget = skeleton
        ? Align(
            alignment: AlignmentDirectional.centerStart,
            child: DecoratedBox(
              key: const ValueKey('leaderboard-skeleton'),
              decoration: BoxDecoration(
                color: roles.color('Surface Container/Highest'),
                borderRadius: const BorderRadius.all(
                  Radius.circular(LeaderboardRowTokens.skeletonRadius),
                ),
              ),
              child: const SizedBox(
                width: LeaderboardRowTokens.skeletonWidth,
                height: LeaderboardRowTokens.skeletonHeight,
              ),
            ),
          )
        : Text(
            name!,
            key: const ValueKey('leaderboard-name'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: BundledTypography.resolve(
              TextStyle(
                fontFamily: family,
                fontFamilyFallback: BundledTypography.fallbackFor(
                  persian: persian,
                ),
                fontSize: LeaderboardRowTokens.nameSize,
                fontWeight: FontWeight.w600,
                height:
                    LeaderboardRowTokens.nameLine(persian: persian) /
                    LeaderboardRowTokens.nameSize,
                letterSpacing: LeaderboardRowTokens.nameTracking(
                  persian: persian,
                ),
                color: roles.color('On Surface/Emphasis'),
                decoration: TextDecoration.none,
              ),
            ),
          );

    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'leaderboard.row',
      structureRef: 'leaderboard.row',
      fileKey: DesignSource.masterFileKey,
      variantId: switch ((skeleton, persian)) {
        (false, false) => '19864:42716',
        (true, false) => '20247:143742',
        (false, true) => '21058:2',
        (true, true) => '21058:15',
      },
      componentSetId: '20247:143755',
      rawSetName: 'Leaderboard Row',
      rawVariantName:
          'State=${skeleton ? 'Skeleton' : 'Default'}, Language=${persian ? 'FA' : 'EN'}',
      variants: {'state': skeleton ? 'skeleton' : 'default'},
      resolved: const {},
      declared: const {},
      child: Semantics(
        container: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: roles.color('Surface Container/High'),
            borderRadius: const BorderRadius.all(
              Radius.circular(LeaderboardRowTokens.radius),
            ),
          ),
          child: SizedBox(
            height: LeaderboardRowTokens.height,
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: LeaderboardRowTokens.padding,
              ),
              child: Row(
                spacing: LeaderboardRowTokens.gap,
                children: [
                  rankCell,
                  PlayerAvatar(
                    letter: avatarLetter,
                    theme: avatarTheme,
                    size: PlayerAvatarSize.compact,
                  ),
                  Expanded(child: nameWidget),
                  PriceTag(
                    elementId: '$elementId.points',
                    amount: points,
                    unit: pointsUnit,
                    size: PriceTagSize.small,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
