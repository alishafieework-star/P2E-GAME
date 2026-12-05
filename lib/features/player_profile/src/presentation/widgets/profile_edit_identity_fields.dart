import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:p2e_design_system/design_system.dart';

import 'account_instance_identity.dart';
import 'account_source_artwork.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;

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
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: 'account.edit.name',
      componentId: 'account.profile-display-name',
      sourceNode: '23168:224778',
      rawName: 'Text Field · Display Name',
      variants: {'readOnly': readOnly.toString()},
      child: _FieldFrame(
        label: label,
        help: help,
        child: _InputPlate(
          key: const ValueKey('account.edit.name.source-plate'),
          stroke: roles.color('Outline/Base'),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _M.bioGap,
            children: [
              ValueListenableBuilder(
                valueListenable: controller,
                builder: (_, value, _) => AssetAppIcon(
                  AppIconId.person,
                  style: AppIconStyle.outline,
                  size: _M.preferenceIcon,
                  color: value.text.isEmpty
                      ? roles.onSurfaceVariant
                      : roles.onSurfaceEmphasis,
                  decorative: true,
                ),
              ),
              Expanded(
                child: Semantics(
                  label: label,
                  child: TextField(
                    key: const ValueKey('account.edit.name.editor'),
                    controller: controller,
                    readOnly: readOnly,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [LengthLimitingTextInputFormatter(limit)],
                    style: _T
                        .gameTitle(persian: rtl)
                        .copyWith(color: roles.onSurfaceEmphasis),
                    cursorColor: SettingsAccountInstanceColors.primary,
                    decoration: InputDecoration.collapsed(
                      hintText: hint,
                      hintStyle: _T
                          .editHint(persian: rtl)
                          .copyWith(color: roles.onSurfaceMuted),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileUsernameField extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final readout = _T
        .gameTitle(persian: rtl)
        .copyWith(color: roles.onSurfaceEmphasis);
    final statusStyle = _T
        .inviteSection(persian: rtl)
        .copyWith(color: roles.onSurfaceEmphasis);
    final text = _InputPlate(
      key: const ValueKey('account.edit.username.source-plate'),
      stroke: roles.color('Outline/Variant'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _M.bioGap,
        children: [
          const AccountSourceArtwork(SettingsAccountArtwork.editNumberSign),
          Expanded(
            child: Semantics(
              label: label,
              child: SelectableText(
                value,
                textDirection: TextDirection.ltr,
                style: readout,
              ),
            ),
          ),
        ],
      ),
    );
    final flag = status == null
        ? null
        : _InputPlate(
            key: const ValueKey('account.edit.username.source-status'),
            stroke: roles.color('Outline/Variant'),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: _M.editValidationGap,
              children: [
                AssetAppIcon(
                  AppIconId.verified,
                  size: _M.editValidationGlyph,
                  color: roles.onSurfaceEmphasis,
                  decorative: true,
                ),
                Flexible(child: Text(status!, style: statusStyle)),
              ],
            ),
          );
    return accountInstanceIdentity(
      context,
      elementId: 'account.edit.username',
      componentId: 'account.profile-username',
      sourceNode: '23168:224779',
      rawName: 'Text Field · Username',
      variants: {
        'readOnly': 'true',
        'verified': (status != null).toString(),
        'hasOriginalLeadingArtwork': 'false',
      },
      child: _FieldFrame(
        label: label,
        help: help,
        child: flag == null
            ? text
            : LayoutBuilder(
                builder: (context, constraints) {
                  double widthOf(String value, TextStyle style) {
                    final painter = TextPainter(
                      text: TextSpan(text: value, style: style),
                      textDirection: Directionality.of(context),
                      textScaler: MediaQuery.textScalerOf(context),
                      maxLines: 1,
                    )..layout();
                    final result = painter.width;
                    painter.dispose();
                    return result;
                  }

                  final minimum =
                      widthOf(value, readout) +
                      widthOf(status!, statusStyle) +
                      4 * _M.bioInputPadding +
                      _M.preferenceIcon +
                      _M.editValidationGlyph +
                      _M.bioGap +
                      _M.editValidationGap +
                      _M.editFieldPairGap;
                  if (minimum > constraints.maxWidth) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: _M.editFieldPairGap,
                      children: [
                        text,
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: flag,
                        ),
                      ],
                    );
                  }
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: _M.editFieldPairGap,
                      children: [
                        Expanded(child: text),
                        flag,
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _FieldFrame extends StatelessWidget {
  const _FieldFrame({
    required this.label,
    required this.help,
    required this.child,
  });
  final String label, help;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    const indent = EdgeInsetsDirectional.symmetric(
      horizontal: _M.bioLabelPadding,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _M.bioGap,
      children: [
        ExcludeSemantics(
          child: Padding(
            padding: indent,
            child: Text(
              label,
              style: _T
                  .bioLabel(persian: rtl)
                  .copyWith(color: roles.onSurfaceEmphasis),
            ),
          ),
        ),
        child,
        Padding(
          padding: indent,
          child: Text(
            help,
            style: _T
                .inviteSection(persian: rtl)
                .copyWith(color: roles.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class _InputPlate extends StatelessWidget {
  const _InputPlate({super.key, required this.child, required this.stroke});
  final Widget child;
  final Color stroke;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: SkinTheme.of(context)
          .valuesFor(Brightness.dark)
          .surfaceContainerBase,
      borderRadius: BorderRadiusDirectional.circular(_M.bioInputRadius),
      border: Border.all(color: stroke, width: _M.bioInputBorder),
    ),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _M.editFieldMinimum),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(_M.bioInputPadding),
        child: child,
      ),
    ),
  );
}
