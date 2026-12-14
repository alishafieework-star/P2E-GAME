import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/stat_verify_tokens.dart';
import 'package:p2e_design_system/design_system.dart';

export 'package:mygame_p2e/shared/tokens/stat_verify_tokens.dart'
    show VerifyStatusKind;

/// Master Verify Status (`20604:196`): identity verification pill for Not
/// verified, In review, Verified and Rejected.
///
/// Presentational (L2): the localized label arrives from the caller. Icons use
/// the nearest registered glyphs (the registry has no hourglass, shield-check,
/// info or cancel glyph yet). Additive: `AccountStatus`,
/// `AccountMenuStatusView` and the shop verify page migrate separately.
class VerifyStatus extends StatelessWidget {
  const VerifyStatus({
    super.key,
    required this.elementId,
    required this.status,
    required this.label,
    this.runtimeLocator,
  }) : assert(label != '');

  final String elementId, label;
  final VerifyStatusKind status;
  final UiRuntimeLocator? runtimeLocator;

  static const _ids = {
    VerifyStatusKind.notVerified: ('20604:176', '21058:74530'),
    VerifyStatusKind.inReview: ('20604:181', '21058:74534'),
    VerifyStatusKind.verified: ('20604:186', '21058:74538'),
    VerifyStatusKind.rejected: ('20604:191', '21058:74542'),
  };

  static const _raw = {
    VerifyStatusKind.notVerified: 'Not verified',
    VerifyStatusKind.inReview: 'In review',
    VerifyStatusKind.verified: 'Verified',
    VerifyStatusKind.rejected: 'Rejected',
  };

  static AppIconId _glyph(VerifyStatusKind kind) => switch (kind) {
    VerifyStatusKind.notVerified => AppIconId.warning,
    VerifyStatusKind.inReview => AppIconId.timer,
    VerifyStatusKind.verified => AppIconId.verified,
    VerifyStatusKind.rejected => AppIconId.close,
  };

  @override
  Widget build(BuildContext context) {
    final persian = AppLocaleProfile.of(context).usesArabicScript;
    final ink = VerifyStatusTokens.ink(status);
    final (enId, faId) = _ids[status]!;
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'verify.status',
      structureRef: 'verify.status',
      fileKey: DesignSource.masterFileKey,
      variantId: persian ? faId : enId,
      componentSetId: '20604:196',
      rawSetName: 'Verify Status',
      rawVariantName:
          'Status=${_raw[status]}, Language=${persian ? 'FA' : 'EN'}',
      variants: {'status': status.name},
      resolved: const {},
      declared: const {},
      child: MergeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: ink.withValues(alpha: VerifyStatusTokens.containerAlpha),
            borderRadius: const BorderRadius.all(
              Radius.circular(VerifyStatusTokens.radius),
            ),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: VerifyStatusTokens.paddingHorizontal,
              vertical: VerifyStatusTokens.paddingVertical,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: VerifyStatusTokens.gap,
              children: [
                AssetAppIcon(
                  _glyph(status),
                  style: AppIconStyle.outline,
                  size: VerifyStatusTokens.icon,
                  color: ink,
                  decorative: true,
                ),
                Text(
                  label,
                  key: const ValueKey('verify-label'),
                  style: BundledTypography.resolve(
                    TextStyle(
                      fontFamily: BundledTypography.family(persian: persian),
                      fontFamilyFallback: BundledTypography.fallbackFor(
                        persian: persian,
                      ),
                      fontSize: VerifyStatusTokens.fontSize,
                      fontWeight: FontWeight.w600,
                      height:
                          VerifyStatusTokens.line(persian: persian) /
                          VerifyStatusTokens.fontSize,
                      letterSpacing: VerifyStatusTokens.tracking(
                        persian: persian,
                      ),
                      color: ink,
                      decoration: TextDecoration.none,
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
