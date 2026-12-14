import '../../theme/app_locale_profile.dart';

import 'package:flutter/material.dart';

import '../../identity/element_identity.dart';
import '../../identity/generated/design_source.g.dart';
import '../../theme/bundled_typography.dart';
import '../../theme/themed_role.dart';
import '../../tokens/generated/components/control_tokens.g.dart';
import '../../tokens/progress_brand.dart';

/// Heights for [AppProgressBar].
enum AppProgressHeight { sm, md, lg }

enum AppProgressPresentation { standard, reel }

/// Color tones for [AppProgressBar].
///
/// [brand] is the Master Progress Bar (19882:62): 6px track, Gradient/Brand
/// fill with rounded ends. It is additive; the other tones keep the legacy
/// flat fills until their call sites migrate (P4/FAM-04).
enum AppProgressTone { primary, emerald, amber, teal, purple, brand }

/// Semantic role mappings for [AppProgressBar] per brightness.
abstract final class _ProgressRoles {
  static ThemedRole fillFor(AppProgressTone tone) => switch (tone) {
    AppProgressTone.primary => const ThemedRole(
      dark: 'Primary/Pink',
      light: 'Primary/Pink',
    ),
    AppProgressTone.emerald => const ThemedRole(
      dark: 'Primary/Emerald',
      light: 'Primary/Emerald',
    ),
    AppProgressTone.amber => const ThemedRole(
      dark: 'On Surface/Emphasis',
      light: 'On Surface/Emphasis',
    ),
    AppProgressTone.teal => const ThemedRole(
      dark: 'Primary/Teal',
      light: 'Primary/Teal',
    ),
    AppProgressTone.purple => const ThemedRole(
      dark: 'Primary/Purple',
      light: 'Primary/Purple',
    ),
    // Unused for painting: brand draws ProgressBrandTokens' gradient.
    AppProgressTone.brand => const ThemedRole(
      dark: 'Action/Accent',
      light: 'Action/Accent',
    ),
  };

  static const track = ThemedRole(
    dark: 'Surface Container/Highest',
    light: 'Surface Container/High',
  );

  static const headerLabel = ThemedRole(
    dark: 'On Surface/Base',
    light: 'On Surface/Base',
  );

  static const trailingLabel = ThemedRole(
    dark: 'On Surface/Emphasis',
    light: 'On Surface/Emphasis',
  );

  static const footerLabel = ThemedRole(
    dark: 'On Surface/Muted',
    light: 'On Surface/Muted',
  );
}

/// Typography for [AppProgressBar].
abstract final class _ProgressText {
  static final header = BundledTypography.resolve(
    const TextStyle(
      fontFamily: 'Outfit',
      package: 'p2e_design_system',
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 16 / 12,
      letterSpacing: -0.3,
    ),
  );

  static final footer = BundledTypography.resolve(
    const TextStyle(
      fontFamily: 'Outfit',
      package: 'p2e_design_system',
      fontSize: 11,
      fontWeight: FontWeight.w400,
      height: 14 / 11,
      letterSpacing: -0.2,
    ),
  );
}

