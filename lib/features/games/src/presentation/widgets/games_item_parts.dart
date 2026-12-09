import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:mygame_p2e/shared/widgets/cover_image.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';

/// Chart place mark. Leaves stay a physical mirrored pair (same as leaderboard).
class ChartRankMark extends StatelessWidget {
  const ChartRankMark({super.key, required this.rank});

  final String rank;

  @override
  Widget build(BuildContext context) {
    final place = int.tryParse(rank);
    final color = switch (place) {
      1 => HtmlJourneyTokens.gold,
      2 => HtmlJourneyTokens.silver,
      3 => HtmlJourneyTokens.bronze,
      _ => GameDetailsRoles.body.resolve(context),
    };
    const asset = 'assets/images/onboarding/laurel_small.svg';
    Widget leaf({required bool mirror}) {
      final picture = SvgPicture.asset(
        asset,
        width: HtmlJourneyTokens.obRankLeafW,
        height: HtmlJourneyTokens.obRankLeafH,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        excludeFromSemantics: true,
      );
      return mirror
          // PHYSICAL: the laurel is a mirrored pair in every direction.
          ? Transform.flip(flipX: true, child: picture)
          : picture;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      // PHYSICAL: the laurel wraps the number in the same order in RTL.
      textDirection: TextDirection.ltr,
      children: [
        leaf(mirror: false),
        Padding(
          padding: const EdgeInsetsDirectional.only(
            bottom: GamesComponentMetrics.introGap,
          ),
          child: Text(
            rank,
            textAlign: TextAlign.center,
            style: GamesComponentText.rowTitle.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        leaf(mirror: true),
      ],
    );
  }
}

/// Reusable inner layout for small identity rows owned by Games.
class GamesItemText extends StatelessWidget {
  const GamesItemText({
    super.key,
    required this.title,
    this.detail,
    this.detailContent,
    this.mark,
    this.markText,
    this.titleStyle,
    this.detailStyle,
  });

  final String title;
  final String? detail;
  final Widget? detailContent;
  final AppIcon? mark;
  final String? markText;
  final TextStyle? titleStyle, detailStyle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        children: [
          Flexible(
            child: Text(
              title,
              style: (titleStyle ?? GamesComponentText.rowTitle).copyWith(
                color: GameDetailsRoles.emphasis.resolve(context),
              ),
            ),
          ),
          if (markText case final String mark) ...[
            const SizedBox(width: GameDetailsTokens.creatorGap),
            Text(
              mark,
              style: (titleStyle ?? GamesComponentText.rowTitle).copyWith(
                color: GameDetailsRoles.emphasis.resolve(context),
              ),
            ),
          ] else if (mark != null) ...[
            const SizedBox(width: GameDetailsTokens.creatorGap),
            ExcludeSemantics(child: mark!),
          ],
        ],
      ),
      if (detailContent != null)
        detailContent!
      else if (detail case final String text)
        Text(
          text,
          style: (detailStyle ?? GamesComponentText.rowBody).copyWith(
            color: GameDetailsRoles.body.resolve(context),
          ),
        ),
    ],
  );
}

/// Master meta line sizes: Top Chart Row (medium, 14) and Studio Game Row
/// (small, 12). The rating star keeps its source yellow paint.
enum GamesRatingMetadataSize { medium, small }

class GamesRatingMetadata extends StatelessWidget {
  const GamesRatingMetadata({
    super.key,
    required this.category,
    required this.rating,
    this.accessLabel,
    this.size = GamesRatingMetadataSize.medium,
  });

  final String category, rating;
  final String? accessLabel;
  final GamesRatingMetadataSize size;

  @override
  Widget build(BuildContext context) {
    final small = size == GamesRatingMetadataSize.small;
    final color = small
        ? GameDetailsRoles.variant.resolve(context)
        : GameDetailsRoles.body.resolve(context);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$category · $rating '),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: AssetAppIcon(
              AppIconId.star,
              style: AppIconStyle.fill,
              size: small
                  ? GamesComponentMetrics.metaStarSmall
                  : GamesComponentMetrics.metaStarMedium,
              color: GameDetailsPaints.star.resolve(context),
              decorative: true,
            ),
          ),
          if (accessLabel case final String access)
            TextSpan(text: ' · $access'),
        ],
      ),
      style:
          (small ? GamesComponentText.studioMeta : GamesComponentText.rowBody)
              .copyWith(color: color),
    );
  }
}

class GamesItemImage extends StatelessWidget {
  const GamesItemImage({
    super.key,
    required this.image,
    required this.extent,
    this.radius = GameDetailsTokens.studioLogoRadius,
    this.fit = BoxFit.cover,
  });

  final ImageProvider image;
  final double extent;
  final double radius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadiusDirectional.all(Radius.circular(radius)),
    child: Image(
      image: resizedCover(context, image, extent),
      width: extent,
      height: extent,
      fit: fit,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => SizedBox.square(dimension: extent),
    ),
  );
}

/// A whole-item action for cards and rows that contain no other action.
class GamesItemAction extends StatelessWidget {
  const GamesItemAction({
    super.key,
    required this.onPressed,
    required this.child,
  });

  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) => onPressed == null
      ? child
      : PressAction(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            minimumSize: const Size.square(GameDetailsTokens.studioLogo),
            padding: EdgeInsetsDirectional.zero,
            alignment: AlignmentDirectional.centerStart,
          ),
          child: child,
        );
}
