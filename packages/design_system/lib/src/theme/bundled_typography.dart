import 'package:flutter/painting.dart';

/// D-048: resolve bundled family names once, without changing source metrics.
/// Outfit remains the Latin primary. Persian uses Kalameh (D-207, D-497):
/// Persian-aware resolvers select it as primary, and every other style falls
/// back to it for Persian runs and digits. Kalameh "Non English" has no Latin
/// glyphs; see [fallback] for Latin inside Persian text.
abstract final class BundledTypography {
  static const packagePrefix = 'packages/p2e_design_system/';
  static const outfitFamily = '${packagePrefix}Outfit';
  static const persianFamily = '${packagePrefix}Kalameh';
  static const vazirmatnFamily = '${packagePrefix}Vazirmatn';
  static const persianFallback = [persianFamily, vazirmatnFamily];

  /// For Persian styles built with [family]: Kalameh draws Persian; Latin runs
  /// fall to Vazirmatn, whose vertical metrics keep mixed lines at the token
  /// line height (Outfit adds about 2px there). Latin that Figma sets in Outfit
  /// (usernames with digits, codes, R9) uses an explicit Outfit style.
  static const fallback = [persianFamily, vazirmatnFamily, outfitFamily];

  /// [fallback] for a Persian style; Latin styles keep their previous
  /// resolution so English pixels do not change (D-048).
  static List<String>? fallbackFor({bool persian = false}) =>
      persian ? fallback : null;

  static String family({bool persian = false}) =>
      persian ? persianFamily : outfitFamily;

  static String _canonical(String name) {
    while (name.startsWith('$packagePrefix$packagePrefix')) {
      name = name.substring(packagePrefix.length);
    }
    return name;
  }

  /// Reconstruct rather than copyWith: Flutter retains the private `package`
  /// in copyWith, which would prefix an already-qualified fallback again.
  static TextStyle resolve(TextStyle style) => TextStyle(
    inherit: style.inherit,
    color: style.color,
    backgroundColor: style.backgroundColor,
    fontFamily: style.fontFamily == null ? null : _canonical(style.fontFamily!),
    fontFamilyFallback: {
      ...?style.fontFamilyFallback?.map(_canonical),
      persianFamily,
      vazirmatnFamily,
    }.toList(growable: false),
    fontSize: style.fontSize,
    fontWeight: style.fontWeight,
    fontStyle: style.fontStyle,
    letterSpacing: style.letterSpacing,
    wordSpacing: style.wordSpacing,
    textBaseline: style.textBaseline,
    height: style.height,
    leadingDistribution: style.leadingDistribution,
    locale: style.locale,
    foreground: style.foreground,
    background: style.background,
    shadows: style.shadows,
    fontFeatures: style.fontFeatures,
    // D-059: Outfit has real static faces. No variable-axis/faux-weight request.
    fontVariations: style.fontFamily?.endsWith('Outfit') == true
        ? style.fontVariations?.where((v) => v.axis != 'wght').toList()
        : style.fontVariations,
    decoration: style.decoration,
    decorationColor: style.decorationColor,
    decorationStyle: style.decorationStyle,
    decorationThickness: style.decorationThickness,
    debugLabel: style.debugLabel,
    overflow: style.overflow,
  );
}
