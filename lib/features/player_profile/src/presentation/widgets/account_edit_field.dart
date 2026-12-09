import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../../shared/widgets/reveal_focused_field.dart';

import '../account_reference_pages.dart';
import 'account_chrome.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';

typedef _T = AccountMenuTokens;

/// The profile prototype has external labels and a multiline Bio surface.
class AccountEditField extends StatefulWidget {
  const AccountEditField({
    super.key,
    required this.elementId,
    required this.label,
    required this.controller,
    this.hint,
    this.note,
    this.limit,
    this.readOnly = false,
    this.multiline = false,
    this.textDirection,
  });

  final String elementId, label;
  final TextEditingController controller;
  final String? hint, note;
  final int? limit;
  final bool readOnly, multiline;
  final TextDirection? textDirection;

  @override
  State<AccountEditField> createState() => _AccountEditFieldState();
}

class _AccountEditFieldState extends State<AccountEditField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final emphasis = roles.color('On Surface/Emphasis');
    final base = roles.color('On Surface/Base');
    final muted = roles.color('On Surface/Variant');
    final style = detailText(context, _T.bodySize, color: emphasis);
    final hint = widget.hint;
    final limit = widget.limit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _T.sectionGap,
      children: [
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: detailText(
              context,
              _T.detailSize,
              color: base,
              weight: FontWeight.w700,
            ),
          ),
        ),
        AccountControlIdentity(
          elementId: widget.elementId,
          kind: widget.multiline ? 'textarea' : 'field',
          child: ListenableBuilder(
            listenable: Listenable.merge([_focus, widget.controller]),
            builder: (context, _) => DecoratedBox(
              decoration: BoxDecoration(
                color: roles.surfaceContainerBase,
                borderRadius: BorderRadiusDirectional.circular(_T.cardPadding),
                border: Border.all(
                  color: _focus.hasFocus
                      ? _T.languageInk
                      : roles.color('Outline/Variant'),
                  width: _T.editInputBorder,
                ),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: widget.multiline
                      ? _T.editBioHeight
                      : _T.editInputHeight,
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: _T.cardPadding,
                    vertical: _T.topInset,
                  ),
                  child: Semantics(
                    label: widget.label,
                    child: Stack(
                      children: [
                        if (hint != null && widget.controller.text.isEmpty)
                          ExcludeSemantics(
                            child: Text(
                              hint,
                              style: style.copyWith(color: muted),
                            ),
                          ),
                        EditableText(
                          controller: widget.controller,
                          focusNode: _focus,
                          style: style,
                          cursorColor: _T.languageInk,
                          backgroundCursorColor: muted,
                          selectionColor: _T.languageFill,
                          selectionControls:
                              materialTextSelectionHandleControls,
                          contextMenuBuilder: (context, state) =>
                              AdaptiveTextSelectionToolbar.editableText(
                                editableTextState: state,
                              ),
                          readOnly: widget.readOnly,
                          textDirection: widget.textDirection,
                          maxLines: widget.multiline ? null : 1,
                          keyboardType: widget.multiline
                              ? TextInputType.multiline
                              : TextInputType.text,
                          inputFormatters: [
                            if (limit != null)
                              LengthLimitingTextInputFormatter(limit),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ).keepVisibleAboveKeyboard(),
        ),
        if (widget.note case final note?)
          Text(note, style: detailText(context, _T.badgeSize, color: muted)),
      ],
    );
  }
}
