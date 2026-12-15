import 'package:flutter/material.dart';

import '../../identity/element_identity.dart';
import '../../identity/generated/design_source.g.dart';
import '../../theme/bundled_typography.dart';
import '../../theme/skin_theme.dart';

/// Page title with an optional subtitle, under the app bar.
///
/// Master Page Header `21056:26` (EN `19866:51565`, FA `21056:2`), P4/FAM-16
/// CR-07. Title notes and subtitle note/status are optional trailing parts,
/// each preceded by the Master "·" divider. Dynamic text comes from callers.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.elementId,
    required this.title,
    this.titleNote,
    this.subtitle,
    this.subtitleNote,
    this.subtitleStatus,
    this.subtitleHighlight,
    this.runtimeLocator,
  }) : assert(title != ''),
       assert(
         subtitle != null || (subtitleNote == null && subtitleStatus == null),
         'Subtitle note and status need a subtitle.',
       );

  final String elementId;
  final String title;
  final String? titleNote, subtitle, subtitleNote, subtitleStatus;

  /// Part of [subtitle] set one weight heavier in the Persian (FA) variant
  /// (Master FA Page Header `21061:3786`); ignored when it is not found.
  final String? subtitleHighlight;
  final UiRuntimeLocator? runtimeLocator;

  static const _divider = '·';

  List<InlineSpan> _subtitleSpans(bool persian) {
    final text = subtitle!;
    final mark = subtitleHighlight;
    final at = persian && mark != null && mark.isNotEmpty
        ? text.indexOf(mark)
        : -1;
    if (at < 0) return [TextSpan(text: text)];
    return [
      TextSpan(text: text.substring(0, at)),
      TextSpan(
        text: mark,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      TextSpan(text: text.substring(at + mark!.length)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final colors = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final family = BundledTypography.family(persian: persian);
    final titleStyle = TextStyle(
      fontFamily: family,
      fontFamilyFallback: BundledTypography.fallbackFor(persian: persian),
      fontSize: 24,
      fontWeight: FontWeight.w600,
      height: 30 / 24,
      letterSpacing: persian ? 0 : -0.96,
      color: colors.color('On Surface/Emphasis'),
    );
    final subtitleStyle = TextStyle(
      fontFamily: family,
      fontFamilyFallback: BundledTypography.fallbackFor(persian: persian),
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: (persian ? 24 : 20) / 16,
      letterSpacing: persian ? 0 : -0.64,
      color: colors.color('On Surface/Base'),
    );
    final hasSubtitle = subtitle != null && subtitle!.isNotEmpty;
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'header.page',
      structureRef: 'header.page',
      fileKey: DesignSource.masterFileKey,
      variantId: persian ? '21056:2' : '19866:51565',
      componentSetId: '21056:26',
      rawSetName: 'Page Header',
      rawVariantName: 'Language=${persian ? 'FA' : 'EN'}',
      variants: {
        'subtitle': hasSubtitle ? 'visible' : 'hidden',
        'titleNote': titleNote == null ? 'hidden' : 'visible',
      },
      declared: const {},
      resolved: const {'status': 'final'},
      status: 'final',
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 24,
          vertical: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          // Master Page Header is a fill-width container (402 in a 402 frame),
          // so a loose parent never shrinks it to its text (D-410).
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: title),
                  if (titleNote != null && titleNote!.isNotEmpty)
                    TextSpan(text: ' $_divider $titleNote'),
                ],
              ),
              key: const ValueKey('page-header-title'),
              style: titleStyle,
            ),
            if (hasSubtitle)
              Text.rich(
                TextSpan(
                  children: [
                    ..._subtitleSpans(persian),
                    if (subtitleNote != null && subtitleNote!.isNotEmpty)
                      TextSpan(text: ' $_divider $subtitleNote'),
                    if (subtitleStatus != null && subtitleStatus!.isNotEmpty)
                      TextSpan(text: ' $_divider $subtitleStatus'),
                  ],
                ),
                key: const ValueKey('page-header-subtitle'),
                style: subtitleStyle,
              ),
          ],
        ),
      ),
    );
  }
}
