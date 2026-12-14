import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/cover_image.dart';

import 'home_story_tile.dart';

import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';

/// Vertical shade measured from the Story and Reel frames.
class HomeViewerShade extends StatelessWidget {
  const HomeViewerShade.top({
    super.key,
    required this.height,
    required this.opacity,
  }) : mid = null,
       midOpacity = null,
       endOpacity = 0;

  const HomeViewerShade.bottom({
    super.key,
    required this.height,
    required this.endOpacity,
    this.mid,
    this.midOpacity,
  }) : opacity = 0;

  final double height;
  final double opacity;
  final double endOpacity;
  final double? mid;
  final double? midOpacity;

  @override
  Widget build(BuildContext context) {
    final black = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness)
        .color('Alpha/Black');
    final midStop = mid;
    final midAlpha = midOpacity;
    final colors = <Color>[
      black.withValues(alpha: opacity),
      black.withValues(alpha: endOpacity),
    ];
    final stops = <double>[0, 1];
    if (midStop != null && midAlpha != null) {
      colors.insert(1, black.withValues(alpha: midAlpha));
      stops.insert(1, midStop);
    }
    return IgnorePointer(
      child: Align(
        alignment: endOpacity == 0
            ? AlignmentDirectional.topCenter
            : AlignmentDirectional.bottomCenter,
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: colors,
                stops: stops,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeViewerProgress extends StatelessWidget {
  const HomeViewerProgress({
    super.key,
    required this.segments,
    this.played = 1,
    this.current = 0,
  }) : assert(segments >= 1);

  /// Segment count. Segments up to [current] are filled.
  final int segments;
  final int current;

  /// Fraction of a single track, used by the Reel bar.
  final double played;

  @override
  Widget build(BuildContext context) {
    final white = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness)
        .color('Alpha/White');
    final idle = white.withValues(alpha: HomeTokens.viewerProgressIdleOpacity);
    if (segments == 1 && played < 1) {
      return _Track(filled: white, idle: idle, played: played);
    }
    return Row(
      children: [
        for (var index = 0; index < segments; index++) ...[
          if (index > 0)
            const SizedBox(width: HomeTokens.viewerStoryProgressGap),
          Expanded(
            child: _Track(
              filled: white,
              idle: idle,
              played: index <= current ? 1 : 0,
            ),
          ),
        ],
      ],
    );
  }
}

class _Track extends StatelessWidget {
  const _Track({
    required this.filled,
    required this.idle,
    required this.played,
  });

  final Color filled;
  final Color idle;
  final double played;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: HomeTokens.viewerProgressHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: idle,
          borderRadius: const BorderRadius.all(
            Radius.circular(HomeTokens.viewerProgressRadius),
          ),
        ),
        child: FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: played.clamp(0, 1),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: filled,
              borderRadius: const BorderRadius.all(
                Radius.circular(HomeTokens.viewerProgressRadius),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeStoryProgress extends StatelessWidget {
  const HomeStoryProgress({
    super.key,
    required this.segments,
    this.current = 0,
  });

  final int segments, current;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: HomeTokens.viewerStoryProgressInset,
      ),
      child: HomeViewerProgress(
        key: const ValueKey('home.story.progress'),
        segments: segments,
        current: current,
      ),
    );
  }
}

class HomeStoryHeader extends StatelessWidget {
  const HomeStoryHeader({
    super.key,
    required this.name,
    required this.meta,
    required this.artwork,
    required this.shareLabel,
    required this.closeLabel,
    required this.onClose,
  });

  final String name;
  final String meta;
  final ImageProvider artwork;
  final String shareLabel;
  final String closeLabel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final ink = roles.color('On Surface/Emphasis');
    final muted = roles.color('On Surface/Base');
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: HomeTokens.v2PageInset,
      ),
      child: Row(
        children: [
          _Avatar(artwork: artwork, label: name),
          const SizedBox(width: HomeTokens.viewerContentGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: HomeText.creator.copyWith(color: ink)),
                Text(
                  meta,
                  style: HomeText.mutedBodySmall.copyWith(color: muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: HomeTokens.viewerContentGap),
          AssetAppIcon(
            AppIconId.share,
            style: AppIconStyle.fill,
            size: HomeTokens.viewerStoryShareIcon,
            color: ink,
            semanticLabel: shareLabel,
          ),
          const SizedBox(width: HomeTokens.viewerContentGap),
          PressAction(
            onPressed: onClose,
            style: homeTightPress,
            child: Semantics(
              button: true,
              label: closeLabel,
              child: AssetAppIcon(
                AppIconId.close,
                style: AppIconStyle.fill,
                size: HomeTokens.viewerStoryCloseIcon,
                color: ink,
                decorative: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.artwork, required this.label});

  final ImageProvider artwork;
  final String label;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Container(
      width: HomeTokens.viewerStoryAvatarRing,
      height: HomeTokens.viewerStoryAvatarRing,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            roles.color('Action/Accent'),
            HomePaints.storyRingMid,
            roles.color('Rose/500'),
          ],
          stops: const [
            HomeTokens.viewerStoryRingStopStart,
            HomeTokens.viewerStoryRingStopMid,
            HomeTokens.viewerStoryRingStopEnd,
          ],
        ),
      ),
      child: ClipOval(
        child: Image(
          image: resizedCover(context, artwork, HomeTokens.viewerStoryAvatar),
          width: HomeTokens.viewerStoryAvatar,
          height: HomeTokens.viewerStoryAvatar,
          fit: BoxFit.cover,
          semanticLabel: label,
          errorBuilder: (_, _, _) => const SizedBox.expand(),
        ),
      ),
    );
  }
}

