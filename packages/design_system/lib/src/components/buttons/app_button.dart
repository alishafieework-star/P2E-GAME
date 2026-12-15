import '../../theme/app_locale_profile.dart';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/foundation.dart'
    show kReleaseMode, precisionErrorTolerance;

import '../../icons/app_icon.dart';
import '../../identity/element_identity.dart';
import '../../theme/button_theme_tokens.dart';
import '../../theme/skin_theme.dart';
import '../../tokens/specs/button_spec.dart';
import '../../tokens/specs/generated/app_button_spec.g.dart';
import '../../interaction/press_action.dart';
import '../../tokens/button_motion.dart';
import '../../tokens/generated/components/button_master_tokens.g.dart';
import '../../tokens/generated/components/interaction_tokens.g.dart';
import '../../tokens/generated/readiness_tokens.g.dart';
import '../../tokens/field_spec.dart' show FieldMotion;
import '../../tokens/progress_brand.dart';

export '../../tokens/specs/button_spec.dart'
    show
        AppButtonFamily,
        AppButtonSize,
        AppButtonType,
        ButtonIconMode,
        AppButtonTone,
        AppButtonFeedback;

class AppButton extends StatefulWidget {
  /// Master `Button=Gradient`: Gradient/Brand behind the label, clipped by the
  /// button shape. Only a live (enabled or loading) button paints it.
  ButtonStyle _withGradient(ButtonStyle base, bool live) {
    if (tone != AppButtonTone.gradient || !live) return base;
    return base.copyWith(
      backgroundBuilder: (context, states, child) => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            // PHYSICAL: Master Gradient/Brand runs left to right in EN and FA.
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: ProgressBrandTokens.gradientColors,
            stops: ProgressBrandTokens.gradientStops,
          ),
        ),
        child: child,
      ),
    );
  }

  const AppButton({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.label,
    required this.onPressed,
    this.family = AppButtonFamily.hug,
    this.size = AppButtonSize.medium,
    this.type = AppButtonType.filled,
    this.tone = AppButtonTone.source,
    this.feedback = AppButtonFeedback.standard,
    this.icon,
    this.iconMode = ButtonIconMode.none,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.statesController,
    this.loading = false,
    this.loadingSemanticsLabel,
  }) : assert(
         tone == AppButtonTone.source ||
             tone == AppButtonTone.primary ||
             type == AppButtonType.filled ||
             (tone == AppButtonTone.accent && type == AppButtonType.text),
         'Accent tone is supported only for Filled and Text Button',
       ),
       assert(
         tone != AppButtonTone.primary || type == AppButtonType.tonal,
         'Primary tone exists in Master only on a Tonal Button (D-406)',
       ),
       assert(
         tone != AppButtonTone.gradient ||
             (type == AppButtonType.filled && size != AppButtonSize.large),
         'Gradient exists in Master only for Small and Medium Filled Button',
       ),
       assert(
         family != AppButtonFamily.icon || iconMode != ButtonIconMode.none,
         'Icon-only Button requires an explicit fill/outline icon mode',
       ),
       assert(
         iconMode == ButtonIconMode.none || icon != null,
         'An icon-bearing Button requires real AppIcon artwork',
       ),
       assert(
         iconMode != ButtonIconMode.none || icon == null,
         'A no-icon Button cannot also receive artwork',
       );

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final String label;
  final VoidCallback? onPressed;
  final AppButtonFamily family;
  final AppButtonSize size;
  final AppButtonType type;
  final AppButtonTone tone;
  final AppButtonFeedback feedback;
  final AppIcon? icon;
  final ButtonIconMode iconMode;
  // Explicitly authorized owner parameters; default source paints stay central.
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;

  /// Optional framework state observation; no viewer dependency.
  final WidgetStatesController? statesController;
  final bool loading;
  final String? loadingSemanticsLabel;

  @override
  State<AppButton> createState() => _AppButtonState();

  Widget _build(BuildContext context, _AppButtonState state) {
    if ((family == AppButtonFamily.icon && iconMode == ButtonIconMode.none) ||
        (iconMode != ButtonIconMode.none && icon == null) ||
        (iconMode == ButtonIconMode.none && icon != null)) {
      throw ArgumentError('Invalid Button icon mode/artwork combination');
    }
    final theme = Theme.of(context);
    final roles = SkinTheme.of(context).valuesFor(theme.brightness);
    final tokens = theme.extension<ButtonThemeTokens>();
    if (tokens == null) {
      throw StateError('AppButton requires ButtonThemeTokens');
    }
    final enabled = onPressed != null && type != AppButtonType.disabled;
    final retainedDisabledFocus = !enabled && state.focusNode.hasFocus;
    // OD-03 (2026-12-07): the Figma Master wins for Filled. Master binds the
    // theme-independent Palette/Primary and Palette/On Primary, so Filled paints
    // them in Light and Dark. Other skins keep their own accent roles, like the
    // existing tone=accent. Caller overrides still win.
    final skin = SkinTheme.of(context);
    Color masterFill() => skinPaint(
      skin,
      theme.brightness,
      ButtonMasterTokens.filledFill,
      role: 'Action/Accent',
    );
    Color masterLabel() => skinPaint(
      skin,
      theme.brightness,
      ButtonMasterTokens.filledLabel,
      role: 'Action/OnAccent',
    );
    ResolvedButtonStyle resolve(AppButtonType appearance) {
      final accent =
          tone == AppButtonTone.accent && appearance != AppButtonType.disabled;
      // Like the free colours it replaces, quiet also paints the disabled state.
      final quiet = tone == AppButtonTone.quiet;
      final masterFilled = appearance == AppButtonType.filled;
      // Text + accent keeps the transparent Text surface and only inks the
      // label/icon with the Master accent (Palette/Primary).
      final accentInk = accent && appearance == AppButtonType.text;
      final gradientFill =
          tone == AppButtonTone.gradient && appearance == AppButtonType.filled;
      final primaryTonal =
          tone == AppButtonTone.primary && appearance == AppButtonType.tonal;
      // D-504: the Tonal fill is Surface Container/High (owner's V0.2 file,
      // Medium Fill Button Tonal EN/FA); the snapshot still has Base.
      final sourceTonal =
          tone == AppButtonTone.source && appearance == AppButtonType.tonal;
      return ButtonSpec.lookup(
        family: family,
        size: size,
        type: appearance,
        brightness: theme.brightness,
      ).resolve(
        tokens,
        iconMode: iconMode,
        backgroundColor: gradientFill
            ? roles.actionAccent.withValues(alpha: 0)
            : primaryTonal
            ? roles.color('Palette/Primary Container')
            : accentInk
            ? backgroundColor
            : accent
            ? roles.actionAccent
            : quiet || (sourceTonal && backgroundColor == null)
            ? roles.surfaceContainerHigh
            : backgroundColor ?? (masterFilled ? masterFill() : null),
        foregroundColor: gradientFill
            ? masterLabel()
            : primaryTonal
            ? roles.color('Palette/Primary')
            : accentInk
            ? (foregroundColor ?? masterFill())
            : accent
            ? roles.actionOnAccent
            : quiet
            ? roles.onSurfaceEmphasis
            : foregroundColor ?? (masterFilled ? masterLabel() : null),
        borderColor: borderColor,
      );
    }

    final hoverBackground = !enabled || loading
        ? null
        : feedback == AppButtonFeedback.playNow
        ? ButtonStateTokens.hoverInverse
        : type == AppButtonType.filled &&
              backgroundColor == null &&
              tone != AppButtonTone.quiet &&
              tone != AppButtonTone.gradient
        ? ButtonStateTokens.pressPrimary
        : null;
    final normal = resolve(enabled ? type : AppButtonType.disabled)
        .copyWith(hoverBackground: hoverBackground);
    final paint = loading
        ? resolve(type == AppButtonType.disabled ? AppButtonType.filled : type)
        : normal;
    // D-045: keep the configured normal row's geometry, including disabled rows.
    final style = loading
        ? ResolvedButtonStyle(
            spec: normal.spec,
            iconMode: iconMode,
            background: paint.background,
            foreground: paint.foreground,
            iconColor: paint.iconColor,
            border: paint.border.copyWith(width: normal.border.width),
            sourceForeground: paint.sourceForeground,
            sourceIconColor: paint.sourceIconColor,
            readabilityOverride: paint.readabilityOverride,
          )
        : normal;
    final spec = style.spec;
    Widget? iconSlot;
    if (iconMode != ButtonIconMode.none) {
      iconSlot = SizedBox(
        key: const ValueKey('app-button-icon-slot'),
        width: spec.iconWidth,
        height: spec.iconHeight,
        child: IconTheme.merge(
          data: IconThemeData(color: style.iconColor, size: spec.iconWidth),
          child: ExcludeSemantics(
            child: icon!.forControl(
              iconMode == ButtonIconMode.fill
                  ? AppIconStyle.fill
                  : AppIconStyle.outline,
            ),
          ),
        ),
      );
    }
    final content = Row(
      textDirection: Directionality.of(context),
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ?iconSlot,
        if (spec.hasText && iconSlot != null)
          SizedBox(key: const ValueKey('app-button-icon-gap'), width: spec.gap),
        if (spec.hasText)
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: style.spec.textStyle!.copyWith(color: style.foreground),
            ),
          ),
      ],
    );
    final button = PressAction(
      pressedScale: feedback == AppButtonFeedback.playNow
          ? ButtonMotion.playNowPressedScale
          : ButtonMotion.pressedScale,
      onPressed: loading || retainedDisabledFocus
          ? () {}
          : enabled
          ? onPressed
          : null,
      focusNode: state.focusNode,
      interactionSuppressed: loading || !enabled,
      style: _withGradient(style.material, enabled || loading),
      statesController: statesController,
      child: Stack(
        alignment: AlignmentDirectional.center,
        children: [
          Opacity(opacity: loading ? 0 : 1, child: content),
          if (loading)
            Positioned.fill(
              child: Center(
                child: ExcludeSemantics(
                  child: SizedBox(
                    width: spec.iconWidth,
                    height: spec.iconHeight,
                    child: CircularProgressIndicator(
                      value: MediaQuery.disableAnimationsOf(context)
                          ? buttonLoadingStaticProgress
                          : null,
                      color: style.foreground,
                      strokeWidth: buttonLoadingStrokeWidth,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    final accessibleLabel = loading
        ? (loadingSemanticsLabel == null ||
                  loadingSemanticsLabel!.trim().isEmpty
              ? label
              : '$label, $loadingSemanticsLabel')
        : spec.hasText && !retainedDisabledFocus
        ? null
        : label;
    return ButtonHitTarget(
      child: ElementIdentity.resolved(
        elementId: elementId,
        runtimeLocator: UiIdentityScope.resolve(
          context,
          override: runtimeLocator,
        ),
        componentId: 'button.base',
        structureRef: 'button.${family.name}.base',
        legacyFileKey: appButtonSpecData['fileKey'] as String,
        legacyVariantId: spec.id,
        legacySetId: spec.setId,
        legacySetName: spec.setName,
        legacyVariantName: spec.rawName,
        persian: AppLocaleProfile.of(context).usesArabicScript,
        variants: {
          'family': family.name,
          'size': size.name,
          'type': spec.type.name,
          'iconMode': iconMode.name,
          'enabled': (enabled && !loading).toString(),
        },
        declared: {
          if (tone != AppButtonTone.source) 'tone': tone.name,
          'loading': loading,
          'colorOverride': {
            'value':
                backgroundColor != null ||
                foregroundColor != null ||
                borderColor != null,
            'origin': 'usage',
          },
          'iconId': {'value': icon?.iconId, 'origin': 'usage'},
          'iconMode': {'value': iconMode.name, 'origin': 'usage'},
        },
        resolved: {
          'tapEnvelopeMinimum': {
            'value': FieldMotion.tapExtent,
            'origin': 'engineering-D-059; layout-neutral hit envelope',
          },
          if (style.engineeringOverride != null)
            'disabledReadability': {
              'value': style.engineeringOverride,
              'origin': 'engineering-D-029',
            },
          'sourceGeometry': {
            'value': spec.data['geometry'],
            'origin': 'figma-reference',
          },
          'sourceType': {
            'value': spec.type.name,
            'origin': 'component-default',
          },
          'backgroundColor': {
            'value': style.background == null
                ? null
                : {
                    'r': style.background!.r,
                    'g': style.background!.g,
                    'b': style.background!.b,
                    'a': style.background!.a,
                  },
            'origin': backgroundColor == null ? 'runtime-resolver' : 'usage',
          },
          'foregroundColor': {
            'value': {
              'r': style.foreground.r,
              'g': style.foreground.g,
              'b': style.foreground.b,
              'a': style.foreground.a,
            },
            'origin': foregroundColor == null ? 'runtime-resolver' : 'usage',
          },
        },
        child: Semantics(
          label: accessibleLabel,
          button: true,
          enabled: enabled && !loading,
          focusable: loading || retainedDisabledFocus ? true : null,
          focused: loading || retainedDisabledFocus
              ? state.focusNode.hasFocus
              : null,
          onDidGainAccessibilityFocus: loading
              ? state.focusNode.requestFocus
              : null,
          child: ExcludeSemantics(
            excluding: loading || retainedDisabledFocus,
            child: Opacity(
              opacity: loading ? paint.spec.opacity : spec.opacity,
              child: family == AppButtonFamily.fill
                  ? LayoutBuilder(
                      builder: (context, constraints) {
                        if (!constraints.hasBoundedWidth) {
                          throw FlutterError(
                            'Fill AppButton requires a bounded parent width',
                          );
                        }
                        return SizedBox(
                          width: constraints.maxWidth,
                          child: button,
                        );
                      },
                    )
                  : button,
            ),
          ),
        ),
      ),
    );
  }
}

/// D-059: an invisible hit envelope, without adding layout/paint padding.
/// The host must leave room for targets, as with Flutter's padded buttons.
/// Place around a layout group inside its surrounding free space. This interaction
/// infrastructure has no visual/semantic identity of its own.
class ButtonHitRegion extends SingleChildRenderObjectWidget {
  const ButtonHitRegion({super.key, required super.child});
  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderButtonHitRegion();
}

/// Read-only type marker also used by the optional Inspector containment check.
class RenderButtonHitRegion extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final point = localToGlobal(position);
    var hit = false;
    void visit(RenderObject object) {
      if (hit ||
          object is RenderOffstage && object.offstage ||
          object is RenderIgnorePointer && object.ignoring ||
          object is RenderAbsorbPointer && object.absorbing) {
        return;
      }
      if (object is _RenderButtonTapExtent && object.hasSize) {
        final local = object.globalToLocal(point);
        // A source control can paint through a non-clipping OverflowBox while
        // its layout slot stays smaller. Normal parent hit testing then stops
        // before reaching even the visible part of this native control.
        var outsideAncestorLayout = false;
        RenderObject? ancestor = object.parent;
        while (ancestor != null && ancestor != this) {
          if (ancestor is RenderBox &&
              ancestor.hasSize &&
              !ancestor.size.contains(ancestor.globalToLocal(point))) {
            outsideAncestorLayout = true;
            break;
          }
          ancestor = ancestor.parent;
        }
        if ((!object.size.contains(local) || outsideAncestorLayout) &&
            object._tapBounds.contains(local)) {
          hit = result.addWithRawTransform(
            transform: Matrix4.inverted(object.getTransformTo(this)),
            position: position,
            hitTest: (result, local) => object.hitTest(result, position: local),
          );
        }
      } else {
        object.visitChildren((child) {
          final clip = object.describeApproximatePaintClip(child);
          if (clip != null &&
              object is RenderBox &&
              !clip.contains(object.globalToLocal(point))) {
            return;
          }
          visit(child);
        });
      }
    }

    visit(child!);
    return hit || super.hitTest(result, position: position);
  }
}

/// Shared D-059/D-061 layout-neutral48dp envelope for a native control.
/// Pair with ButtonHitRegion in the host's reserved space. This interaction
/// infrastructure owns no visual style, action or ElementIdentity.
class ButtonHitTarget extends SingleChildRenderObjectWidget {
  const ButtonHitTarget({super.key, required super.child});
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderButtonTapExtent();
}

class _RenderButtonTapExtent extends RenderProxyBox {
  Rect get _tapBounds => Rect.fromCenter(
    center: size.center(Offset.zero),
    width: size.width < FieldMotion.tapExtent
        ? FieldMotion.tapExtent
        : size.width,
    height: size.height < FieldMotion.tapExtent
        ? FieldMotion.tapExtent
        : size.height,
  );

  @override
  Rect get semanticBounds => _tapBounds;

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config.isSemanticBoundary = true;
    config.isMergingSemanticsOfDescendants = true;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final bounds = _tapBounds;
    if (!bounds.contains(position)) return false;
    // Overlapping padded targets use visual distance, not reverse paint order.
    // Keep native TextButton gestures and the layout/paint geometry untouched.
    final globalPoint = localToGlobal(position);
    double distanceToVisual(_RenderButtonTapExtent box) {
      final local = box.globalToLocal(globalPoint);
      final dx = local.dx < 0
          ? -local.dx
          : local.dx > box.size.width
          ? local.dx - box.size.width
          : 0.0;
      final dy = local.dy < 0
          ? -local.dy
          : local.dy > box.size.height
          ? local.dy - box.size.height
          : 0.0;
      return dx * dx + dy * dy;
    }

    final ownDistance = distanceToVisual(this);
    if (ownDistance > 0) {
      RenderObject root = this;
      while (root.parent != null) {
        root = root.parent!;
      }
      var closer = false;
      void visit(RenderObject object) {
        if (closer ||
            object is RenderOffstage && object.offstage ||
            object is RenderOpacity && object.opacity == 0 ||
            object is RenderIgnorePointer && object.ignoring ||
            object is RenderAbsorbPointer && object.absorbing) {
          return;
        }
        if (object is _RenderButtonTapExtent &&
            object != this &&
            object.attached &&
            object.hasSize &&
            object._tapBounds.contains(object.globalToLocal(globalPoint)) &&
            distanceToVisual(object) < ownDistance) {
          closer = true;
          return;
        }
        object.visitChildren(visit);
      }

      visit(root);
      if (closer) return false;
    }
    final inside = Offset(
      position.dx.clamp(0, size.width - precisionErrorTolerance),
      position.dy.clamp(0, size.height - precisionErrorTolerance),
    );
    return result.addWithPaintOffset(
      offset: position - inside,
      position: position,
      hitTest: (result, local) => super.hitTest(result, position: local),
    );
  }
}

class _AppButtonState extends State<AppButton> {
  final focusNode = FocusNode();
  bool reportedMissingLabel = false;
  @override
  void initState() {
    super.initState();
    focusNode.addListener(focusChanged);
  }

  void focusChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    focusNode.removeListener(focusChanged);
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!kReleaseMode &&
        widget.loading &&
        (widget.loadingSemanticsLabel == null ||
            widget.loadingSemanticsLabel!.trim().isEmpty) &&
        !reportedMissingLabel) {
      reportedMissingLabel = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: FlutterError(
              'AppButton loading contract violation: loadingSemanticsLabel is missing; using button label as the accessible fallback.',
            ),
            library: 'p2e_design_system',
            context: ErrorDescription(
              'while rendering AppButton loading state (D-045)',
            ),
          ),
        );
      });
    }
    return widget._build(context, this);
  }
}