/// A directional progress bar with smooth animation and optional header/footer labels.
///
/// Implements Layer 1 Design System specifications from wireframes
/// (Figma nodes `1:7706`, `1:1981`, `1:4335`).
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    this.value,
    this.height = AppProgressHeight.md,
    this.presentation = AppProgressPresentation.standard,
    this.tone = AppProgressTone.primary,
    this.label,
    this.trailingLabel,
    this.minLabel,
    this.maxLabel,
    this.animated = true,
  }) : assert(
         presentation != AppProgressPresentation.reel ||
             (value != null &&
                 label == null &&
                 trailingLabel == null &&
                 minLabel == null &&
                 maxLabel == null &&
                 !animated),
         'The Reel track displays playback position without labels or animation.',
       );

  /// Identity contract v1.1 identifier.
  final String elementId;

  /// Optional route identity scope override.
  final UiRuntimeLocator? runtimeLocator;

  /// Progress fraction between `0.0` and `1.0`.
  /// If null, an indeterminate animation is displayed.
  final double? value;

  /// Height scale for the track.
  final AppProgressHeight height;
  final AppProgressPresentation presentation;

  /// Semantic tone of the progress fill.
  final AppProgressTone tone;

  /// Optional leading label displayed above the track.
  final String? label;

  /// Optional trailing label displayed above the track (e.g. "75%" or "3/5").
  final String? trailingLabel;

  /// Optional min label displayed below the track (e.g. "0").
  final String? minLabel;

  /// Optional max label displayed below the track (e.g. "100").
  final String? maxLabel;

  /// Whether progress value transitions animate smoothly.
  final bool animated;

  @override
  Widget build(BuildContext context) {
    final reel = presentation == AppProgressPresentation.reel;
    final brand = !reel && tone == AppProgressTone.brand;
    final persianLanguage = AppLocaleProfile.of(context).usesArabicScript;
    final trackHeight = reel
        ? ProgressBarTokens.reelHeight
        : brand
        ? ProgressBrandTokens.height
        : switch (height) {
            AppProgressHeight.sm => 6.0,
            AppProgressHeight.md => 8.0,
            AppProgressHeight.lg => 12.0,
          };
    final radius = reel ? ProgressBarTokens.reelRadius : trackHeight / 2;

    final fillColor = reel
        ? const ThemedRole(
            dark: 'Alpha/White',
            light: 'Alpha/White',
          ).resolve(context)
        : _ProgressRoles.fillFor(tone).resolve(context);
    final trackColor = reel
        ? fillColor.withValues(alpha: ProgressBarTokens.reelTrackOpacity)
        : _ProgressRoles.track.resolve(context);
    final isIndeterminate = value == null;

    final hasHeader = label != null || trailingLabel != null;
    final hasFooter = minLabel != null || maxLabel != null;

    final headerStyle = _ProgressText.header.copyWith(
      color: _ProgressRoles.headerLabel.resolve(context),
    );
    final trailingStyle = _ProgressText.header.copyWith(
      fontWeight: FontWeight.w600,
      color: _ProgressRoles.trailingLabel.resolve(context),
    );
    final footerStyle = _ProgressText.footer.copyWith(
      color: _ProgressRoles.footerLabel.resolve(context),
    );

    Widget buildTrack(double progress) {
      return ClipRRect(
        borderRadius: BorderRadiusDirectional.all(Radius.circular(radius))
            .resolve(Directionality.of(context)),
        child: Container(
          height: trackHeight,
          width: double.infinity,
          color: trackColor,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: progress.clamp(0.0, 1.0),
              child: brand
                  ? Container(
                      key: const ValueKey('progress-brand-fill'),
                      height: trackHeight,
                      decoration: BoxDecoration(
                        // PHYSICAL: Master Gradient/Brand is drawn left to
                        // right in both EN and FA frames (19882:40, 21032:113473).
                        gradient: const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: ProgressBrandTokens.gradientColors,
                          stops: ProgressBrandTokens.gradientStops,
                        ),
                        borderRadius: BorderRadius.circular(radius),
                      ),
                    )
                  : Container(height: trackHeight, color: fillColor),
            ),
          ),
        ),
      );
    }

    final Widget trackWidget;
    if (isIndeterminate) {
      trackWidget = _IndeterminateProgressBar(
        height: trackHeight,
        radius: radius,
        fillColor: fillColor,
        trackColor: trackColor,
      );
    } else if (animated) {
      trackWidget = TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: value!.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        builder: (context, val, _) => buildTrack(val),
      );
    } else {
      trackWidget = buildTrack(value!.clamp(0.0, 1.0));
    }

    final columnChildren = <Widget>[];

    if (hasHeader) {
      columnChildren.add(
        Padding(
          padding: const EdgeInsetsDirectional.only(bottom: 6.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (label != null)
                Text(label!, style: headerStyle, textAlign: TextAlign.start)
              else
                const SizedBox.shrink(),
              if (trailingLabel != null)
                Text(
                  trailingLabel!,
                  style: trailingStyle,
                  textAlign: TextAlign.end,
                ),
            ],
          ),
        ),
      );
    }

    columnChildren.add(trackWidget);

    if (hasFooter) {
      columnChildren.add(
        Padding(
          padding: const EdgeInsetsDirectional.only(top: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (minLabel != null)
                Text(minLabel!, style: footerStyle, textAlign: TextAlign.start)
              else
                const SizedBox.shrink(),
              if (maxLabel != null)
                Text(maxLabel!, style: footerStyle, textAlign: TextAlign.end),
            ],
          ),
        ),
      );
    }

    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'progress.bar',
      structureRef: 'progress.bar',
      fileKey: reel
          ? DesignSource.legacyGamesFileKey
          : brand
          ? DesignSource.masterFileKey
          : DesignSource.legacyLibraryFileKey,
      variantId: reel
          ? '19347:23898'
          : brand && value != null
          ? ProgressBrandTokens.variantId(
              percent: (value! * 100).round(),
              persian: persianLanguage,
            )
          : '1:7706',
      componentSetId: brand ? ProgressBrandTokens.setId : null,
      rawSetName: reel ? 'Video Progress' : 'Progress Bar',
      rawVariantName: reel
          ? 'Reel'
          : brand && value != null
          ? 'Value=${((value! * 100).round() / ProgressBrandTokens.valueStep).round() * ProgressBrandTokens.valueStep}, '
                'Language=${persianLanguage ? 'FA' : 'EN'}'
          : tone.name,
      variants: {
        if (!reel) 'height': height.name,
        if (!reel) 'tone': tone.name,
        'hasHeader': hasHeader.toString(),
        'hasFooter': hasFooter.toString(),
        'isIndeterminate': isIndeterminate.toString(),
        if (reel) 'presentation': presentation.name,
      },
      declared: {
        'value': value,
        'label': label,
        'trailingLabel': trailingLabel,
      },
      resolved: {'source': reel ? '19347:23898' : '1:7706', 'progress': value},
      status: brand && value != null ? 'final' : 'provisional',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: columnChildren,
      ),
    );
  }
}

class _IndeterminateProgressBar extends StatefulWidget {
  const _IndeterminateProgressBar({
    required this.height,
    required this.radius,
    required this.fillColor,
    required this.trackColor,
  });

  final double height;
  final double radius;
  final Color fillColor;
  final Color trackColor;

  @override
  State<_IndeterminateProgressBar> createState() =>
      _IndeterminateProgressBarState();
}

class _IndeterminateProgressBarState extends State<_IndeterminateProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final animValue = _controller.value;
        // Directional sliding span: from -0.3 to 1.0
        final startFactor = (animValue * 1.4 - 0.3).clamp(0.0, 1.0);
        final endFactor = (animValue * 1.4).clamp(0.0, 1.0);
        final widthFactor = (endFactor - startFactor).clamp(0.0, 1.0);

        return ClipRRect(
          borderRadius: BorderRadiusDirectional.all(
            Radius.circular(widget.radius),
          ).resolve(Directionality.of(context)),
          child: Container(
            height: widget.height,
            width: double.infinity,
            color: widget.trackColor,
            child: Align(
              alignment: AlignmentDirectional(-1.0 + startFactor * 2.0, 0.0),
              child: FractionallySizedBox(
                widthFactor: widthFactor,
                child: Container(
                  height: widget.height,
                  color: widget.fillColor,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
