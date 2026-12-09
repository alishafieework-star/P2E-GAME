import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

/// Master "Text Field · Display name" (`20433:223191`), a Base Label Text
/// Field instance composed from L1 `AppTextField` (D-417).
class ProfileDisplayNameField extends StatelessWidget {
  const ProfileDisplayNameField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.help,
    required this.readOnly,
    required this.limit,
  });

  final TextEditingController controller;
  final String label, hint, help;
  final bool readOnly;
  final int limit;

  @override
  Widget build(BuildContext context) => AppTextField(
    elementId: 'account.edit.name',
    label: label,
    options: FieldInputOptions(
      presentation: FieldInputPresentation.labeled,
      controller: controller,
      hint: hint,
      supportingText: help,
      showSupportingIcon: false,
      readOnly: readOnly,
      textInputAction: TextInputAction.done,
      inputFormatters: [LengthLimitingTextInputFormatter(limit)],
      leading: const AssetAppIcon(
        AppIconId.person,
        style: AppIconStyle.outline,
      ),
    ),
  );
}

/// Master "Text Field · Username" (`20433:223192`): read-only, with the
/// Success Validation Indicator when the server verified the name (D-417).
class ProfileUsernameField extends StatefulWidget {
  const ProfileUsernameField({
    super.key,
    required this.label,
    required this.value,
    required this.help,
    this.status,
  });
  final String label, value, help;
  final String? status;

  @override
  State<ProfileUsernameField> createState() => _ProfileUsernameFieldState();
}

class _ProfileUsernameFieldState extends State<ProfileUsernameField> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(ProfileUsernameField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != widget.value) _controller.text = widget.value;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.status;
    return AppTextField(
      elementId: 'account.edit.username',
      label: widget.label,
      options: FieldInputOptions(
        presentation: FieldInputPresentation.labeled,
        controller: _controller,
        readOnly: true,
        supportingText: widget.help,
        showSupportingIcon: false,
        // PHYSICAL: usernames are Latin identifiers.
        textDirection: TextDirection.ltr,
        leading: const AccountSourceArtwork(
          SettingsAccountArtwork.editNumberSign,
        ),
        validationIndicator: status == null
            ? null
            : FieldValidationIndicator(
                label: status,
                tone: FieldIndicatorTone.success,
              ),
      ),
    );
  }
}
