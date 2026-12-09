import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/widgets/step_wizard.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'identity_camera_source_action.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;
typedef _C = SettingsProfileInstanceColors;

enum IdentityCameraDocumentVisual { front, back }

/// Real camera preview is supplied by its owner. Original outline/corner SVGs
/// contain no Figma sample document. The responsive scrim follows this slot.
class IdentityDocumentCameraSurface extends StatelessWidget {
  const IdentityDocumentCameraSurface({
    super.key,
    required this.kind,
    required this.preview,
    required this.title,
    required this.subtitle,
    required this.instruction,
    required this.note,
    required this.closeLabel,
    required this.flashLabel,
    required this.galleryLabel,
    required this.captureLabel,
    required this.onClose,
    required this.onFlash,
    required this.onGallery,
    required this.onCapture,
    this.busy = false,
  });
  final IdentityCameraDocumentVisual kind;
  final Widget preview;
  final String title,
      subtitle,
      instruction,
      note,
      closeLabel,
      flashLabel,
      galleryLabel,
      captureLabel;
  final VoidCallback? onClose, onFlash, onGallery, onCapture;
  final bool busy;
  String get _id => kind == IdentityCameraDocumentVisual.front
      ? 'front-camera'
      : 'back-camera';
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: 'account.identity.$_id.page',
      componentId: 'account.identity-document-camera',
      sourceNode: kind == IdentityCameraDocumentVisual.front
          ? '23168:227129'
          : '23168:227179',
      rawName: 'Camera View',
      child: Material(
        type: MaterialType.transparency,
        child: ColoredBox(
          color: roles.surfaceBase,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: ExcludeSemantics(child: ClipRect(child: preview)),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ColoredBox(
                    color: _C.kycCameraScrim,
                    child: SafeArea(
                      bottom: false,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: _M.kycCameraHeaderHeight,
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: _M.sectionPadding,
                            vertical:
                                (_M.kycCameraHeaderHeight -
                                    _M.kycCameraControlSize) /
                                2,
                          ),
                          child: Row(
                            children: [
                              IdentityCameraSourceAction(
                                id: '$_id.close',
                                label: closeLabel,
                                artwork: SettingsAccountArtwork.kycCameraClose,
                                onPressed: onClose,
                              ),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      title,
                                      textAlign: TextAlign.center,
                                      style: _T
                                          .gameTitle(persian: persian)
                                          .copyWith(
                                            color: roles.onSurfaceEmphasis,
                                          ),
                                    ),
                                    SizedBox(height: _M.kycDocumentTextGap),
                                    Text(
                                      subtitle,
                                      textAlign: TextAlign.center,
                                      style: _T
                                          .kycBodySmall(persian: persian)
                                          .copyWith(color: roles.onSurfaceBase),
                                    ),
                                  ],
                                ),
                              ),
                              IdentityCameraSourceAction(
                                id: '$_id.flash',
                                label: flashLabel,
                                artwork: SettingsAccountArtwork.kycCameraFlash,
                                onPressed: busy ? null : onFlash,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  ColoredBox(
                    color: _C.kycCameraScrim,
                    child: SizedBox(
                      height: _M.kycCameraWizardHeight,
                      child: Center(
                        child: StepWizard(
                          elementId: 'account.identity.$_id.steps',
                          steps: 5,
                          current: 2,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, bounds) {
                        final scale = math.min(
                          1.0,
                          math.max(
                            0.0,
                            (bounds.maxWidth -
                                    _M.kycCameraInstructionInline * 2) /
                                _M.kycCameraGuideWidth,
                          ),
                        );
                        return SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: bounds.maxHeight,
                            ),
                            child: IntrinsicHeight(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: ColoredBox(color: _C.kycCameraScrim),
                                  ),
                                  SizedBox(
                                    height: _M.kycCameraGuideHeight * scale,
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Positioned.fill(
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              Expanded(
                                                child: ColoredBox(
                                                  color: _C.kycCameraScrim,
                                                ),
                                              ),
                                              CustomPaint(
                                                size: Size(
                                                  _M.kycCameraGuideWidth *
                                                      scale,
                                                  _M.kycCameraGuideHeight *
                                                      scale,
                                                ),
                                                painter: _CameraHoleCorners(
                                                  radius:
                                                      _M.kycCameraGuideRadius *
                                                      scale,
                                                ),
                                              ),
                                              Expanded(
                                                child: ColoredBox(
                                                  color: _C.kycCameraScrim,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Center(
                                          child: SizedBox(
                                            width:
                                                _M.kycCameraGuideWidth * scale,
                                            height:
                                                _M.kycCameraGuideHeight * scale,
                                            child: FittedBox(
                                              child: SizedBox(
                                                width: _M.kycCameraGuideWidth,
                                                height: _M.kycCameraGuideHeight,
                                                child: const _DocumentGuide(),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ColoredBox(
                                    color: _C.kycCameraScrim,
                                    child: Padding(
                                      padding:
                                          const EdgeInsetsDirectional.fromSTEB(
                                            _M.kycCameraInstructionInline,
                                            _M.kycCameraViewportGap,
                                            _M.kycCameraInstructionInline,
                                            0,
                                          ),
                                      child: Column(
                                        spacing: _M.kycCameraInstructionGap,
                                        children: [
                                          Text(
                                            instruction,
                                            textAlign: TextAlign.center,
                                            style: _T
                                                .kycCameraInstruction(
                                                  persian: persian,
                                                )
                                                .copyWith(
                                                  color:
                                                      roles.onSurfaceEmphasis,
                                                ),
                                          ),
                                          Text(
                                            note,
                                            textAlign: TextAlign.center,
                                            style: _T
                                                .kycBodyMedium(persian: persian)
                                                .copyWith(
                                                  color: roles.onSurfaceBase,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: ColoredBox(color: _C.kycCameraScrim),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  ColoredBox(
                    color: _C.kycCameraScrim,
                    child: SafeArea(
                      top: false,
                      child: SizedBox(
                        height: _M.kycCameraControlsHeight,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: _M.kycCameraControlsInline,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IdentityCameraSourceAction(
                                id: '$_id.gallery',
                                label: galleryLabel,
                                artwork:
                                    SettingsAccountArtwork.kycCameraGallery,
                                onPressed: busy ? null : onGallery,
                              ),
                              IdentityCameraSourceAction(
                                id: '$_id.capture',
                                label: captureLabel,
                                artwork:
                                    SettingsAccountArtwork.kycCameraShutter,
                                onPressed: busy ? null : onCapture,
                                shutter: true,
                              ),
                              const SizedBox.square(
                                dimension: _M.kycCameraControlSize,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CameraHoleCorners extends CustomPainter {
  const _CameraHoleCorners({required this.radius});
  final double radius;
  @override
  void paint(Canvas canvas, Size size) {
    final hole = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    final outer = Path()..addRect(Offset.zero & size);
    canvas.drawPath(
      Path.combine(PathOperation.difference, outer, hole),
      Paint()..color = _C.kycCameraScrim,
    );
  }

  @override
  bool shouldRepaint(_CameraHoleCorners old) => radius != old.radius;
}

class _DocumentGuide extends StatelessWidget {
  const _DocumentGuide();
  @override
  // PHYSICAL: corner artwork has camera-frame coordinates, independent of locale.
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Stack(
      key: const ValueKey('identity.camera.guide'),
      clipBehavior: Clip.none,
      children: [
        const PositionedDirectional(
          start: -_M.kycCameraGuideOverflow,
          top: -_M.kycCameraGuideOverflow,
          child: AccountSourceArtwork(SettingsAccountArtwork.kycCameraGuide),
        ),
        for (final (artwork, x, y) in [
          (
            SettingsAccountArtwork.kycCornerTopStart,
            -_M.kycCameraGuideOverflow,
            -_M.kycCameraGuideOverflow,
          ),
          (
            SettingsAccountArtwork.kycCornerTopEnd,
            _M.kycCameraCornerStart - _M.kycCameraGuideOverflow,
            -_M.kycCameraGuideOverflow,
          ),
          (
            SettingsAccountArtwork.kycCornerBottomStart,
            -_M.kycCameraGuideOverflow,
            _M.kycCameraCornerBottom - _M.kycCameraGuideOverflow,
          ),
          (
            SettingsAccountArtwork.kycCornerBottomEnd,
            _M.kycCameraCornerStart - _M.kycCameraGuideOverflow,
            _M.kycCameraCornerBottom - _M.kycCameraGuideOverflow,
          ),
        ])
          PositionedDirectional(
            start: x,
            top: y,
            child: AccountSourceArtwork(artwork),
          ),
      ],
    ),
  );
}
