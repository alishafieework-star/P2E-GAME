import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/auth_entry_tokens.g.dart';

/// The forgot-password link. Figma 18618:12990 also draws Remember me, which
/// D-486 removed.
class PasswordActionRow extends StatelessWidget {
  const PasswordActionRow({
    super.key,
    required this.forgotLabel,
    required this.enabled,
    required this.onForgot,
  });
  final String forgotLabel;
  final bool enabled;
  final VoidCallback onForgot;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: TextButton(
        style: TextButton.styleFrom(
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          foregroundColor: roles.actionAccent,
          textStyle: AuthTextTokens.byName['English/Baseline/Label-Small'],
          padding: EdgeInsetsDirectional.zero,
        ),
        onPressed: enabled ? onForgot : null,
        child: Text(forgotLabel),
      ),
    );
  }
}
