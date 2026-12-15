import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/auth_entry_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/journey_figma_tokens.dart';
import 'package:p2e_design_system/design_system.dart';

/// "Why am I seeing this ad?" (Figma `20433:182095`, FA `21061:6570`): a title,
/// one card with a row per reason separated by hairlines, and a tonal button.
/// The reasons are server text (D-240); the icons follow the row index.
class HomeWhyAdSheet extends StatelessWidget {
  const HomeWhyAdSheet({
    super.key,
    required this.title,
    required this.paragraphs,
    required this.confirmLabel,
    required this.onConfirm,
  });

  final String title, confirmLabel;
  final List<String> paragraphs;
  final VoidCallback onConfirm;

  /// Megaphone and lock are not in the icon registry yet (E-171); the nearest
  /// registry glyphs stand in until the designer adds them.
  static const _icons = [
    AppIconId.releaseAlert,
    AppIconId.stadiaController,
    AppIconId.visibilityOff,
    AppIconId.star,
  ];

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final ink = roles.color('On Surface/Emphasis');
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: AuthTextTokens.byName['English/Variant/Title-Small']!.copyWith(
            color: ink,
            fontSize: JourneyFigmaTokens.streakTitle,
            height:
                JourneyFigmaTokens.streakTitleLine /
                JourneyFigmaTokens.streakTitle,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: JourneyFigmaTokens.whyAdGap),
        ClipRRect(
          borderRadius: const BorderRadiusDirectional.all(
            Radius.circular(JourneyFigmaTokens.streakTileRadius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: JourneyFigmaTokens.whyAdHairline,
            children: [
              for (final (i, paragraph) in paragraphs.indexed)
                ColoredBox(
                  color: roles.color('Surface Container/High'),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: JourneyFigmaTokens.whyAdPadH,
                      vertical: JourneyFigmaTokens.whyAdPadV,
                    ),
                    child: Row(
                      spacing: JourneyFigmaTokens.whyAdIconGap,
                      children: [
                        AssetAppIcon(
                          _icons[i % _icons.length],
                          style: AppIconStyle.outline,
                          size: JourneyFigmaTokens.streakGlyph,
                          color: roles.color('Action/Accent'),
                        ),
                        Expanded(
                          child: Text(
                            paragraph,
                            style: AuthTextTokens
                                .byName['English/Baseline/Label-Small']!
                                .copyWith(
                                  color: ink,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: JourneyFigmaTokens.whyAdGap),
        AppButton(
          elementId: 'home.why-ad.confirm',
          family: AppButtonFamily.fill,
          type: AppButtonType.tonal,
          label: confirmLabel,
          onPressed: onConfirm,
        ),
      ],
    );
  }
}
