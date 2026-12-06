import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../../shared/widgets/reveal_focused_field.dart';
import 'account_instance_identity.dart';

/// Single-owner Edit Bio instance; its caller owns the account-scoped draft.
class ProfileBioField extends StatefulWidget {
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
  State<ProfileBioField> createState() => _ProfileBioFieldState();
}

class _ProfileBioFieldState extends State<ProfileBioField> {
  final _focus = FocusNode();
  final _editor = GlobalKey<EditableTextState>();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final inputStyle = SettingsProfileInstanceText.bioInput(persian: persian)
        .copyWith(color: roles.onSurfaceEmphasis);
    return accountInstanceIdentity(
      context,
      elementId: widget.elementId,
      componentId: 'account.profile-bio',
      sourceNode: '23168:224780',
      rawName: 'Text Field · Bio',
      variants: {'readOnly': widget.readOnly.toString()},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SettingsProfileInstanceMetrics.bioGap,
        children: [
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: SettingsProfileInstanceMetrics.bioLabelPadding,
              ),
              child: Wrap(
                spacing: SettingsProfileInstanceMetrics.bioLabelGap,
                children: [
                  Text(
                    widget.label,
                    style: SettingsProfileInstanceText.bioLabel(
                      persian: persian,
                    ).copyWith(color: roles.onSurfaceEmphasis),
                  ),
                  Text(
                    widget.optionalLabel,
                    style: SettingsProfileInstanceText.bioOptional(
                      persian: persian,
                    ).copyWith(color: roles.color('On Surface/Muted')),
                  ),
                ],
              ),
            ),
          ),
          ListenableBuilder(
            listenable: Listenable.merge([_focus, widget.controller]),
            builder: (context, _) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: widget.readOnly
                  ? null
                  : () => _editor.currentState?.requestKeyboard(),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: roles.surfaceContainerBase,
                  borderRadius: BorderRadiusDirectional.circular(
                    SettingsProfileInstanceMetrics.bioInputRadius,
                  ),
                  border: Border.all(
                    width: SettingsProfileInstanceMetrics.bioInputBorder,
                    color: _focus.hasFocus
                        ? SettingsAccountInstanceColors.primary
                        : roles.color('Outline/Variant'),
                  ),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight:
                        SettingsProfileInstanceMetrics.bioInputMinimumHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(
                      SettingsProfileInstanceMetrics.bioInputPadding,
                    ),
                    child: Semantics(
                      label: widget.label,
                      child: Stack(
                        children: [
                          if (widget.controller.text.isEmpty)
                            ExcludeSemantics(
                              child: Text(
                                widget.hint,
                                style: inputStyle.copyWith(
                                  color: roles.color('On Surface/Muted'),
                                ),
                              ),
                            ),
                          EditableText(
                            key: _editor,
                            controller: widget.controller,
                            focusNode: _focus,
                            style: inputStyle,
                            cursorColor: SettingsAccountInstanceColors.primary,
                            backgroundCursorColor: roles.onSurfaceVariant,
                            selectionColor:
                                SettingsAccountInstanceColors.primaryContainer,
                            selectionControls:
                                materialTextSelectionHandleControls,
                            contextMenuBuilder: (context, state) =>
                                AdaptiveTextSelectionToolbar.editableText(
                                  editableTextState: state,
                                ),
                            readOnly: widget.readOnly,
                            maxLines: null,
                            keyboardType: TextInputType.multiline,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(widget.limit),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ).keepVisibleAboveKeyboard(),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: SettingsProfileInstanceMetrics.bioLabelPadding,
            ),
            child: Text(
              widget.counter,
              textDirection: TextDirection.ltr,
              textAlign: persian ? TextAlign.end : TextAlign.start,
              style: SettingsProfileInstanceText.bioCounter(persian: persian)
                  .copyWith(color: roles.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
