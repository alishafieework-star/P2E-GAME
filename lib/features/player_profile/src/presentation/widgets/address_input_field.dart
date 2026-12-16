import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../../shared/widgets/reveal_focused_field.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

enum AddressInputKind { address, plaque, unit, postalCode }

/// Master "Field · Address/Plaque/Unit/Postal code" (`20619:196212`..),
/// Base Label Text Field instances composed from L1 `AppTextField` (D-417).
class AddressInputField extends StatelessWidget {
  const AddressInputField({
    super.key,
    required this.kind,
    required this.label,
    required this.requiredLabel,
    required this.hint,
    required this.controller,
    this.readOnly = false,
    this.error,
    this.details = false,
  });
  final AddressInputKind kind;
  final String label, requiredLabel, hint;
  final String? error;
  final TextEditingController controller;
  final bool readOnly;
  final bool details;

  @override
  Widget build(BuildContext context) {
    final multiline = kind == AddressInputKind.address;
    final id = switch (kind) {
      AddressInputKind.postalCode => 'postal-code',
      _ => kind.name,
    };
    final message = error;
    return AppTextField(
      elementId: 'account.address.$id',
      label: label,
      options: FieldInputOptions(
        presentation: FieldInputPresentation.labeled,
        multiline: multiline,
        controller: controller,
        hint: hint,
        readOnly: readOnly,
        requirement: FieldRequirement.required,
        showRequirement: true,
        requirementLabels: FieldRequirementLabels(
          required: requiredLabel,
          optional: requiredLabel,
        ),
        feedback: message == null
            ? const FieldFeedback.neutral()
            : FieldFeedback.error(message),
        keyboardType: multiline
            ? TextInputType.streetAddress
            : TextInputType.number,
        textInputAction: multiline
            ? TextInputAction.newline
            : TextInputAction.next,
        // PHYSICAL: plaque, unit and postal code are LTR digits.
        textDirection: multiline ? null : TextDirection.ltr,
        // In RTL the digits sit at the start of the field, next to the icon.
        textAlign: !multiline && Directionality.of(context) == TextDirection.rtl
            ? TextAlign.end
            : TextAlign.start,
        inputFormatters: [
          LengthLimitingTextInputFormatter(
            multiline
                ? 500
                : kind == AddressInputKind.postalCode
                ? 16
                : 32,
          ),
        ],
        leading: AccountSourceArtwork(switch (kind) {
          AddressInputKind.address => SettingsAccountArtwork.addressLocation,
          AddressInputKind.postalCode => SettingsAccountArtwork.addressPostal,
          _ => SettingsAccountArtwork.addressBuilding,
        }),
      ),
    ).keepVisibleAboveKeyboard();
  }
}
