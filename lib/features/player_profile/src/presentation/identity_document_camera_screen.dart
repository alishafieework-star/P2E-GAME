import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import 'widgets/identity_document_camera_surface.dart';
import 'widgets/identity_entry_surfaces.dart';

class IdentityDocumentCameraScreen extends StatelessWidget {
  const IdentityDocumentCameraScreen({
    super.key,
    required this.kind,
    required this.document,
    required this.preview,
    required this.onClose,
    required this.onCapture,
    required this.onGallery,
    required this.onFlash,
    this.busy = false,
  });
  final IdentityCameraDocumentVisual kind;
  final IdentityDocumentVisual document;
  final Widget preview;
  final VoidCallback? onClose, onCapture, onGallery, onFlash;
  final bool busy;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final front = kind == IdentityCameraDocumentVisual.front;
    return IdentityDocumentCameraSurface(
      kind: kind,
      preview: preview,
      title: document == IdentityDocumentVisual.nationalCard
          ? (front
                ? s.accountIdentityFrontNationalCameraTitle
                : s.accountIdentityBackNationalCameraTitle)
          : (front
                ? s.accountIdentityFrontCameraTitle
                : s.accountIdentityBackCameraTitle),
      subtitle: s.accountIdentityCameraHold,
      instruction: front
          ? s.accountIdentityFrontCameraInstruction
          : s.accountIdentityBackCameraInstruction,
      note: front
          ? s.accountIdentityFrontCameraNote
          : s.accountIdentityBackCameraNote,
      closeLabel: s.shellBack,
      flashLabel: s.accountIdentityCameraFlash,
      galleryLabel: s.accountIdentityGallery,
      captureLabel: s.accountIdentityTakePhoto,
      onClose: onClose,
      onFlash: onFlash,
      onGallery: onGallery,
      onCapture: onCapture,
      busy: busy,
    );
  }
}
