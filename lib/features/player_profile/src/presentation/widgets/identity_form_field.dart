import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../../shared/formatting/digits.dart';
import '../../../../../shared/widgets/reveal_focused_field.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;

enum IdentityFormFieldKind { firstName, lastName, documentNumber, birthDate }

/// Master KYC "Field · First name/Last name/National ID" Base Label Text
/// Field instances (`20636:196390`..), composed from L1 `AppTextField` (D-417).
class IdentityFormField extends StatefulWidget {
  const IdentityFormField({
    super.key,
    required this.kind,
    required this.controller,
    required this.label,
    required this.requiredLabel,
    required this.limit,
    this.support,
    this.error,
    this.onChanged,
    this.onSubmitted,
    this.onDate,
    this.focusNode,
    this.readOnly = false,
  });
  final IdentityFormFieldKind kind;
  final TextEditingController controller;
  final String label, requiredLabel;
  final int limit;
  final String? support, error;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted, onDate;
  final FocusNode? focusNode;
  final bool readOnly;
  @override
  State<IdentityFormField> createState() => _IdentityFormFieldState();
}

class _IdentityFormFieldState extends State<IdentityFormField> {
  String get _id => switch (widget.kind) {
    IdentityFormFieldKind.firstName => 'first-name',
    IdentityFormFieldKind.lastName => 'last-name',
    IdentityFormFieldKind.documentNumber => 'document-number',
    IdentityFormFieldKind.birthDate => 'birth-date',
  };

  @override
  Widget build(BuildContext context) {
    final date = widget.kind == IdentityFormFieldKind.birthDate;
    final number = widget.kind == IdentityFormFieldKind.documentNumber;
    final error = widget.error;
    return AppTextField(
      elementId: 'account.identity.$_id',
      label: widget.label,
      options: FieldInputOptions(
        presentation: FieldInputPresentation.labeled,
        controller: widget.controller,
        focusNode: widget.focusNode,
        // The birth date is a trigger for the date sheet, not an editor.
        readOnly: widget.readOnly || date,
        onTap: date && !widget.readOnly ? widget.onDate : null,
        requirement: FieldRequirement.required,
        showRequirement: true,
        requirementLabels: FieldRequirementLabels(
          required: widget.requiredLabel,
          optional: widget.requiredLabel,
        ),
        supportingText: widget.support,
        feedback: error == null
            ? const FieldFeedback.neutral()
            : FieldFeedback.error(error),
        keyboardType: number ? TextInputType.number : TextInputType.name,
        textInputAction: widget.kind == IdentityFormFieldKind.lastName
            ? TextInputAction.done
            : TextInputAction.next,
        textCapitalization: number || date
            ? TextCapitalization.none
            : TextCapitalization.words,
        // PHYSICAL: document numbers and dates are LTR digits.
        textDirection: number || date ? TextDirection.ltr : null,
        // In RTL the digits sit at the start of the field, next to the icon.
        textAlign:
            (number || date) && Directionality.of(context) == TextDirection.rtl
            ? TextAlign.end
            : TextAlign.start,
        autocorrect: false,
        enableSuggestions: false,
        inputFormatters: [
          if (number) _IdentityDigits(),
          if (number) FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(widget.limit),
          // D-498: shown in the locale's digits; owners read it normalized.
          if (number)
            _LocalDigits(Localizations.localeOf(context).languageCode),
        ],
        onChanged: widget.onChanged,
        // The owner chooses the next field or sheet; the editor must not move
        // focus as well.
        onEditingComplete: () {},
        onSubmitted: (_) => widget.onSubmitted?.call(),
        leading: AccountSourceArtwork(switch (widget.kind) {
          IdentityFormFieldKind.firstName || IdentityFormFieldKind.lastName =>
            SettingsAccountArtwork.kycNameFieldIcon,
          IdentityFormFieldKind.documentNumber =>
            SettingsAccountArtwork.kycIdFieldIcon,
          IdentityFormFieldKind.birthDate =>
            SettingsAccountArtwork.kycBirthFieldIcon,
        }),
      ),
    ).keepVisibleAboveKeyboard();
  }
}

class _IdentityDigits extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: normalizeDigits(newValue.text));
}

class _LocalDigits extends TextInputFormatter {
  _LocalDigits(this.languageCode);
  final String languageCode;
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(
    text: localizedDigits(newValue.text, languageCode: languageCode),
  );
}

class IdentityFormFields extends StatelessWidget {
  const IdentityFormFields({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(
      _M.sectionPadding,
      _M.kycFormFieldsTop,
      _M.sectionPadding,
      _M.sectionPadding,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _M.kycFormFieldsGap,
      children: children,
    ),
  );
}
