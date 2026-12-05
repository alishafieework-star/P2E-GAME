import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../domain/identity_verification.dart';
import 'widgets/identity_entry_surfaces.dart';
import 'widgets/profile_page_heading.dart';

IdentityDocumentVisual _visual(IdentityDocumentKind kind) => switch (kind) {
  IdentityDocumentKind.nationalCard => IdentityDocumentVisual.nationalCard,
  IdentityDocumentKind.birthCertificate =>
    IdentityDocumentVisual.birthCertificate,
  IdentityDocumentKind.drivingLicence => IdentityDocumentVisual.drivingLicence,
};

IdentityDocumentKind _document(IdentityDocumentVisual visual) =>
    switch (visual) {
      IdentityDocumentVisual.nationalCard => IdentityDocumentKind.nationalCard,
      IdentityDocumentVisual.birthCertificate =>
        IdentityDocumentKind.birthCertificate,
      IdentityDocumentVisual.drivingLicence =>
        IdentityDocumentKind.drivingLicence,
    };

/// Source compositions. The owning server/camera coordinator supplies actions;
/// these screens never advance a protocol or grant a verified capability.
class IdentityIntroScreen extends StatelessWidget {
  const IdentityIntroScreen({
    super.key,
    required this.onBack,
    required this.onStart,
    required this.hasUnread,
    this.busy = false,
  });
  final VoidCallback? onBack, onStart;
  final bool hasUnread, busy;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return IdentityEntryLayout(
      stage: IdentityEntryStage.intro,
      backLabel: s.shellBack,
      notificationsLabel: s.accountDetailNotifications,
      hasUnread: hasUnread,
      onBack: onBack,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const IdentityIntroHero(),
          IdentityIntroTitle(
            title: s.accountIdentityTitle,
            note: s.accountIdentityIntroNote,
          ),
          IdentityChecklist(
            title: s.accountIdentityNeeds,
            document: s.accountIdentityRequiredDocument,
            light: s.accountIdentityRequiredLight,
            face: s.accountIdentityRequiredFace,
          ),
          IdentityTrustNote(s.accountIdentityTrust),
        ],
      ),
      footer: AppButton(
        elementId: 'account.identity.intro.start',
        family: AppButtonFamily.fill,
        label: s.accountIdentityStart,
        loading: busy,
        loadingSemanticsLabel: s.accountIdentityPreparing,
        onPressed: busy ? null : onStart,
        backgroundColor: onStart == null || busy
            ? null
            : SettingsAccountInstanceColors.primary,
        foregroundColor: onStart == null || busy
            ? null
            : SettingsAccountInstanceColors.onPrimary,
      ),
    );
  }
}

class IdentityDocumentScreen extends StatelessWidget {
  const IdentityDocumentScreen({
    super.key,
    required this.options,
    required this.country,
    required this.document,
    required this.onBack,
    required this.onCountry,
    required this.onDocument,
    required this.onContinue,
    required this.hasUnread,
    this.busy = false,
  });
  final IdentityVerificationOptions options;
  final String country;
  final IdentityDocumentKind document;
  final VoidCallback? onBack, onCountry, onContinue;
  final ValueChanged<IdentityDocumentKind>? onDocument;
  final bool hasUnread, busy;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return IdentityEntryLayout(
      stage: IdentityEntryStage.document,
      backLabel: s.shellBack,
      notificationsLabel: s.accountDetailNotifications,
      hasUnread: hasUnread,
      onBack: onBack,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfilePageHeading(
            elementId: 'account.identity.document.heading',
            kind: ProfilePageHeadingKind.identityDocument,
            title: s.accountIdentityDocumentTitle,
            subtitle: s.accountIdentityDocumentNote,
          ),
          IdentityDocumentChoices(
            documents: [
              for (final option in options.documents)
                (
                  kind: _visual(option.kind),
                  label: option.label,
                  detail: option.detail,
                  recommended: option.recommended,
                ),
            ],
            countryName: options.countries
                .firstWhere((c) => c.code == country)
                .label,
            document: _visual(document),
            countryLabel: s.accountIdentityCountry,
            recommended: s.accountIdentityRecommended,
            onCountry: busy ? null : onCountry,
            onDocument: busy || onDocument == null
                ? null
                : (visual) => onDocument!(_document(visual)),
          ),
          IdentityTrustNote(s.accountIdentityTrust),
        ],
      ),
      footer: AppButton(
        elementId: 'account.identity.document.continue',
        family: AppButtonFamily.fill,
        label: s.accountFlowContinue,
        loading: busy,
        loadingSemanticsLabel: s.accountIdentityPreparing,
        onPressed: busy ? null : onContinue,
        backgroundColor: onContinue == null || busy
            ? null
            : SettingsAccountInstanceColors.primary,
        foregroundColor: onContinue == null || busy
            ? null
            : SettingsAccountInstanceColors.onPrimary,
      ),
    );
  }
}
