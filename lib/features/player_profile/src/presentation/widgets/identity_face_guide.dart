import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_face_guide.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

typedef _M = SettingsProfileInstanceMetrics;

enum IdentityFaceQualityVisual {
  neutral,
  invalid,
  adjusting,
  tracking,
  accepted,
}

enum IdentityFacePoseVisual { centre, left, right }

Color identityFaceQualityPaint(
  BuildContext context,
  IdentityFaceQualityVisual quality,
) {
  final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
  return switch (quality) {
    IdentityFaceQualityVisual.neutral => roles.onSurfaceBase.withValues(
      alpha: _M.kycFaceTickOpacity,
    ),
    IdentityFaceQualityVisual.invalid => roles.red500,
    IdentityFaceQualityVisual.adjusting => ShopPaints.confettiOrange.resolve(
      context,
    ),
    IdentityFaceQualityVisual.tracking => SettingsAccountInstanceColors.primary,
    IdentityFaceQualityVisual.accepted => ShopPaints.statusSuccess.resolve(
      context,
    ),
  };
}

/// Original Face Map and all72 original ticks. Rectangular masks reveal whole
/// source strokes; no paths are redrawn or replaced by generic progress arcs.
/// The original head's projection is a guide, never backend analysis landmarks.
class IdentityFaceGuide extends StatelessWidget {
  const IdentityFaceGuide({
    super.key,
    required this.fraction,
    required this.quality,
    required this.pose,
  });
  final double fraction;
  final IdentityFaceQualityVisual quality;
  final IdentityFacePoseVisual pose;
  @override
  Widget build(BuildContext context) {
    assert(fraction.isFinite && fraction >= 0 && fraction <= 1);
    return accountInstanceIdentity(
      context,
      elementId: 'account.identity.face.guide',
      componentId: 'account.identity-face-guide',
      // v1.1 locator uses the actual Camera View instance; qualified child IDs
      // remain in original artwork metadata/source evidence.
      sourceNode: '23168:227241',
      rawName: 'Guide Frame',
      child: SizedBox(
        width: _M.kycFaceGuideWidth,
        height: _M.kycFaceGuideHeight,
        // PHYSICAL: camera guide coordinates and tick order do not mirror in RTL.
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            children: [
              PositionedDirectional(
                start: _M.kycFaceMapX,
                top: _M.kycFaceMapY,
                child: TweenAnimationBuilder<double>(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : AccountMenuTokens.pagePush,
                  curve: AccountMenuTokens.enterCurve,
                  tween: Tween(
                    begin: 0,
                    end: switch (pose) {
                      IdentityFacePoseVisual.centre => 0,
                      IdentityFacePoseVisual.left =>
                        -SettingsFaceGuideMotion.maximumYaw,
                      IdentityFacePoseVisual.right =>
                        SettingsFaceGuideMotion.maximumYaw,
                    },
                  ),
                  builder: (context, yaw, child) => Transform(
                    key: const ValueKey('identity.face.head-projection'),
                    // PHYSICAL: guide yaw follows the user's requested turn,
                    // independent of locale and the SDK's preview mirroring.
                    alignment: AlignmentDirectional.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, SettingsFaceGuideMotion.perspective)
                      ..rotateY(yaw),
                    child: child,
                  ),
                  child: const AccountSourceArtwork(
                    SettingsAccountArtwork.kycFaceMap,
                  ),
                ),
              ),
              const Positioned.fill(
                child: _TickLayer(quality: IdentityFaceQualityVisual.neutral),
              ),
              TweenAnimationBuilder<double>(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : AccountMenuTokens.pagePush,
                curve: AccountMenuTokens.enterCurve,
                tween: Tween(begin: 0, end: fraction),
                builder: (context, painted, child) {
                  final count =
                      (painted * SettingsFaceGuideGeometry.tickBounds.length)
                          .floor();
                  return ClipPath(
                    key: ValueKey('identity.face.colored-ticks.$count'),
                    clipper: _TickMask(count),
                    clipBehavior: Clip.hardEdge,
                    child: _TickLayer(quality: quality),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TickMask extends CustomClipper<Path> {
  const _TickMask(this.count);
  final int count;
  @override
  Path getClip(Size size) {
    final path = Path();
    for (final bounds in SettingsFaceGuideGeometry.tickBounds.take(count)) {
      path.addRect(bounds);
    }
    return path;
  }

  @override
  bool shouldReclip(_TickMask old) => count != old.count;
}

class _TickLayer extends StatelessWidget {
  const _TickLayer({required this.quality});
  final IdentityFaceQualityVisual quality;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: _M.kycFaceGuideWidth,
    height: _M.kycFaceGuideHeight,
    child: Stack(
      children: [
        PositionedDirectional(
          start: _M.kycFaceTicksX,
          top: _M.kycFaceTicksY,
          child: _TickArtwork(SettingsAccountArtwork.kycFaceTicks, quality),
        ),
        PositionedDirectional(
          start: _M.kycFaceTurnTicksX,
          top: _M.kycFaceTurnTicksY,
          child: _TickArtwork(SettingsAccountArtwork.kycFaceTurnTicks, quality),
        ),
      ],
    ),
  );
}

class _TickArtwork extends AppIcon {
  const _TickArtwork(this.artwork, this.quality);
  final SettingsAccountArtwork artwork;
  final IdentityFaceQualityVisual quality;
  @override
  String get iconId => 'account.source.${artwork.name}';
  @override
  AppIcon withStyle(AppIconStyle style) => this;
  @override
  AppIcon forControl(AppIconStyle style) => this;
  @override
  Widget build(BuildContext context) {
    final alpha = artwork == SettingsAccountArtwork.kycFaceTicks
        ? 1 / _M.kycFaceTickOpacity
        : 1.0;
    // D-325: preserve SVG bytes. Normalize the original monochrome35% node
    // opacity before applying its server-selected ink; source neutral stays35%.
    return ColorFiltered(
      colorFilter: ColorFilter.matrix([
        1,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        0,
        0,
        alpha,
        0,
      ]),
      child: SvgPicture.asset(
        artwork.assetPath,
        package: 'p2e_design_system',
        width: artwork.width,
        height: artwork.height,
        excludeFromSemantics: true,
        colorFilter: ColorFilter.mode(
          identityFaceQualityPaint(context, quality),
          BlendMode.srcIn,
        ),
      ),
    );
  }
}
