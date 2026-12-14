import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/cover_image.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';

/// Cancels the TextButton padding so the token box is the hit target.
const homeTightPress = ButtonStyle(
  padding: WidgetStatePropertyAll(EdgeInsets.zero),
  minimumSize: WidgetStatePropertyAll(Size.zero),
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
);

class HomeStoryTile extends StatelessWidget {
  const HomeStoryTile({
    super.key,
    required this.elementId,
    required this.title,
    required this.artwork,
    required this.ringSegments,
    required this.onPressed,
    this.liveLabel,
    this.openedSegments = 0,
  }) : assert(
         ringSegments >= 1 && ringSegments <= 10,
         'Story rings cover 1 to 10 segments.',
       );

  final String elementId, title;
  final ImageProvider artwork;
  final int ringSegments;
  final String? liveLabel;
  final VoidCallback onPressed;

  /// The first segments already seen are drawn muted.
  final int openedSegments;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final ink = roles.color('On Surface/Emphasis');
    final live = liveLabel;
    return PressAction(
      onPressed: onPressed,
      style: homeTightPress,
      child: SizedBox(
        width: HomeTokens.v2StoryWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: HomeTokens.v2StoryRing,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size.square(HomeTokens.v2StoryRing),
                    painter: _StoryRingPainter(
                      opened: openedSegments,
                      openedColor: roles.color('Surface Container/Highest'),
                      colors: [
                        roles.color('Action/Accent'),
                        HomePaints.storyRingMid,
                        roles.color('Rose/500'),
                      ],
                      segments: ringSegments,
                    ),
                  ),
                  ClipOval(
                    child: Image(
                      image: resizedCover(
                        context,
                        artwork,
                        HomeTokens.v2StoryImage,
                      ),
                      fit: BoxFit.cover,
                      width: HomeTokens.v2StoryImage,
                      height: HomeTokens.v2StoryImage,
                      semanticLabel: title,
                      errorBuilder: (_, _, _) => const SizedBox.expand(),
                    ),
                  ),
                  if (live != null)
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: _LiveTag(label: live, roles: roles),
                    ),
                ],
              ),
            ),
            const SizedBox(height: HomeTokens.v2StoryLabelGap),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: HomeText.rewardAmount.copyWith(color: ink),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveTag extends StatelessWidget {
  const _LiveTag({required this.label, required this.roles});

  final String label;
  final SkinRoleValues roles;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: roles.color('Rose/500'),
        borderRadius: const BorderRadiusDirectional.all(
          Radius.circular(HomeTokens.v2StoryLiveRadius),
        ),
        border: Border.all(
          color: roles.color('Surface/Base'),
          width: HomeTokens.v2StoryLiveBorder,
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: HomeTokens.v2StoryLivePadH,
          vertical: HomeTokens.v2StoryLivePadV,
        ),
        child: Text(
          label,
          style: HomeText.countdownLabel.copyWith(
            color: roles.color('On Surface/Emphasis'),
          ),
        ),
      ),
    );
  }
}

class _StoryRingPainter extends CustomPainter {
  const _StoryRingPainter({
    required this.colors,
    required this.segments,
    required this.opened,
    required this.openedColor,
  });

  final List<Color> colors;
  final int segments, opened;
  final Color openedColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = HomeTokens.v2StoryRingStroke;
    final bounds = Offset.zero & size;
    final rect = bounds.deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors,
      ).createShader(bounds);
    final seen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = openedColor;
    if (segments == 1) {
      canvas.drawArc(rect, 0, math.pi * 2, false, opened > 0 ? seen : paint);
      return;
    }
    final gap = HomeTokens.v2StoryRingGap * math.pi / 180;
    final sweep = (math.pi * 2 - gap * segments) / segments;
    const start = -math.pi / 2;
    for (var index = 0; index < segments; index++) {
      canvas.drawArc(
        rect,
        start + index * (sweep + gap),
        sweep,
        false,
        index < opened ? seen : paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StoryRingPainter oldDelegate) =>
      oldDelegate.colors != colors ||
      oldDelegate.segments != segments ||
      oldDelegate.opened != opened ||
      oldDelegate.openedColor != openedColor;
}
