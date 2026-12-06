import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../../shared/widgets/reveal_focused_field.dart';
import 'account_instance_identity.dart';
import 'account_source_artwork.dart';

enum SettingsOtpUsage { password, accountDeletion }

/// Layer 2 recovery composition: existing DS cells share the available width
/// as in 23168:229693/229719; one native editor owns input and accessibility.
class SettingsPasswordOtp extends StatefulWidget {
  const SettingsPasswordOtp({
    super.key,
    required this.elementId,
    required this.label,
    required this.controller,
    required this.focusNode,
    required this.formatter,
    required this.phone,
    required this.enabled,
    this.onChanged,
    this.validation = FieldValidation.neutral,
    this.usage = SettingsOtpUsage.password,
  });
  final String elementId, label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final TextInputFormatter formatter;
  final bool phone, enabled;
  final ValueChanged<String>? onChanged;
  final FieldValidation validation;
  final SettingsOtpUsage usage;

  @override
  State<SettingsPasswordOtp> createState() => _SettingsPasswordOtpState();
}

class _SettingsPasswordOtpState extends State<SettingsPasswordOtp> {
  final _editor = GlobalKey<EditableTextState>();

  void _openKeyboard() => _editor.currentState?.requestKeyboard();

  @override
  Widget build(BuildContext context) {
    final SettingsPasswordOtp(
      :elementId,
      :label,
      :controller,
      :focusNode,
      :formatter,
      :phone,
      :enabled,
      :onChanged,
      :validation,
      :usage,
    ) = widget;
    return ListenableBuilder(
      listenable: Listenable.merge([controller, focusNode]),
      builder: (context, _) {
        final roles = SkinTheme.of(context)
            .valuesFor(Theme.of(context).brightness);
        final text = controller.text.characters.toList();
        final active = focusNode.hasFocus
            ? controller.selection.extentOffset.clamp(0, 5)
            : -1;
        final spec = FieldSpec.lookup(
          FieldFamily.otp,
          FieldVisualState.written,
          Theme.of(context).brightness,
        ).withSkin(SkinTheme.of(context));
        FieldSpec cellSpec(int i) {
          final cell = FieldSpec.lookup(
            FieldFamily.otp,
            FieldStateMapper.otp(
              active: active == i,
              populated: i < text.length,
              validation: validation,
            ),
            Theme.of(context).brightness,
          );
          if (usage != SettingsOtpUsage.accountDeletion ||
              validation != FieldValidation.error) {
            return cell.withSkin(SkinTheme.of(context));
          }
          // D-319: source229307/176882 keeps Outline/Variant on error cells.
          // Reuse the Written stroke binding while retaining the Error text and
          // geometry. This instance composition does not restyle the DS master.
          return FieldSpec({
            ...cell.data,
            'parts': {
              ...(cell.data['parts'] as Map<String, dynamic>),
              'body': {
                ...cell.part('body')!,
                'strokes': spec.part('body')!['strokes'],
              },
            },
          }, cell.brightness).withSkin(SkinTheme.of(context));
        }

        return accountInstanceIdentity(
          context,
          elementId: elementId,
          componentId: usage == SettingsOtpUsage.accountDeletion
              ? 'account.deletion-otp'
              : 'account.password-otp',
          sourceNode: usage == SettingsOtpUsage.accountDeletion
              ? validation == FieldValidation.error
                    ? '23168:229307'
                    : text.isEmpty
                    ? '23168:229255'
                    : '23168:229281'
              : phone
              ? '23168:229719'
              : '23168:229693',
          rawName: 'OTP Field',
          child: LayoutBuilder(
            builder: (context, bounds) {
              void point(Offset position) {
                final width =
                    (bounds.maxWidth -
                        SettingsProfileInstanceMetrics.passwordOtpDividerWidth -
                        SettingsProfileInstanceMetrics.passwordOtpGap * 6) /
                    6;
                var x = position.dx;
                if (x > width + SettingsProfileInstanceMetrics.passwordOtpGap) {
                  x -=
                      SettingsProfileInstanceMetrics.passwordOtpDividerWidth +
                      SettingsProfileInstanceMetrics.passwordOtpGap;
                }
                final index =
                    (x /
                            (width +
                                SettingsProfileInstanceMetrics.passwordOtpGap))
                        .floor()
                        .clamp(text.isEmpty ? 0 : 1, text.length);
                controller.selection = TextSelection.collapsed(offset: index);
              }

              return Semantics(
                label: label,
                textField: true,
                enabled: enabled,
                onTap: enabled ? _openKeyboard : null,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: enabled
                      ? (event) => point(event.localPosition)
                      : null,
                  onTap: enabled ? _openKeyboard : null,
                  child: Stack(
                    children: [
                      ExcludeSemantics(
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Row(
                            spacing:
                                SettingsProfileInstanceMetrics.passwordOtpGap,
                            children: [
                              for (var i = 0; i < 6; i++) ...[
                                if (i == 1)
                                  SizedBox(
                                    height: SettingsAccountArtwork
                                        .passwordOtpDivider
                                        .height,
                                    width: SettingsProfileInstanceMetrics
                                        .passwordOtpDividerWidth,
                                    child: OverflowBox(
                                      minWidth: SettingsAccountArtwork
                                          .passwordOtpDivider
                                          .width,
                                      maxWidth: SettingsAccountArtwork
                                          .passwordOtpDivider
                                          .width,
                                      minHeight: SettingsAccountArtwork
                                          .passwordOtpDivider
                                          .height,
                                      maxHeight: SettingsAccountArtwork
                                          .passwordOtpDivider
                                          .height,
                                      child: const AccountSourceArtwork(
                                        SettingsAccountArtwork
                                            .passwordOtpDivider,
                                      ),
                                    ),
                                  ),
                                Expanded(
                                  child: AppOtpCell(
                                    spec: cellSpec(i),
                                    value: i < text.length ? text[i] : '',
                                    index: i,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: Opacity(
                            opacity: 0,
                            alwaysIncludeSemantics: true,
                            child: KeyedSubtree(
                              key: ValueKey('$elementId.editor'),
                              child: EditableText(
                                key: _editor,
                                controller: controller,
                                focusNode: focusNode,
                                style: spec.textStyle('otpText'),
                                cursorColor: roles.onSurfaceEmphasis,
                                backgroundCursorColor: roles.onSurfaceVariant,
                                readOnly: !enabled,
                                autocorrect: false,
                                enableSuggestions: false,
                                keyboardType: TextInputType.text,
                                autofillHints: const [
                                  AutofillHints.oneTimeCode,
                                ],
                                inputFormatters: [
                                  formatter,
                                  LengthLimitingTextInputFormatter(6),
                                ],
                                // PHYSICAL: prefixed codes retain LTR cell and edit order.
                                textDirection: TextDirection.ltr,
                                onChanged: (value) {
                                  ControlFeedback.emit(
                                    context,
                                    ControlFeedbackEvent.textEdit,
                                  );
                                  onChanged?.call(value);
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ).keepVisibleAboveKeyboard();
      },
    );
  }
}
