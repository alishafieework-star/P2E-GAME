import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../password_rules.dart';

import 'package:mygame_p2e/shared/tokens/generated/auth_entry_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/journey_figma_tokens.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';

/// Strength meter and the four rules under Set a New Password.
class PasswordStrength extends StatelessWidget {
  const PasswordStrength({
    super.key,
    required this.password,
    required this.strengthLabel,
    required this.level,
    required this.longLabel,
    required this.numberLabel,
    required this.caseLabel,
    required this.symbolLabel,
  });

  final String password, strengthLabel, level;
  final String longLabel, numberLabel, caseLabel, symbolLabel;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final display = PasswordRules.level(password);
    final idle = roles.color('Outline/Variant');
    final levelColor = switch (display) {
      1 => HtmlJourneyTokens.jlRose,
      2 => const Color(0xFFFE9A00), // OVERRIDE(O-001): HTML --amber.
      3 => HtmlJourneyTokens.splashGradientMid,
      4 => HtmlJourneyTokens.success,
      _ => idle,
    };
    // The met-rule checks stay one fixed green (HTML ICON_OK), never the
    // level color.
    final metColor = HtmlJourneyTokens.success;
    final rules = [
      (PasswordRules.longEnough(password), longLabel),
      // Figma order (EN 20433:178591, FA 21061:3950): length, case, number,
      // symbol.
      (PasswordRules.hasMixedCase(password), caseLabel),
      (PasswordRules.hasNumber(password), numberLabel),
      (PasswordRules.hasSymbol(password), symbolLabel),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Figma Password Power `20433:178907`: the four-level bar first, then
        // the label row, 8px from the sides and 14px from the top and bottom.
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: JourneyFigmaTokens.powerInsetH,
            vertical: JourneyFigmaTokens.powerInsetV,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  for (var index = 0; index < 4; index++) ...[
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: index < display ? levelColor : idle,
                          borderRadius: BorderRadius.all(
                            Radius.circular(AuthEntryTokens.amountUnitGap),
                          ),
                        ),
                        child: SizedBox(height: AuthEntryTokens.amountUnitGap),
                      ),
                    ),
                    if (index < 3)
                      SizedBox(width: AuthEntryTokens.amountUnitGap),
                  ],
                ],
              ),
              const SizedBox(height: JourneyFigmaTokens.powerGap),
              Row(
                children: [
                  Text(
                    strengthLabel,
                    style: AuthTextTokens.byName['English/Muted/Label-Small']!
                        .copyWith(color: roles.color('On Surface/Variant')),
                  ),
                  const Spacer(),
                  if (display > 0)
                    Text(
                      level,
                      style: AuthTextTokens
                          .byName['English/Baseline/Label-Small']!
                          .copyWith(color: levelColor),
                    ),
                ],
              ),
            ],
          ),
        ),
        // Master Password Creation Checklist `20433:178923`: a Surface
        // Container/Base card (radius 16, 12x10) holding the four rules as a
        // 2x2 grid with 8px gaps (D-452).
        DecoratedBox(
          decoration: BoxDecoration(
            color: roles.color('Surface Container/Base'),
            borderRadius: const BorderRadius.all(
              Radius.circular(AuthEntryTokens.pillRadius),
            ),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AuthEntryMasterTokens.formGap,
              vertical: AuthEntryTokens.dividerGap,
            ),
            child: Column(
              children: [
                for (var row = 0; row < 2; row++) ...[
                  if (row > 0) SizedBox(height: AuthEntryTokens.fieldGap),
                  Row(
                    children: [
                      for (var col = 0; col < 2; col++) ...[
                        if (col > 0) SizedBox(width: AuthEntryTokens.fieldGap),
                        Expanded(
                          child: _Rule(
                            met: rules[row * 2 + col].$1,
                            label: rules[row * 2 + col].$2,
                            roles: roles,
                            metColor: metColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule({
    required this.met,
    required this.label,
    required this.roles,
    required this.metColor,
  });

  final bool met;
  final String label;
  final SkinRoleValues roles;
  final Color metColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (met)
          AssetAppIcon(
            AppIconId.check,
            size: AuthEntryTokens.crownSize,
            color: metColor,
            semanticLabel: label,
          )
        else
          SizedBox.square(
            dimension: AuthEntryTokens.crownSize,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: roles.color('Outline/Base'),
                  width: AuthEntryTokens.bodyStroke,
                ),
              ),
            ),
          ),
        const SizedBox(width: AuthEntryTokens.pillGap),
        Expanded(
          child: Text(
            label,
            maxLines: 2,
            style: AuthTextTokens.byName['English/Muted/Label-Small']!.copyWith(
              // Master Label-Small (Variant) is Medium 500.
              fontWeight: FontWeight.w500,
              fontVariations: const [FontVariation('wght', 500)],
              color: met
                  ? roles.color('On Surface/Emphasis')
                  : roles.color('On Surface/Base'),
            ),
          ),
        ),
      ],
    );
  }
}
