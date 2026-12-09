import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

enum SettingsPasswordLinkKind { forgot, twoStepForgot, resend, alternate }

enum SettingsPasswordPromptKind { resend, alternate }

/// Source-silent error treatment under D-261, using the shared source typeface.
class SettingsPasswordMessage extends StatelessWidget {
  const SettingsPasswordMessage({super.key, required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style:
        SettingsProfileInstanceText.passwordFloatingLabel(
          persian: Directionality.of(context) == TextDirection.rtl,
        ).copyWith(
          color: SkinTheme.of(context)
              .valuesFor(Theme.of(context).brightness)
              .onSurfaceBase,
        ),
  );
}

class SettingsPasswordPrompt extends StatelessWidget {
  const SettingsPasswordPrompt({
    super.key,
    required this.text,
    required this.kind,
  });
  final String text;
  final SettingsPasswordPromptKind kind;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return Text(
      text,
      style:
          (kind == SettingsPasswordPromptKind.resend
                  ? SettingsProfileInstanceText.passwordPromptMedium(
                      persian: persian,
                    )
                  : SettingsProfileInstanceText.passwordPromptSmall(
                      persian: persian,
                    ))
              .copyWith(color: roles.onSurfaceVariant),
    );
  }
}

class SettingsPasswordTextLink extends StatelessWidget {
  const SettingsPasswordTextLink({
    super.key,
    required this.elementId,
    required this.kind,
    required this.label,
    this.onPressed,
  });
  final String elementId, label;
  final SettingsPasswordLinkKind kind;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final medium = kind == SettingsPasswordLinkKind.resend;
    final style =
        (medium
                ? SettingsProfileInstanceText.passwordLinkMedium(
                    persian: persian,
                  )
                : SettingsProfileInstanceText.passwordLinkSmall(
                    persian: persian,
                  ))
            .copyWith(
              color: onPressed == null
                  ? roles.onSurfaceVariant
                  : SettingsAccountInstanceColors.primary,
            );
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.password-text-link',
      sourceNode: switch (kind) {
        SettingsPasswordLinkKind.forgot => '23168:229560',
        SettingsPasswordLinkKind.twoStepForgot => '23168:228481',
        SettingsPasswordLinkKind.resend => '23168:229697',
        SettingsPasswordLinkKind.alternate => '23168:229705',
      },
      rawName: 'Text Button',
      child: PressAction(
        onPressed: onPressed,
        style: ButtonStyle(
          padding: WidgetStatePropertyAll(
            EdgeInsetsDirectional.symmetric(
              horizontal: kind == SettingsPasswordLinkKind.alternate
                  ? SettingsProfileInstanceMetrics.passwordLinkSmallInset
                  : medium
                  ? SettingsProfileInstanceMetrics.bioLabelPadding
                  : SettingsProfileInstanceMetrics.bioGap,
              vertical: kind == SettingsPasswordLinkKind.alternate
                  ? 0
                  : SettingsProfileInstanceMetrics.bioLabelPadding,
            ),
          ),
          minimumSize: const WidgetStatePropertyAll(Size.zero),
          backgroundColor: const WidgetStatePropertyAll(
            SettingsProfileInstanceColors.passwordLinkBackground,
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadiusDirectional.circular(
                SettingsProfileInstanceMetrics.passwordLinkRadius,
              ),
            ),
          ),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(label, style: style),
      ),
    );
  }
}
