import 'package:flutter/material.dart';

import '../../identity/element_identity.dart';
import '../../identity/generated/design_source.g.dart';
import '../../theme/skin_theme.dart';
import '../../tokens/generated/collection_tokens.g.dart';

/// Look of [AppPageIndicator]. [legacy] keeps the detached Pagination dots.
/// [pager] follows Master Pager Dots `20490:43` (6px dots, 20x6 active pill)
/// and [tourStep] / [tourStepCompact] follow Master Tour Step Dot
/// `20027:285` (4px bars: Done and Active accent, Next Surface Container/High).
/// Opt-in until call sites migrate in separate Before/After PRs (P4/FAM-13).
/// Tour bars are 4px strokes with round caps: the caps reach 2px past each
/// slot, as in the Master SVG (a 20 slot draws 24 wide), D-403.
/// [stepWizard] follows Master Step Wizard `20632:203392` (D-438): the same
/// Tour Step Dot bars stretched to equal slots across the available width
/// (gap 6, 2..6 steps); Done and Current accent, Next Surface Container/High.
/// The row follows the reading direction, so FA fills from the right.
/// [timer] follows Master Pagination Bar `20433:179992`: 4px bars, the active
/// one 32 wide with a primary fill of [AppPageIndicator.progress] (the slide's
/// elapsed share), the others 16 wide, all Surface Container/Highest, gap 4.
enum AppPageIndicatorStyle {
  legacy,
  timer,
  pager,
  tourStep,
  tourStepCompact,
  stepWizard,
}

/// Master Step Wizard variant ids by `steps-current` (EN, FA).
const _stepWizardEn = {
  '2-1': '20632:203192',
  '2-2': '20632:203197',
  '3-1': '20632:203202',
  '3-2': '20632:203209',
  '3-3': '20632:203216',
  '4-1': '20632:203223',
  '4-2': '20632:203232',
  '4-3': '20632:203241',
  '4-4': '20632:203250',
  '5-1': '20632:203259',
  '5-2': '20632:203270',
  '5-3': '20632:203281',
  '5-4': '20632:203292',
  '5-5': '20632:203303',
  '6-1': '20632:203314',
  '6-2': '20632:203327',
  '6-3': '20632:203340',
  '6-4': '20632:203353',
  '6-5': '20632:203366',
  '6-6': '20632:203379',
};
const _stepWizardFa = {
  '2-1': '21056:321',
  '2-2': '21056:324',
  '3-1': '21056:327',
  '3-2': '21056:331',
  '3-3': '21056:335',
  '4-1': '21056:339',
  '4-2': '21056:344',
  '4-3': '21056:349',
  '4-4': '21056:354',
  '5-1': '21056:359',
  '5-2': '21056:365',
  '5-3': '21056:371',
  '5-4': '21056:377',
  '5-5': '21056:383',
  '6-1': '21056:389',
  '6-2': '21056:396',
  '6-3': '21056:403',
  '6-4': '21056:410',
  '6-5': '21056:417',
  '6-6': '21056:424',
};

/// Provisional page dots. The shelf owns paging.
/// Source: detached Pagination 18457:13149 (D-101, D-102, R-100).
class AppPageIndicator extends StatelessWidget {
  const AppPageIndicator({
    super.key,
    required this.elementId,
    required this.count,
    required this.index,
    this.semanticLabel,
    this.runtimeLocator,
    this.style = AppPageIndicatorStyle.legacy,
    this.animate = false,
    this.animationStyle,
    this.progress = 0,
  }) : assert(count >= 1),
       assert(progress >= 0 && progress <= 1),
       assert(animationStyle == null || animate),
       assert(
         !animate ||
             (style != AppPageIndicatorStyle.legacy &&
                 style != AppPageIndicatorStyle.timer),
       ),
       assert(
         style != AppPageIndicatorStyle.stepWizard ||
             (count >= 2 && count <= 6),
         'Master Step Wizard has Steps=2..6 only',
       ),
       assert(index >= 0 && index < count),
       assert(semanticLabel == null || semanticLabel != '');

  final String elementId;
  final int count, index;
  final String? semanticLabel;
  final UiRuntimeLocator? runtimeLocator;
  final AppPageIndicatorStyle style;

  /// Elapsed share of the active slide, 0..1. Only the [timer] style paints it.
  final double progress;

  /// Engineering motion (D-135 HTML journey, D-403): a step change eases the
  /// bar width and colour over `CollectionMotion.tourStepDuration`. Reduced motion jumps.
  final bool animate;

  /// Optional motion override for [animate] (Flutter `AnimationStyle`): a host
  /// flow with its own approved timing keeps it (D-439, onboarding D-135/D-138).
  /// Unset fields use `CollectionMotion.tourStepDuration` / `tourStepCurve`.
  final AnimationStyle? animationStyle;

