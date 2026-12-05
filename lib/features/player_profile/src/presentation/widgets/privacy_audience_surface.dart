import 'account_choice_sheet_surface.dart';

/// Compatibility source surface; its IDs and anatomy remain unchanged.
class PrivacyAudienceSurface extends AccountChoiceSheetSurface {
  const PrivacyAudienceSurface({
    super.key,
    required super.title,
    required super.subtitle,
    required super.rows,
    required super.saveLabel,
    required super.cancelLabel,
    required super.loadingLabel,
    required super.busy,
    super.failureMessage,
    super.onSave,
    super.onCancel,
    super.provisional = false,
  }) : super(kind: AccountChoiceSheetKind.privacyAudience);
}
