import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/digits.dart';
import 'widgets/identity_entry_surfaces.dart';
import 'widgets/identity_capture_surfaces.dart';
import 'widgets/identity_form_field.dart';

class IdentityNameScreen extends StatelessWidget {
  const IdentityNameScreen({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.nameLimit,
    required this.onBack,
    required this.onContinue,
    required this.onChanged,
    required this.hasUnread,
    required this.fromScan,
    this.busy = false,
    this.readOnly = false,
    this.error,
    this.firstFocus,
    this.lastFocus,
  });
  final TextEditingController firstName, lastName;
  final int nameLimit;
  final VoidCallback? onBack, onContinue;
  final VoidCallback onChanged;
  final bool hasUnread, busy, fromScan, readOnly;
  final String? error;
  final FocusNode? firstFocus, lastFocus;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    const stage = IdentityEntryStage.name;
    return IdentityEntryLayout(
      stage: stage,
      backLabel: s.shellBack,
      notificationsLabel: s.accountDetailNotifications,
      hasUnread: hasUnread,
      onBack: onBack,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPageHeader(
            elementId: 'account.identity.name.heading',
            title: s.accountIdentityNameTitle,
            subtitle: fromScan
                ? s.accountIdentityNameNote
                : s.accountIdentityManualNameNote,
          ),
          IdentityFormFields(
            children: [
              IdentityFormField(
                kind: IdentityFormFieldKind.firstName,
                controller: firstName,
                label: s.accountIdentityFirstName,
                requiredLabel: s.accountIdentityRequired,
                limit: nameLimit,
                readOnly: busy || readOnly,
                focusNode: firstFocus,
                onChanged: (_) => onChanged(),
                onSubmitted: () {
                  if (lastFocus != null) {
                    lastFocus!.requestFocus();
                  } else {
                    FocusScope.of(context).nextFocus();
                  }
                },
                error: error,
              ),
              IdentityFormField(
                kind: IdentityFormFieldKind.lastName,
                controller: lastName,
                label: s.accountIdentityLastName,
                requiredLabel: s.accountIdentityRequired,
                limit: nameLimit,
                readOnly: busy || readOnly,
                focusNode: lastFocus,
                onChanged: (_) => onChanged(),
                onSubmitted: busy ? null : onContinue,
                support: s.accountIdentityNameHelp,
              ),
            ],
          ),
        ],
      ),
      footer: IdentityActionFooter(
        stage: stage,
        primaryLabel: s.accountFlowContinue,
        loadingLabel: s.accountIdentityPreparing,
        onPrimary: onContinue,
        busy: busy,
      ),
    );
  }
}

class IdentityDetailsScreen extends StatelessWidget {
  const IdentityDetailsScreen({
    super.key,
    required this.documentNumber,
    required this.birthDate,
    required this.idLength,
    required this.onBack,
    required this.onSubmit,
    required this.onBirthDate,
    required this.onChanged,
    required this.hasUnread,
    this.busy = false,
    this.readOnly = false,
    this.error,
    this.idFocus,
  });
  final TextEditingController documentNumber, birthDate;
  final int idLength;
  final VoidCallback? onBack, onSubmit, onBirthDate;
  final VoidCallback onChanged;
  final bool hasUnread, busy, readOnly;
  final String? error;
  final FocusNode? idFocus;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    const stage = IdentityEntryStage.details;
    return IdentityEntryLayout(
      stage: stage,
      backLabel: s.shellBack,
      notificationsLabel: s.accountDetailNotifications,
      hasUnread: hasUnread,
      onBack: onBack,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPageHeader(
            elementId: 'account.identity.details.heading',
            title: s.accountIdentityDetailsTitle,
            subtitle: s.accountIdentityDetailsNote,
          ),
          IdentityFormFields(
            children: [
              IdentityFormField(
                kind: IdentityFormFieldKind.documentNumber,
                controller: documentNumber,
                label: s.accountIdentityNationalId,
                requiredLabel: s.accountIdentityRequired,
                limit: idLength,
                readOnly: busy || readOnly,
                focusNode: idFocus,
                onChanged: (_) => onChanged(),
                onSubmitted: busy ? null : onBirthDate,
                support: s.accountIdentityIdHelp(
                  localizedDigits(
                    '$idLength',
                    languageCode: Localizations.localeOf(context).languageCode,
                  ),
                ),
                error: error,
              ),
              IdentityFormField(
                kind: IdentityFormFieldKind.birthDate,
                controller: birthDate,
                label: s.accountIdentityBirthDate,
                requiredLabel: s.accountIdentityRequired,
                limit: idLength,
                readOnly: busy,
                onDate: onBirthDate,
              ),
            ],
          ),
        ],
      ),
      footer: IdentityActionFooter(
        stage: stage,
        primaryLabel: s.accountIdentitySubmit,
        loadingLabel: s.accountIdentityPreparing,
        onPrimary: onSubmit,
        busy: busy,
      ),
    );
  }
}
