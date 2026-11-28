import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mygame_p2e/shared/widgets/cover_image.dart';
import 'package:p2e_design_system/design_system.dart';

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

    return SizedBox(
      height: HtmlJourneyTokens.obRankLeafH,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        children: [
          leaf(mirror: false),
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: HtmlJourneyTokens.obRankMinWidth,
            ),
            child: Text(
              rank,
              textAlign: TextAlign.center,
              style: GameDetailsText.labelSmall.copyWith(color: color),
            ),
          ),
          leaf(mirror: true),
        ],
      ),
    );
  }
}

/// Reusable inner layout for small identity rows owned by Games.
class GamesItemText extends StatelessWidget {
  const GamesItemText({
    super.key,
    required this.title,
    this.detail,
    this.mark,
    this.markText,
    this.titleStyle,
    this.detailStyle,
  });

  final String title;
  final String? detail;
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
      if (detail case final String text)
        Text(
          text,
          style: (detailStyle ?? GamesComponentText.rowBody).copyWith(
            color: GameDetailsRoles.body.resolve(context),
          ),
        ),
    ],
  );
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