  Widget _buildTimer(BuildContext context) {
    final colors = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness);
    final track = colors.color('Surface Container/Highest');
    final fill = colors.color('Action/Accent');
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'collection.page-indicator',
      structureRef: 'collection.page-indicator',
      fileKey: DesignSource.masterFileKey,
      variantId: null,
      componentSetId: null,
      rawSetName: 'Pagination Bar',
      rawVariantName: 'Page ${index + 1}',
      variants: {'index': '$index', 'count': '$count'},
      resolved: const {'status': 'provisional'},
      declared: const {},
      status: 'provisional',
      child: Semantics(
        container: true,
        label: semanticLabel,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            for (var i = 0; i < count; i++)
              ClipRRect(
                key: ValueKey('page-indicator-dot-$i'),
                borderRadius: const BorderRadius.all(Radius.circular(2)),
                child: SizedBox(
                  width: i == index ? 32 : 16,
                  height: 4,
                  child: Stack(
                    children: [
                      ColoredBox(color: track, child: const SizedBox.expand()),
                      if (i == index)
                        PositionedDirectional(
                          start: 0,
                          top: 0,
                          bottom: 0,
                          width: 32 * progress,
                          child: ColoredBox(color: fill),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaster(BuildContext context) {
    final colors = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final tour = style != AppPageIndicatorStyle.pager;
    final compact = style == AppPageIndicatorStyle.tourStepCompact;
    final wizard = style == AppPageIndicatorStyle.stepWizard;
    final duration = animate && !MediaQuery.disableAnimationsOf(context)
        ? animationStyle?.duration ?? CollectionMotion.tourStepDuration
        : Duration.zero;
    final curve = animationStyle?.curve ?? CollectionMotion.tourStepCurve;
    final dots = <Widget>[];
    for (var i = 0; i < count; i++) {
      final isActive = i == index;
      final double? width;
      final double height;
      final Color color;
      if (!tour) {
        width = isActive ? 20 : 6;
        height = 6;
        color =
            (isActive
                    ? CollectionRoles.pageActive
                    : CollectionRoles.pageInactive)
                .resolve(context);
      } else {
        // Step Wizard slots stretch (Expanded); Tour Step Dot slots are fixed.
        width = wizard
            ? null
            : compact
            ? (isActive ? 12 : 4)
            : (isActive ? 20 : 16);
        height = 4;
        color = i <= index
            ? colors.color('Action/Accent')
            : colors.color('Surface Container/High');
      }
      final bar = AnimatedContainer(
        key: ValueKey('page-indicator-dot-$i'),
        duration: duration,
        curve: curve,
        width: width,
        height: height,
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: color),
          duration: duration,
          curve: curve,
          builder: (_, value, _) =>
              CustomPaint(painter: _BarPainter(value ?? color, caps: tour)),
        ),
      );
      dots.add(wizard ? Expanded(child: bar) : bar);
    }
    const pagerEn = {0: '20490:31', 1: '20490:35', 2: '20490:39'};
    const pagerFa = {0: '21058:75742', 1: '21058:75746', 2: '21058:75750'};
    final String? variantId;
    final String rawName;
    if (!tour) {
      variantId = count == 3 ? (persian ? pagerFa : pagerEn)[index] : null;
      rawName = 'Active=${index + 1}, Language=${persian ? 'FA' : 'EN'}';
    } else if (wizard) {
      variantId = (persian
          ? _stepWizardFa
          : _stepWizardEn)['$count-${index + 1}'];
      rawName =
          'Steps=$count, Current=${index + 1}, '
          'Language=${persian ? 'FA' : 'EN'}';
    } else {
      variantId = compact ? '20027:528' : '20027:278';
      rawName = 'State=Active, Size=${compact ? 'Compact' : 'Regular'}';
    }
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'collection.page-indicator',
      structureRef: 'collection.page-indicator',
      fileKey: DesignSource.masterFileKey,
      variantId: variantId,
      componentSetId: wizard
          ? '20632:203392'
          : tour
          ? '20027:285'
          : '20490:43',
      rawSetName: wizard
          ? 'Step Wizard'
          : tour
          ? 'Tour Step Dot'
          : 'Pager Dots',
      rawVariantName: rawName,
      variants: {'index': '$index', 'count': '$count'},
      resolved: const {'status': 'final'},
      declared: const {},
      status: 'final',
      child: Semantics(
        container: true,
        label: semanticLabel,
        child: Row(
          mainAxisSize: wizard ? MainAxisSize.max : MainAxisSize.min,
          spacing: 6,
          children: dots,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (style == AppPageIndicatorStyle.timer) return _buildTimer(context);
    if (style != AppPageIndicatorStyle.legacy) return _buildMaster(context);
    final active = CollectionRoles.pageActive.resolve(context);
    final inactive = CollectionRoles.pageInactive.resolve(context);
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'collection.page-indicator',
      structureRef: 'collection.page-indicator',
      fileKey: DesignSource.legacyDevelopmentFileKey,
      variantId: '18457:13149',
      componentSetId: null,
      rawSetName: 'Pagination',
      rawVariantName: 'detached',
      variants: {'index': '$index', 'count': '$count'},
      resolved: const {'source': '18457:13149'},
      declared: const {},
      child: Semantics(
        container: true,
        label: semanticLabel,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < count; i++) ...[
              if (i > 0)
                const SizedBox(width: CollectionTokens.pageIndicatorGap),
              _Dot(active: i == index, color: i == index ? active : inactive),
            ],
          ],
        ),
      ),
    );
  }
}

/// One bar. With [caps] the round stroke caps overhang the slot by half the
/// stroke on each side, which Figma auto-layout does not count.
class _BarPainter extends CustomPainter {
  const _BarPainter(this.color, {required this.caps});
  final Color color;
  final bool caps;

  @override
  void paint(Canvas canvas, Size size) {
    final overhang = caps ? size.height / 2 : 0.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(-overhang, 0, size.width + overhang, size.height),
        Radius.circular(size.height / 2),
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BarPainter old) => old.color != color || old.caps != caps;
}

class _Dot extends StatelessWidget {
  const _Dot({required this.active, required this.color});
  final bool active;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final size = active
        ? CollectionTokens.pageIndicatorActive
        : CollectionTokens.pageIndicatorInactive;
    return IgnorePointer(
      key: ValueKey(
        active ? 'collection.page-dot.active' : 'collection.page-dot',
      ),
      child: SizedBox.square(
        dimension: CollectionTokens.pageIndicatorActive,
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: SizedBox.square(dimension: size),
          ),
        ),
      ),
    );
  }
}
