import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../../shared/widgets/reveal_focused_field.dart';

/// Master "Text Field · Bio" (`20433:223193`): a Multiline Base Label Text
/// Field with the Optional indicator and the counter as supporting text,
/// composed from L1 `AppTextField` (D-417).
class ProfileBioField extends StatelessWidget {
  const ProfileBioField({
    super.key,
    required this.elementId,
    required this.controller,
    required this.label,
    required this.optionalLabel,
    required this.hint,
    required this.counter,
    required this.limit,
    this.readOnly = false,
  });
  final String elementId, label, optionalLabel, hint, counter;
  final TextEditingController controller;
  final int limit;
  final bool readOnly;

  @override
  Widget build(BuildContext context) => AppTextField(
    elementId: elementId,
    label: label,
    options: FieldInputOptions(
      presentation: FieldInputPresentation.labeled,
      multiline: true,
      controller: controller,
      hint: hint,
      readOnly: readOnly,
      showRequirement: true,
      requirementLabels: FieldRequirementLabels(
        required: optionalLabel,
        optional: optionalLabel,
      ),
      supportingText: counter,
      showSupportingIcon: false,
      inputFormatters: [LengthLimitingTextInputFormatter(limit)],
    ),
  ).keepVisibleAboveKeyboard();
}
