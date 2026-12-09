import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/details_card_tokens.dart';
import 'package:p2e_design_system/design_system.dart';

/// Master Bottom CTA (`21056:320`): a secondary and a primary button in one
/// bar. The secondary keeps its own width and the primary fills the rest; the
/// directional row mirrors the pair in RTL.
///
/// Presentational (L2): callers pass the buttons (for example `AppButton`).
/// When text is enlarged the secondary may shrink so the pair still fits a
/// compact width; at 1.0 it keeps its own width as in Master.
class BottomCta extends StatelessWidget {
  const BottomCta({
    super.key,
    required this.elementId,
    required this.primary,
    this.secondary,
    this.runtimeLocator,
  });

  final String elementId;
  final Widget primary;
  final Widget? secondary;
  final UiRuntimeLocator? runtimeLocator;

  @override
  Widget build(BuildContext context) {
    final persian = Localizations.maybeLocaleOf(context)?.languageCode == 'fa';
    final enlarged = MediaQuery.textScalerOf(context).scale(1) > 1;
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'bottom.cta',
      structureRef: 'bottom.cta',
      fileKey: DesignSource.masterFileKey,
      variantId: persian ? '21056:291' : '19856:37751',
      componentSetId: '21056:320',
      rawSetName: 'Bottom CTA',
      rawVariantName: 'Language=${persian ? 'FA' : 'EN'}',
      variants: {'secondary': '${secondary != null}'},
      resolved: const {},
      declared: const {},
      child: Padding(
        padding: const EdgeInsetsDirectional.all(BottomCtaTokens.padding),
        child: Row(
          spacing: BottomCtaTokens.gap,
          children: [
            if (secondary case final secondary?)
              enlarged ? Flexible(child: secondary) : secondary,
            Expanded(child: primary),
          ],
        ),
      ),
    );
  }
}
