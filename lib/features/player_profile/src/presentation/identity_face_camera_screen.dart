import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';

import 'package:intl/intl.dart';

import '../../../../shared/formatting/address.dart';
import '../domain/face_check_feedback.dart';
import 'widgets/identity_face_camera_surface.dart';
import 'widgets/identity_face_guide.dart';

class IdentityFaceCameraScreen extends StatelessWidget {
  const IdentityFaceCameraScreen({
    super.key,
    required this.preview,
    required this.feedback,
    required this.onClose,
    required this.onSwitch,
    this.busy = false,
  });
  final Widget preview;
  final FaceCheckFeedback? feedback;
  final VoidCallback? onClose, onSwitch;
  final bool busy;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context), f = feedback;
    final labels = {
      FaceCheckPose.centre: s.accountIdentityFacePoseCentre,
      FaceCheckPose.left: s.accountIdentityFacePoseLeft,
      FaceCheckPose.right: s.accountIdentityFacePoseRight,
    };
    final instruction = switch (f?.requestedPose) {
      FaceCheckPose.centre => s.accountIdentityFaceCentre,
      FaceCheckPose.left => s.accountIdentityFaceLeft,
      FaceCheckPose.right => s.accountIdentityFaceRight,
      null => s.accountIdentityPreparing,
    };
    final note = switch (f?.reasonCode) {
      'face_outside_frame' => s.accountIdentityFaceOutside,
      'adjust_distance' => s.accountIdentityFaceDistance,
      null =>
        f?.quality == FaceCheckQuality.invalid
            ? s.accountIdentityFaceAdjustment
            : s.accountIdentityFaceNote,
      _ => s.accountIdentityFaceAdjustment,
    };
    final quality = switch (f?.quality) {
      FaceCheckQuality.invalid => IdentityFaceQualityVisual.invalid,
      FaceCheckQuality.adjusting => IdentityFaceQualityVisual.adjusting,
      FaceCheckQuality.tracking => IdentityFaceQualityVisual.tracking,
      FaceCheckQuality.accepted => IdentityFaceQualityVisual.accepted,
      null => IdentityFaceQualityVisual.neutral,
    };
    // The locale's percent form (۶۰٪ in Persian), kept in one direction.
    final progress = isolateLtr(
      NumberFormat.percentPattern(
        Localizations.localeOf(context).toLanguageTag(),
      ).format(f?.ringFraction ?? 0).replaceAll(RegExp('[\u200e\u200f]'), ''),
      Directionality.of(context),
    );
    return IdentityFaceCameraSurface(
      preview: preview,
      title: s.accountIdentityFaceTitle,
      subtitle: s.accountIdentityFaceSubtitle,
      instruction: instruction,
      note: note,
      captureStatus: busy || f == null
          ? s.accountIdentityPreparing
          : f.captureComplete
          ? s.accountIdentityFaceFinishing
          : s.accountIdentityFaceAuto(progress),
      closeLabel: s.shellBack,
      switchLabel: s.accountIdentityFaceSwitch,
      onClose: onClose,
      onSwitch: onSwitch,
      fraction: f?.ringFraction ?? 0,
      quality: quality,
      poses: [
        for (final pose in FaceCheckPose.values)
          (
            kind: IdentityFacePoseVisual.values[pose.index],
            label: labels[pose]!,
            accepted: f?.acceptedPoses.contains(pose) ?? false,
            active: f?.requestedPose == pose && f?.captureComplete != true,
          ),
      ],
    );
  }
}
