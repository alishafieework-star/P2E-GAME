import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'account_instance_identity.dart';
import 'account_source_artwork.dart';

/// Source OTP support bar reuses the canonical error support tokens, not a
/// locally chosen error palette. Its original18px SVG remains unmodified.
class DeletionCodeMessage extends StatelessWidget {
  const DeletionCodeMessage({super.key, required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    final spec = FieldSpec.lookup(
      FieldFamily.textField,
      FieldVisualState.error,
      Theme.of(context).brightness,
    ).withSkin(SkinTheme.of(context));
    return accountInstanceIdentity(
      context,
      elementId: 'account.deletion.code.error',
      componentId: 'account.deletion-code-message',
      sourceNode: '23168:176913',
      rawName: 'Supporting Text Container (Optional)',
      child: Semantics(
        liveRegion: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: spec.color('support'),
            borderRadius: BorderRadiusDirectional.circular(
              spec.number('support', 'cornerRadius'),
            ),
          ),
          child: Padding(
            padding: spec.padding('support'),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AccountSourceArtwork(
                  SettingsAccountArtwork.deletionError,
                ),
                SizedBox(width: spec.number('support', 'itemSpacing')),
                Expanded(
                  child: Text(
                    text,
                    style: spec.textStyle(
                      'supportText',
                      persian: Directionality.of(context) == TextDirection.rtl,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