class HomeReelHeader extends StatelessWidget {
  const HomeReelHeader({
    super.key,
    required this.title,
    required this.backLabel,
    required this.moreLabel,
    required this.onBack,
  });

  final String title;
  final String backLabel;
  final String moreLabel;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final ink = roles.color('On Surface/Emphasis');
    final scrim = roles
        .color('Alpha/Black')
        .withValues(alpha: HomeTokens.viewerScrimOpacity);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: HomeTokens.v2PageInset,
      ),
      child: Row(
        children: [
          PressAction(
            onPressed: onBack,
            style: homeTightPress,
            child: Semantics(
              button: true,
              label: backLabel,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scrim,
                  borderRadius: const BorderRadiusDirectional.all(
                    Radius.circular(HomeTokens.viewerReelBackRadius),
                  ),
                ),
                child: SizedBox.square(
                  dimension: HomeTokens.viewerReelBackSize,
                  child: Center(
                    child: AssetAppIcon(
                      AppIconId.arrowLeft,
                      style: AppIconStyle.fill,
                      size: HomeTokens.viewerReelBackIcon,
                      color: ink,
                      decorative: true,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: HomeTokens.viewerReelHeaderGap),
          Expanded(
            child: Text(
              title,
              style: HomeText.labelMedium.copyWith(color: ink),
            ),
          ),
          Semantics(
            button: true,
            label: moreLabel,
            child: AssetAppIcon(
              AppIconId.moreVertical,
              style: AppIconStyle.fill,
              size: HomeTokens.viewerReelMoreIcon,
              color: ink,
              decorative: true,
            ),
          ),
        ],
      ),
    );
  }
}

class HomeReelRail extends StatelessWidget {
  const HomeReelRail({
    super.key,
    required this.likeLabel,
    required this.likeCaption,
    required this.commentLabel,
    required this.commentCaption,
    required this.saveLabel,
    required this.shareLabel,
  });

  final String likeLabel;
  final String likeCaption;
  final String commentLabel;
  final String commentCaption;
  final String saveLabel;
  final String shareLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('home.reel.rail'),
      mainAxisSize: MainAxisSize.min,
      children: [
        _RailAction(
          icon: AppIconId.thumbUp,
          label: likeLabel,
          caption: likeCaption,
        ),
        const SizedBox(height: HomeTokens.viewerRailGap),
        _RailAction(
          // The frame glyph is a chat bubble. The exported registry has no
          // chat icon, so the rail uses the registered communications glyph.
          icon: AppIconId.mail,
          label: commentLabel,
          caption: commentCaption,
        ),
        const SizedBox(height: HomeTokens.viewerRailGap),
        _RailAction(
          icon: AppIconId.bookmark,
          label: saveLabel,
          caption: saveLabel,
        ),
        const SizedBox(height: HomeTokens.viewerRailGap),
        _RailAction(
          icon: AppIconId.share,
          label: shareLabel,
          caption: shareLabel,
        ),
      ],
    );
  }
}

class _RailAction extends StatelessWidget {
  const _RailAction({
    required this.icon,
    required this.label,
    required this.caption,
  });

  final AppIconId icon;
  final String label;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final ink = roles.color('On Surface/Emphasis');
    final scrim = roles
        .color('Alpha/Black')
        .withValues(alpha: HomeTokens.viewerScrimOpacity);
    return Semantics(
      button: true,
      label: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(color: scrim, shape: BoxShape.circle),
            child: SizedBox.square(
              dimension: HomeTokens.viewerRailCircle,
              child: Center(
                child: AssetAppIcon(
                  icon,
                  style: AppIconStyle.fill,
                  size: HomeTokens.viewerRailIcon,
                  color: ink,
                  decorative: true,
                ),
              ),
            ),
          ),
          const SizedBox(height: HomeTokens.viewerRailLabelGap),
          Text(caption, style: HomeText.bodySmall.copyWith(color: ink)),
        ],
      ),
    );
  }
}
