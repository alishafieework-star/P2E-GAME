import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../../shared/formatting/digits.dart';
import '../../../../../shared/widgets/reveal_focused_field.dart';
import 'account_instance_identity.dart';
import 'account_source_artwork.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;

enum IdentityFormFieldKind { firstName, lastName, documentNumber, birthDate }

/// Source Base Label field is distinct from AppTextField's floating-label body.
/// Like the existing address field, a Layer3 plate owns source anatomy around
/// a native editor. No generic DS master is restyled for this instance.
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
  final _ownedFocus = FocusNode();
  FocusNode get _focus => widget.focusNode ?? _ownedFocus;
  @override
  void dispose() {
    _ownedFocus.dispose();
    super.dispose();
  }

  String get _id => switch (widget.kind) {
    IdentityFormFieldKind.firstName => 'first-name',
    IdentityFormFieldKind.lastName => 'last-name',
    IdentityFormFieldKind.documentNumber => 'document-number',
    IdentityFormFieldKind.birthDate => 'birth-date',
  };
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final date = widget.kind == IdentityFormFieldKind.birthDate;
    final number = widget.kind == IdentityFormFieldKind.documentNumber;
    final icon = switch (widget.kind) {
      IdentityFormFieldKind.firstName ||
      IdentityFormFieldKind.lastName => SettingsAccountArtwork.kycNameFieldIcon,
      IdentityFormFieldKind.documentNumber =>
        SettingsAccountArtwork.kycIdFieldIcon,
      IdentityFormFieldKind.birthDate =>
        SettingsAccountArtwork.kycBirthFieldIcon,
    };
    final message = widget.error ?? widget.support;
    return accountInstanceIdentity(
      context,
      elementId: 'account.identity.$_id',
      componentId: 'account.identity-form-field',
      sourceNode: switch (widget.kind) {
        IdentityFormFieldKind.firstName => '23168:227252',
        IdentityFormFieldKind.lastName => '23168:227253',
        IdentityFormFieldKind.documentNumber => '23168:227269',
        IdentityFormFieldKind.birthDate => '23168:227270',
      },
      rawName: 'Base Label Text Field',
      variants: {'kind': widget.kind.name},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _M.bioGap,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: _M.bioLabelPadding,
            ),
            child: Wrap(
              spacing: _M.bioLabelGap,
              children: [
                Text(
                  widget.label,
                  style: _T
                      .bioLabel(persian: rtl)
                      .copyWith(color: roles.onSurfaceEmphasis),
                ),
                Text(
                  widget.requiredLabel,
                  style: _T
                      .kycFieldRequired(persian: rtl)
                      .copyWith(color: roles.onSurfaceMuted),
                ),
              ],
            ),
          ),
          ListenableBuilder(
            listenable: Listenable.merge([_focus, widget.controller]),
            builder: (context, _) => GestureDetector(
              key: ValueKey('account.identity.$_id.plate'),
              behavior: HitTestBehavior.opaque,
              onTap: widget.readOnly
                  ? null
                  : date
                  ? widget.onDate
                  : _focus.requestFocus,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: roles.surfaceContainerBase,
                  borderRadius: BorderRadiusDirectional.circular(
                    _M.bioInputRadius,
                  ),
                  border: Border.all(
                    color: widget.error != null
                        ? roles.rose500
                        : _focus.hasFocus
                        ? SettingsAccountInstanceColors.primary
                        : roles.outlineBase,
                    width: _M.kycFieldStroke,
                    strokeAlign: BorderSide.strokeAlignCenter,
                  ),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: _M.kycFieldHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(
                      _M.kycFieldPadding,
                    ),
                    child: Row(
                      spacing: _M.bioGap,
                      children: [
                        AccountSourceArtwork(
                          _focus.hasFocus &&
                                  icon ==
                                      SettingsAccountArtwork.kycNameFieldIcon
                              ? SettingsAccountArtwork.kycNameFieldFocused
                              : icon,
                        ),
                        Expanded(
                          child: date
                              ? Semantics(
                                  button: true,
                                  label: widget.label,
                                  value: widget.controller.text,
                                  enabled:
                                      !widget.readOnly && widget.onDate != null,
                                  onTap: widget.readOnly ? null : widget.onDate,
                                  child: ExcludeSemantics(
                                    child: Text(
                                      widget.controller.text,
                                      textDirection: TextDirection.ltr,
                                      style: _T
                                          .kycFieldValue(persian: rtl)
                                          .copyWith(
                                            color: roles.onSurfaceEmphasis,
                                          ),
                                    ),
                                  ),
                                )
                              : Semantics(
                                  label: widget.label,
                                  child: EditableText(
                                    key: ValueKey(
                                      'account.identity.$_id.editor',
                                    ),
                                    controller: widget.controller,
                                    focusNode: _focus,
                                    style: _T
                                        .kycFieldValue(persian: rtl)
                                        .copyWith(
                                          color: roles.onSurfaceEmphasis,
                                        ),
                                    cursorColor:
                                        SettingsAccountInstanceColors.primary,
                                    backgroundCursorColor: roles.onSurfaceMuted,
                                    selectionColor:
                                        SettingsAccountInstanceColors
                                            .primaryContainer,
                                    readOnly: widget.readOnly,
                                    keyboardType: number
                                        ? TextInputType.number
                                        : TextInputType.name,
                                    textInputAction:
                                        widget.kind ==
                                            IdentityFormFieldKind.lastName
                                        ? TextInputAction.done
                                        : TextInputAction.next,
                                    textCapitalization: number
                                        ? TextCapitalization.none
                                        : TextCapitalization.words,
                                    textDirection: number
                                        ? TextDirection.ltr
                                        : Directionality.of(context),
                                    autocorrect: false,
                                    enableSuggestions: false,
                                    enableIMEPersonalizedLearning: false,
                                    selectionControls:
                                        materialTextSelectionHandleControls,
                                    contextMenuBuilder: (context, state) =>
                                        AdaptiveTextSelectionToolbar.editableText(
                                          editableTextState: state,
                                        ),
                                    inputFormatters: [
                                      if (number) _IdentityDigits(),
                                      if (number)
                                        FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(
                                        widget.limit,
                                      ),
                                    ],
                                    onChanged: widget.onChanged,
                                    // The owner chooses the next field/sheet;
                                    // avoid EditableText moving focus twice.
                                    onEditingComplete: () {},
                                    onSubmitted: (_) =>
                                        widget.onSubmitted?.call(),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ).keepVisibleAboveKeyboard(),
          if (message != null)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: _M.bioLabelPadding,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _M.kycFieldSupportGap,
                children: [
                  const AccountSourceArtwork(
                    SettingsAccountArtwork.kycFieldSupport,
                  ),
                  Expanded(
                    child: Text(
                      message,
                      style: _T
                          .kycBodyMedium(persian: rtl)
                          .copyWith(
                            color: widget.error == null
                                ? roles.onSurfaceVariant
                                : roles.rose500,
                          ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _IdentityDigits extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: normalizeDigits(newValue.text));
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
