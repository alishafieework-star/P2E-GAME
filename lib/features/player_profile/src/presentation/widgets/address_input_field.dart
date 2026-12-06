import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../../shared/widgets/reveal_focused_field.dart';
import 'account_instance_identity.dart';
import 'account_source_artwork.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;

enum AddressInputKind { address, plaque, unit, postalCode }

class AddressInputField extends StatefulWidget {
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
  State<AddressInputField> createState() => _AddressInputFieldState();
}

class _AddressInputFieldState extends State<AddressInputField> {
  final _focus = FocusNode();
  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final multiline = widget.kind == AddressInputKind.address;
    final id = switch (widget.kind) {
      AddressInputKind.postalCode => 'postal-code',
      _ => widget.kind.name,
    };
    return accountInstanceIdentity(
      context,
      elementId: 'account.address.$id',
      componentId: 'account.address-input',
      sourceNode: widget.details
          ? switch (widget.kind) {
              AddressInputKind.address => '23168:227377',
              AddressInputKind.plaque => '23168:227379',
              AddressInputKind.unit => '23168:227380',
              AddressInputKind.postalCode => '23168:227381',
            }
          : switch (widget.kind) {
              AddressInputKind.address => '23168:227402',
              AddressInputKind.plaque => '23168:227404',
              AddressInputKind.unit => '23168:227405',
              AddressInputKind.postalCode => '23168:227406',
            },
      rawName: 'Field',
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
                      .bioLabel(persian: persian)
                      .copyWith(color: roles.onSurfaceEmphasis),
                ),
                Text(
                  widget.requiredLabel,
                  style: _T
                      .bioOptional(persian: persian)
                      .copyWith(color: roles.onSurfaceMuted),
                ),
              ],
            ),
          ),
          ListenableBuilder(
            listenable: Listenable.merge([_focus, widget.controller]),
            builder: (context, _) => GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: widget.readOnly ? null : _focus.requestFocus,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: roles.surfaceContainerBase,
                  borderRadius: BorderRadiusDirectional.circular(
                    _M.bioInputRadius,
                  ),
                  border: Border.all(
                    // D-309: empty Focused uses the existing2px stroke token;
                    // Default/Written preserve the original1.5px source width.
                    width:
                        widget.error == null &&
                            _focus.hasFocus &&
                            widget.controller.text.isEmpty
                        ? _M.passwordFieldStroke
                        : _M.bioInputBorder,
                    strokeAlign: BorderSide.strokeAlignCenter,
                    color: widget.error != null
                        ? roles.rose500
                        : _focus.hasFocus
                        ? widget.controller.text.isEmpty
                              ? roles.outlineBase
                              : SettingsAccountInstanceColors.primary
                        : widget.controller.text.isEmpty
                        ? roles.outlineVariant
                        : roles.outlineBase,
                  ),
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: multiline ? _M.bioInputMinimumHeight : 0,
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(
                      _M.bioInputPadding,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: _M.bioGap,
                      children: [
                        AccountSourceArtwork(switch (widget.kind) {
                          AddressInputKind.address =>
                            SettingsAccountArtwork.addressLocation,
                          AddressInputKind.postalCode =>
                            SettingsAccountArtwork.addressPostal,
                          _ => SettingsAccountArtwork.addressBuilding,
                        }),
                        Expanded(
                          child: Semantics(
                            label: widget.label,
                            child: Stack(
                              children: [
                                if (widget.controller.text.isEmpty)
                                  ExcludeSemantics(
                                    child: Text(
                                      widget.hint,
                                      style: _T
                                          .bioInput(persian: persian)
                                          .copyWith(
                                            color: roles.onSurfaceMuted,
                                          ),
                                    ),
                                  ),
                                EditableText(
                                  key: ValueKey('account.address.$id.editable'),
                                  controller: widget.controller,
                                  focusNode: _focus,
                                  // D-309: Written is the source Baseline/Body-Large;
                                  // the empty placeholder keeps Muted/Body-Large.
                                  style:
                                      (widget.controller.text.isEmpty
                                              ? _T.bioInput(persian: persian)
                                              : SettingsAccountInstanceText.statValue(
                                                  persian: persian,
                                                ))
                                          .copyWith(
                                            color: roles.onSurfaceEmphasis,
                                          ),
                                  cursorColor:
                                      SettingsAccountInstanceColors.primary,
                                  backgroundCursorColor: roles.onSurfaceMuted,
                                  selectionColor: SettingsAccountInstanceColors
                                      .primaryContainer,
                                  readOnly: widget.readOnly,
                                  maxLines: multiline ? null : 1,
                                  keyboardType: multiline
                                      ? TextInputType.streetAddress
                                      : TextInputType.number,
                                  textInputAction: multiline
                                      ? TextInputAction.newline
                                      : TextInputAction.next,
                                  textDirection: multiline
                                      ? Directionality.of(context)
                                      : TextDirection.ltr,
                                  selectionControls:
                                      materialTextSelectionHandleControls,
                                  contextMenuBuilder: (context, state) =>
                                      AdaptiveTextSelectionToolbar.editableText(
                                        editableTextState: state,
                                      ),
                                  inputFormatters: [
                                    LengthLimitingTextInputFormatter(
                                      multiline
                                          ? 500
                                          : widget.kind ==
                                                AddressInputKind.postalCode
                                          ? 16
                                          : 32,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        // The source reserves a1px Multiline Height column plus
                        // the existing12px Row gap, even though it has no paint.
                        if (multiline)
                          const SizedBox(
                            width: SettingsAccountInstanceMetrics.dividerExtent,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ).keepVisibleAboveKeyboard(),
          if (widget.error case final message?)
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: _T
                    .bioCounter(persian: persian)
                    .copyWith(color: roles.rose500),
              ),
            ),
        ],
      ),
    );
  }
}
