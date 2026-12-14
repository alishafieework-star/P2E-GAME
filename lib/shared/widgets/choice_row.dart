import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/choice_row_tokens.dart';
import 'package:p2e_design_system/design_system.dart';

/// Master Choice Row (`20604:175`): icon tile, title with an optional Medium
/// badge, subtitle and a Radio; Selected adds the Palette/Primary stroke.
///
/// Presentational (L2, D-435): used by KYC document choices (player_profile)
/// and the Shop delivery recipient. Text and artwork arrive from the caller;
/// the badge is the L1 `AppBadge` and the mark is the L1 `AppRadioMark`.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.elementId,
    required this.title,
    required this.subtitle,
    required this.artwork,
    required this.selected,
    this.badgeLabel,
    this.onPressed,
    this.runtimeLocator,
  });

  final String elementId, title, subtitle;
  final AppIcon artwork;
  final bool selected;
  final String? badgeLabel;
  final VoidCallback? onPressed;
  final UiRuntimeLocator? runtimeLocator;

  @override
  Widget build(BuildContext context) {
    final persian = AppLocaleProfile.of(context).usesArabicScript;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    TextStyle text(
      double size,
      double line,
      FontWeight weight,
      double tracking,
      Color color,
    ) => BundledTypography.resolve(
      TextStyle(
        fontFamily: BundledTypography.family(persian: persian),
        fontFamilyFallback: BundledTypography.fallbackFor(persian: persian),
        fontSize: size,
        height: line / size,
        fontWeight: weight,
        letterSpacing: persian ? null : tracking,
        color: color,
        decoration: TextDecoration.none,
      ),
    );
    final row = Container(
      padding: const EdgeInsetsDirectional.all(ChoiceRowTokens.padding),
      decoration: BoxDecoration(
        color: roles.color('Surface Container/High'),
        border: selected
            ? Border.all(
                color: roles.color('Palette/Primary'),
                width: ChoiceRowTokens.selectedStroke,
              )
            : null,
        borderRadius: BorderRadiusDirectional.circular(ChoiceRowTokens.radius),
      ),
      child: Row(
        spacing: ChoiceRowTokens.gap,
        children: [
          Container(
            width: ChoiceRowTokens.tile,
            height: ChoiceRowTokens.tile,
            alignment: AlignmentDirectional.center,
            decoration: BoxDecoration(
              color: roles.color('Surface Container/Highest'),
              borderRadius: BorderRadiusDirectional.circular(
                ChoiceRowTokens.tileRadius,
              ),
            ),
            child: IconTheme.merge(
              data: IconThemeData(
                size: ChoiceRowTokens.icon,
                color: roles.color('On Surface/Emphasis'),
              ),
              child: artwork.forControl(AppIconStyle.outline),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: ChoiceRowTokens.textGap(persian: persian),
              children: [
                Wrap(
                  spacing: ChoiceRowTokens.titleBadgeGap,
                  runSpacing: ChoiceRowTokens.textGap(persian: persian),
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      title,
                      style: text(
                        ChoiceRowTokens.titleSize,
                        ChoiceRowTokens.titleLine,
                        FontWeight.w600,
                        ChoiceRowTokens.titleTracking,
                        roles.color('On Surface/Emphasis'),
                      ),
                    ),
                    if (badgeLabel case final badge?)
                      AppBadge(
                        elementId: '$elementId.badge',
                        label: badge,
                        size: BadgeSize.medium,
                        appearance: BadgeAppearance.tonal,
                      ),
                  ],
                ),
                Text(
                  subtitle,
                  style: text(
                    ChoiceRowTokens.subtitleSize,
                    ChoiceRowTokens.subtitleLine(persian: persian),
                    FontWeight.w500,
                    ChoiceRowTokens.subtitleTracking,
                    roles.color('On Surface/Variant'),
                  ),
                ),
              ],
            ),
          ),
          AppRadioMark(elementId: '$elementId.mark', selected: selected),
        ],
      ),
    );
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'choice.row',
      structureRef: 'choice.row',
      fileKey: DesignSource.masterFileKey,
      variantId: switch ((selected, persian)) {
        (false, false) => '20604:135',
        (true, false) => '20604:156',
        (false, true) => '21059:885',
        (true, true) => '21059:896',
      },
      componentSetId: '20604:175',
      rawSetName: 'Choice Row',
      rawVariantName:
          'State=${selected ? 'Selected' : 'Default'}, '
          'Language=${persian ? 'FA' : 'EN'}',
      variants: {
        'state': selected ? 'selected' : 'default',
        'showBadge': (badgeLabel != null).toString(),
      },
      resolved: const {},
      declared: const {},
      child: Semantics(
        container: true,
        checked: selected,
        inMutuallyExclusiveGroup: true,
        enabled: onPressed != null,
        label: [title, ?badgeLabel, subtitle].join(', '),
        onTap: onPressed,
        child: ExcludeSemantics(
          child: PressAction(
            onPressed: onPressed,
            pressedScale: ButtonMotion.rowPressedScale,
            style: const ButtonStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.zero),
              minimumSize: WidgetStatePropertyAll(Size.zero),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: row,
          ),
        ),
      ),
    );
  }
}
