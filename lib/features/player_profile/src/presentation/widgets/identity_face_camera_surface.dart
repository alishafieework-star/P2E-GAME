import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/widgets/step_wizard.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'identity_camera_source_action.dart';
import 'identity_face_guide.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;
typedef _C = SettingsProfileInstanceColors;

typedef IdentityFacePoseItem = ({
  IdentityFacePoseVisual kind,
  String label,
  bool accepted,
  bool active,
});

class IdentityFaceCameraSurface extends StatelessWidget {
  const IdentityFaceCameraSurface({
    super.key,
    required this.preview,
    required this.title,
    required this.subtitle,
    required this.instruction,
    required this.note,
    required this.captureStatus,
    required this.closeLabel,
    required this.switchLabel,
    required this.onClose,
    required this.onSwitch,
    required this.poses,
    required this.fraction,
    required this.quality,
  });
  final Widget preview;
  final String title,
      subtitle,
      instruction,
      note,
      captureStatus,
      closeLabel,
      switchLabel;
  final VoidCallback? onClose, onSwitch;
  final List<IdentityFacePoseItem> poses;
  final double fraction;
  final IdentityFaceQualityVisual quality;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final titleStyle = _T
        .gameTitle(persian: persian)
        .copyWith(color: roles.onSurfaceEmphasis);
    final noteStyle = _T
        .kycBodyMedium(persian: persian)
        .copyWith(color: roles.onSurfaceBase);
    return accountInstanceIdentity(
      context,
      elementId: 'account.identity.face-camera.page',
      componentId: 'account.identity-face-camera',
      sourceNode: '23168:227240',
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
                                id: 'face-camera.close',
                                label: closeLabel,
                                artwork: SettingsAccountArtwork.kycCameraClose,
                                onPressed: onClose,
                              ),
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      title,
                                      textAlign: TextAlign.center,
                                      style: titleStyle,
                                    ),
                                    const SizedBox(
                                      height: _M.kycDocumentTextGap,
                                    ),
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
                                id: 'face-camera.switch',
                                label: switchLabel,
                                artwork: SettingsAccountArtwork.kycFaceSwitch,
                                onPressed: onSwitch,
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
                          elementId: 'account.identity.face-camera.steps',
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
                          bounds.maxWidth / _M.kycFaceGuideWidth,
                        );
                        final scrim = ColoredBox(color: _C.kycCameraScrim);
                        return SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: bounds.maxHeight,
                            ),
                            child: IntrinsicHeight(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(child: scrim),
                                  SizedBox(
                                    height: _M.kycFaceGuideHeight * scale,
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Expanded(child: scrim),
                                        SizedBox(
                                          width: _M.kycFaceGuideWidth * scale,
                                          child: FittedBox(
                                            child: SizedBox(
                                              width: _M.kycFaceGuideWidth,
                                              height: _M.kycFaceGuideHeight,
                                              child: CustomPaint(
                                                painter: const _FaceScrim(),
                                                child: IdentityFaceGuide(
                                                  fraction: fraction,
                                                  quality: quality,
                                                  pose: poses
                                                      .firstWhere(
                                                        (p) => p.active,
                                                        orElse: () =>
                                                            poses.lastWhere(
                                                              (p) => p.accepted,
                                                              orElse: () =>
                                                                  poses.first,
                                                            ),
                                                      )
                                                      .kind,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        Expanded(child: scrim),
                                      ],
                                    ),
                                  ),
                                  ColoredBox(
                                    color: _C.kycCameraScrim,
                                    child: Padding(
                                      padding: const EdgeInsetsDirectional.only(
                                        top: _M.kycFaceViewportGap,
                                      ),
                                      child: Column(
                                        spacing: _M.kycFaceViewportGap,
                                        children: [
                                          Padding(
                                            padding:
                                                const EdgeInsetsDirectional.symmetric(
                                                  horizontal: _M
                                                      .kycCameraInstructionInline,
                                                ),
                                            child: Semantics(
                                              liveRegion: true,
                                              child: Column(
                                                spacing:
                                                    _M.kycCameraInstructionGap,
                                                children: [
                                                  Text(
                                                    instruction,
                                                    textAlign: TextAlign.center,
                                                    style: _T
                                                        .kycCameraInstruction(
                                                          persian: persian,
                                                        )
                                                        .copyWith(
                                                          color: roles
                                                              .onSurfaceEmphasis,
                                                        ),
                                                  ),
                                                  Text(
                                                    note,
                                                    textAlign: TextAlign.center,
                                                    style: noteStyle,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding:
                                                const EdgeInsetsDirectional.symmetric(
                                                  horizontal: _M.sectionPadding,
                                                ),
                                            child: Wrap(
                                              alignment: WrapAlignment.center,
                                              spacing: _M.kycFacePoseGap,
                                              runSpacing: _M.kycFacePoseGap,
                                              children: [
                                                for (final pose in poses)
                                                  _PosePill(pose),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Expanded(child: scrim),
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
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: _M.kycCameraControlsHeight,
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: _M.kycCameraControlsInline,
                            vertical: _M.inviteSheetTop,
                          ),
                          child: Center(
                            heightFactor: 1,
                            child: Container(
                              key: const ValueKey(
                                'identity.face.capture-status',
                              ),
                              padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: _M.kycFaceCaptureInline,
                                vertical: _M.kycFaceCaptureBlock,
                              ),
                              decoration: BoxDecoration(
                                color: _C.kycCameraControl,
                                borderRadius: BorderRadiusDirectional.circular(
                                  _M.kycFaceCaptureRadius,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: _M.kycFacePoseGap,
                                children: [
                                  const AccountSourceArtwork(
                                    SettingsAccountArtwork.kycFaceHourglass,
                                  ),
                                  Flexible(
                                    child: Text(
                                      captureStatus,
                                      textAlign: TextAlign.center,
                                      style: _T
                                          .bioLabel(persian: persian)
                                          .copyWith(
                                            color: roles.onSurfaceEmphasis,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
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

class _FaceScrim extends CustomPainter {
  const _FaceScrim();
  @override
  void paint(Canvas canvas, Size size) {
    final oval = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: _M.kycFaceOvalWidth,
      height: _M.kycFaceOvalHeight,
    );
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Offset.zero & size),
        Path()..addOval(oval),
      ),
      Paint()..color = _C.kycCameraScrim,
    );
  }

  @override
  bool shouldRepaint(_FaceScrim old) => false;
}

class _PosePill extends StatelessWidget {
  const _PosePill(this.pose);
  final IdentityFacePoseItem pose;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Semantics(
      selected: pose.active,
      child: Container(
        key: ValueKey('identity.face.pose.${pose.kind.name}'),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: _M.kycFacePoseInline,
          vertical: _M.kycFacePoseBlock,
        ),
        decoration: BoxDecoration(
          color: pose.accepted
              ? _C.kycFaceAcceptedBackground
              : pose.active
              ? SettingsAccountInstanceColors.primary
              : roles.surfaceContainerHigh,
          borderRadius: BorderRadiusDirectional.circular(_M.kycFacePoseRadius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: _M.kycCameraInstructionGap,
          children: [
            if (pose.accepted)
              const AccountSourceArtwork(
                SettingsAccountArtwork.kycFacePoseDone,
              ),
            Text(
              pose.label,
              style: _T
                  .bioLabel(
                    persian: Directionality.of(context) == TextDirection.rtl,
                  )
                  .copyWith(
                    color: pose.accepted
                        ? ShopPaints.statusSuccess.resolve(context)
                        : roles.onSurfaceEmphasis,
                  ),
            ),
            if (pose.active && !pose.accepted)
              // PHYSICAL: direction describes the user's head, not the locale.
              Transform.flip(
                flipX: pose.kind == IdentityFacePoseVisual.left,
                child: const AccountSourceArtwork(
                  SettingsAccountArtwork.kycFacePoseArrow,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
