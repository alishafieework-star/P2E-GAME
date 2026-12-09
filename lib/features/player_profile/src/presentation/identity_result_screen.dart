import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../domain/identity_verification.dart';
import 'widgets/identity_capture_surfaces.dart';
import 'widgets/identity_entry_surfaces.dart';
import 'widgets/identity_result_surfaces.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef IdentityResultRow = ({IdentityResultRowVisual visual, String label});

/// Source result presentation. The surrounding coordinator supplies the server
/// snapshot and display-ready assessment rows, including any entitled actions.
class IdentityResultScreen extends StatelessWidget {
  const IdentityResultScreen({
    super.key,
    required this.step,
    required this.initial,
    required this.note,
    required this.primaryLabel,
    required this.rows,
    required this.hasUnread,
    required this.onBack,
    required this.onPrimary,
    this.image,
    this.busy = false,
    this.statusError,
  });

  final IdentityVerificationStep step;
  final String initial, note, primaryLabel;
  final List<IdentityResultRow> rows;
  final bool hasUnread, busy;
  final VoidCallback? onBack, onPrimary;
  final ImageProvider<Object>? image;
  final String? statusError;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final (stage, title) = switch (step) {
      IdentityVerificationStep.checking => (
        IdentityEntryStage.checking,
        s.accountIdentityCheckingTitle,
      ),
      IdentityVerificationStep.verified => (
        IdentityEntryStage.verified,
        s.accountIdentityVerifiedTitle,
      ),
      IdentityVerificationStep.inReview => (
        IdentityEntryStage.inReview,
        s.accountIdentityReviewTitle,
      ),
      IdentityVerificationStep.rejected => (
        IdentityEntryStage.rejected,
        s.accountIdentityRejectedTitle,
      ),
      _ => throw ArgumentError.value(step, 'step', 'Not an assessment stage'),
    };
    final checking = stage == IdentityEntryStage.checking;
    return IdentityEntryLayout(
      stage: stage,
      backLabel: s.shellBack,
      notificationsLabel: s.accountDetailNotifications,
      hasUnread: hasUnread,
      onBack: onBack,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IdentityResultHero(
            stage: stage,
            initial: initial,
            title: title,
            note: note,
            image: image,
          ),
          if (rows.isNotEmpty)
            IdentityChecklistContent(
              stage: stage,
              title: stage == IdentityEntryStage.verified
                  ? s.accountIdentityNowUnlocked
                  : null,
              rows: [for (final row in rows) (row.label, row.visual.artwork)],
            ),
          if (statusError case final message?)
            Padding(
              padding: const EdgeInsetsDirectional.all(
                SettingsProfileInstanceMetrics.sectionPadding,
              ),
              child: Semantics(
                liveRegion: true,
                child: Text(message, textAlign: TextAlign.center),
              ),
            ),
        ],
      ),
      footer: checking && onPrimary == null
          ? AppButton(
              elementId: 'account.identity.checking.primary',
              family: AppButtonFamily.fill,
              type: AppButtonType.disabled,
              label: primaryLabel,
              onPressed: null,
            )
          : IdentityActionFooter(
              stage: stage,
              primaryLabel: primaryLabel,
              loadingLabel: s.accountIdentityPreparing,
              onPrimary: onPrimary,
              busy: busy,
            ),
    );
  }
}
