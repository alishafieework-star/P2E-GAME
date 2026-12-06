import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../../shared/widgets/reveal_focused_field.dart';
import 'account_instance_identity.dart';
import 'account_source_artwork.dart';

enum SettingsPasswordKind { current, twoStepCurrent, newPassword, confirmation }

/// Source-owned native editor, consistent with the existing ProfileBioField.
class SettingsPasswordField extends StatefulWidget {
  const SettingsPasswordField({
    super.key,
    required this.elementId,
    required this.kind,
    required this.controller,
    required this.label,
    required this.hint,
    required this.showLabel,
    required this.hideLabel,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.limit,
  });
  final String elementId, label, hint, showLabel, hideLabel;
  final SettingsPasswordKind kind;
  final TextEditingController controller;
  final bool enabled;
  final int? limit;
  final ValueChanged<String>? onChanged, onSubmitted;
  @override
  State<SettingsPasswordField> createState() => _SettingsPasswordFieldState();
}

class _SettingsPasswordFieldState extends State<SettingsPasswordField> {
  final _focus = FocusNode();
  bool _obscured = true;
  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.controller, _focus]),
    builder: (context, _) {
      final roles = SkinTheme.of(context)
          .valuesFor(Theme.of(context).brightness);
      final persian = Directionality.of(context) == TextDirection.rtl;
      final floating = _focus.hasFocus || widget.controller.text.isNotEmpty;
      final current =
          widget.kind == SettingsPasswordKind.current ||
          widget.kind == SettingsPasswordKind.twoStepCurrent;
      final inputStyle = SettingsProfileInstanceText.passwordInput(
        persian: persian,
      ).copyWith(color: roles.onSurfaceEmphasis);
      return accountInstanceIdentity(
        context,
        elementId: widget.elementId,
        componentId: 'account.password-field',
        sourceNode: widget.kind == SettingsPasswordKind.twoStepCurrent
            ? (floating ? '23168:228526' : '23168:228475')
            : current
            ? (floating ? '23168:229603' : '23168:229554')
            : widget.kind == SettingsPasswordKind.newPassword
            ? '23168:229745'
            : '23168:229746',
        rawName: 'Password Field Container',
        variants: {'kind': widget.kind.name},
        child: GestureDetector(
          onTap: widget.enabled ? _focus.requestFocus : null,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: current
                  ? roles.surfaceContainerHigh
                  : roles.surfaceContainerBase,
              borderRadius: BorderRadiusDirectional.circular(
                SettingsProfileInstanceMetrics.passwordFieldRadius,
              ),
              border: Border.all(
                width: SettingsProfileInstanceMetrics.passwordFieldStroke,
                color: _focus.hasFocus
                    ? roles.color('Outline/Base')
                    : roles.color('Outline/Variant'),
              ),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight:
                    SettingsProfileInstanceMetrics.passwordFieldMinimumHeight,
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal:
                      SettingsProfileInstanceMetrics.passwordFieldPaddingInline,
                  vertical: floating
                      ? SettingsProfileInstanceMetrics
                            .passwordFieldFloatingPaddingBlock
                      : SettingsProfileInstanceMetrics
                            .passwordFieldPaddingBlock,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: floating
                                  ? SettingsProfileInstanceMetrics
                                        .passwordFloatingLabelHeight
                                  : SettingsProfileInstanceMetrics
                                        .passwordLabelHeight,
                            ),
                            child: Align(
                              heightFactor: 1,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                widget.label,
                                style:
                                    (floating
                                            ? SettingsProfileInstanceText.passwordFloatingLabel(
                                                persian: persian,
                                              )
                                            : SettingsProfileInstanceText.passwordLabel(
                                                persian: persian,
                                              ))
                                        .copyWith(
                                          color: floating
                                              ? roles.onSurfaceVariant
                                              : roles.onSurfaceBase,
                                        ),
                              ),
                            ),
                          ),
                          Offstage(
                            offstage: !floating,
                            child: Semantics(
                              label: widget.label,
                              child: Stack(
                                alignment: AlignmentDirectional.centerStart,
                                children: [
                                  if (widget.controller.text.isEmpty)
                                    ExcludeSemantics(
                                      child: Text(
                                        widget.hint,
                                        style: inputStyle.copyWith(
                                          color: roles.onSurfaceMuted,
                                        ),
                                      ),
                                    ),
                                  EditableText(
                                    key: ValueKey('${widget.elementId}.editor'),
                                    controller: widget.controller,
                                    focusNode: _focus,
                                    style: inputStyle,
                                    cursorColor: roles.onSurfaceEmphasis,
                                    backgroundCursorColor:
                                        roles.onSurfaceVariant,
                                    obscureText: _obscured,
                                    enableSuggestions: false,
                                    autocorrect: false,
                                    readOnly: !widget.enabled,
                                    selectionColor:
                                        SettingsAccountInstanceColors
                                            .primaryContainer,
                                    selectionControls:
                                        materialTextSelectionHandleControls,
                                    contextMenuBuilder: (context, state) =>
                                        AdaptiveTextSelectionToolbar.editableText(
                                          editableTextState: state,
                                        ),
                                    inputFormatters: [
                                      if (widget.limit != null)
                                        LengthLimitingTextInputFormatter(
                                          widget.limit,
                                        ),
                                    ],
                                    keyboardType: TextInputType.visiblePassword,
                                    textInputAction:
                                        widget.kind ==
                                            SettingsPasswordKind.newPassword
                                        ? TextInputAction.next
                                        : TextInputAction.done,
                                    // PHYSICAL: passwords retain LTR editing regardless of UI locale.
                                    textDirection: TextDirection.ltr,
                                    onSubmitted: widget.onSubmitted,
                                    onChanged: (value) {
                                      ControlFeedback.emit(
                                        context,
                                        ControlFeedbackEvent.textEdit,
                                      );
                                      widget.onChanged?.call(value);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox.square(
                      dimension: SettingsProfileInstanceMetrics
                          .passwordVisibilityTarget,
                      child: Semantics(
                        label: _obscured ? widget.showLabel : widget.hideLabel,
                        button: true,
                        child: TextButton(
                          onPressed: widget.enabled
                              ? () {
                                  ControlFeedback.emit(
                                    context,
                                    ControlFeedbackEvent.activation,
                                  );
                                  setState(() => _obscured = !_obscured);
                                }
                              : null,
                          style: const ButtonStyle(
                            padding: WidgetStatePropertyAll(
                              EdgeInsetsDirectional.zero,
                            ),
                            minimumSize: WidgetStatePropertyAll(Size.zero),
                          ),
                          child: ExcludeSemantics(
                            child: AccountSourceArtwork(
                              !_obscured ||
                                      (_focus.hasFocus &&
                                          widget.controller.text.isEmpty)
                                  ? SettingsAccountArtwork.passwordEyeOff
                                  : SettingsAccountArtwork.passwordEye,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ).keepVisibleAboveKeyboard();
    },
  );
}
