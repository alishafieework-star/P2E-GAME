import 'package:flutter/material.dart';

import '../../icons/app_icon.dart';
import '../../identity/element_identity.dart';
import '../../identity/generated/design_source.g.dart';
import '../../theme/bundled_typography.dart';
import '../../theme/skin_theme.dart';
import '../../tokens/field_status_tokens.dart';

/// Master Text Field state that owns a Trailing Status.
enum AppFieldStatusTone { success, error }

/// The Master Base Text Field "Trailing Status" badge (D-406).
///
/// It sits in [FieldInputOptions.trailing]. The label is display-ready text
/// from the caller. Success uses Green/500 and the `check` Fill glyph; Error
/// uses Rose/500 and `release_alert`. The fill is the tone at 10%.
class AppFieldStatus extends StatelessWidget {
  const AppFieldStatus({
    super.key,
    required this.elementId,
    required this.label,
    required this.tone,
    this.runtimeLocator,
  }) : assert(label != '');

  final String elementId, label;
  final AppFieldStatusTone tone;
  final UiRuntimeLocator? runtimeLocator;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final success = tone == AppFieldStatusTone.success;
    final role = success
        ? FieldStatusTokens.successRole
        : FieldStatusTokens.errorRole;
    final color = roles.color(role);
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'field.trailing-status',
      structureRef: 'field.trailing-status',
      fileKey: DesignSource.masterFileKey,
      variantId: switch ((success, persian)) {
        (true, false) => '18563:6478',
        (false, false) => '18563:6508',
        (true, true) => '21056:776',
        (false, true) => '21056:801',
      },
      componentSetId: '18562:5887',
      rawSetName: 'Base Text Field',
      rawVariantName:
          'State=${success ? 'Success' : 'Error'}, '
          'Language=${persian ? 'FA' : 'EN'}',
      variants: {'tone': tone.name},
      declared: const {},
      resolved: {'role': role},
      status: 'final',
      child: Semantics(
        container: true,
        label: label,
        excludeSemantics: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color.withValues(alpha: FieldStatusTokens.fillAlpha),
            borderRadius: const BorderRadiusDirectional.all(
              Radius.circular(FieldStatusTokens.radius),
            ),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: FieldStatusTokens.paddingHorizontal,
              vertical: FieldStatusTokens.paddingVertical,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: FieldStatusTokens.iconSlot,
                  child: Center(
                    child: AssetAppIcon(
                      success ? AppIconId.check : AppIconId.releaseAlert,
                      size: FieldStatusTokens.iconGlyph,
                      color: color,
                    ),
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: BundledTypography.family(persian: persian),
                    fontFamilyFallback: BundledTypography.fallbackFor(
                      persian: persian,
                    ),
                    fontSize: FieldStatusTokens.labelSize,
                    fontWeight: FontWeight.w500,
                    height:
                        FieldStatusTokens.labelLine /
                        FieldStatusTokens.labelSize,
                    letterSpacing: persian
                        ? 0
                        : FieldStatusTokens.labelTrackingEn,
                    color: color,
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
