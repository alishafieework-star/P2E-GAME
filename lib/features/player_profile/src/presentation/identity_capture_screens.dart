import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import 'widgets/identity_capture_surfaces.dart';
import 'widgets/identity_entry_surfaces.dart';

enum IdentityCaptureInstructionKind { front, selfie }

/// The owning coordinator resolves permission, capture and server transitions.
/// A displayed instruction or a completed press never accepts media/identity.
class IdentityCaptureInstructionScreen extends StatelessWidget {
  const IdentityCaptureInstructionScreen({
    super.key,
    required this.kind,
    required this.onBack,
    required this.onContinue,
    required this.hasUnread,
    this.onGallery,
    this.busy = false,
  });
  final IdentityCaptureInstructionKind kind;
  final VoidCallback? onBack, onContinue, onGallery;
  final bool hasUnread, busy;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final front = kind == IdentityCaptureInstructionKind.front;
    final stage = front
        ? IdentityEntryStage.frontTips
        : IdentityEntryStage.selfieTips;
    return IdentityEntryLayout(
      stage: stage,
      backLabel: s.shellBack,
      notificationsLabel: s.accountDetailNotifications,
      hasUnread: hasUnread,
      onBack: onBack,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (front)
            const IdentityFrontTipsHero()
          else
            const IdentitySelfieTipsHero(),
          IdentityIntroTitle(
            stage: stage,
            title: front
                ? s.accountIdentityFrontTitle
                : s.accountIdentitySelfieTitle,
            note: front
                ? s.accountIdentityFrontNote
                : s.accountIdentitySelfieNote,
          ),
          IdentityChecklist(
            stage: stage,
            document: front
                ? s.accountIdentityFrontSurface
                : s.accountIdentitySelfieLight,
            light: front
                ? s.accountIdentityFrontGlare
                : s.accountIdentitySelfieAccessories,
            face: front
                ? s.accountIdentityFrontCorners
                : s.accountIdentitySelfieDuration,
          ),
        ],
      ),
      footer: IdentityActionFooter(
        stage: stage,
        primaryLabel: front
            ? s.accountIdentityTakePhoto
            : s.accountIdentityStartSelfie,
        secondaryLabel: front ? s.accountIdentityGallery : null,
        loadingLabel: s.accountIdentityPreparing,
        onPrimary: onContinue,
        onSecondary: onGallery,
        busy: busy,
      ),
    );
  }
}

class IdentityFrontReviewScreen extends StatelessWidget {
  const IdentityFrontReviewScreen({
    super.key,
    required this.jpeg,
    required this.onBack,
    required this.onContinue,
    required this.onRetake,
    required this.hasUnread,
    this.busy = false,
  });
  final Uint8List jpeg;
  final VoidCallback? onBack, onContinue, onRetake;
  final bool hasUnread, busy;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    const stage = IdentityEntryStage.frontReview;
    return IdentityEntryLayout(
      stage: stage,
      backLabel: s.shellBack,
      notificationsLabel: s.accountDetailNotifications,
      hasUnread: hasUnread,
      onBack: onBack,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IdentityCapturedPhoto(jpeg: jpeg, label: s.accountIdentityPhotoLabel),
          IdentityIntroTitle(
            stage: stage,
            title: s.accountIdentityReadableTitle,
            note: s.accountIdentityReviewNote,
          ),
          IdentityChecklist(
            stage: stage,
            document: s.accountIdentityReviewCorners,
            light: s.accountIdentityReviewSharp,
            face: s.accountIdentityReviewGlare,
          ),
        ],
      ),
      footer: IdentityActionFooter(
        stage: stage,
        primaryLabel: s.accountIdentityPhotoContinue,
        secondaryLabel: s.accountIdentityRetake,
        loadingLabel: s.accountIdentityPreparing,
        onPrimary: onContinue,
        onSecondary: onRetake,
        busy: busy,
      ),
    );
  }
}
