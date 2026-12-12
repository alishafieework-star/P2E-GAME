import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/auth_entry_tokens.g.dart';
import 'package:p2e_design_system/design_system.dart';

/// "Sign in with a code instead" (D-464). Provisional: Master has no frame for
/// code sign-in (R-151). It follows the forgot-password link style so it adds
/// no new visual value.
class CodeSignInAction extends StatelessWidget {
  const CodeSignInAction({
    super.key,
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        key: const ValueKey('auth.password.code-sign-in'),
        style: TextButton.styleFrom(
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          foregroundColor: roles.actionAccent,
          textStyle: AuthTextTokens.byName['English/Baseline/Label-Small'],
          padding: EdgeInsetsDirectional.zero,
        ),
        onPressed: enabled ? onPressed : null,
        child: Text(label),
      ),
    );
  }
}
