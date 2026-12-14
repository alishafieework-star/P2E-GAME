import '../../theme/skin_theme.dart';

import 'package:flutter/material.dart';

import '../../interaction/control_feedback.dart';

import 'package:flutter/services.dart';

import '../../icons/app_icon.dart';
import '../../identity/element_identity.dart';
import '../../tokens/button_motion.dart';
import '../../theme/bundled_typography.dart';
import '../../tokens/field_spec.dart';
import '../../tokens/label_field_tokens.dart';
import '../../tokens/generated/components/phone_field_tokens.g.dart';
import '../../tokens/generated/components/modal_field_tokens.g.dart';
import 'field_identity.dart';
import 'field_surface.dart';
import 'input_lease.dart';

/// Shared native editing configuration; no source-style/size/color overrides.
enum FieldInputPresentation {
  source,
  phoneNumber,
  detached,

  /// Master Base Label Text Field `18994:23694` (D-417): label row above a
  /// boxed input with an optional leading icon and Validation Indicator.
  labeled,
}

/// Master Base Label Text Field Validation Indicator tone (State axis
/// Success / Warning / Error).
enum FieldIndicatorTone { success, warning, error }

/// Display-ready Validation Indicator beside a [FieldInputPresentation.labeled]
/// input, for example "Available" or "Pending".
@immutable
class FieldValidationIndicator {
  const FieldValidationIndicator({required this.label, required this.tone});
  final String label;
  final FieldIndicatorTone tone;
}

class FieldInputOptions {
  const FieldInputOptions({
    this.controller,
    this.focusNode,
    this.hint,
    this.supportingText,
    this.feedback = const FieldFeedback.neutral(),
    this.requirement = FieldRequirement.optional,
    this.requirementLabels,
    this.showRequirement = false,
    this.showSupporting = true,
    this.showSupportingIcon = true,
    this.enabled = true,
    this.readOnly = false,
    this.keyboardType,
    this.inputFormatters,
    this.autofillHints,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.onSnapshot,
    this.textDirection,
    this.textAlign = TextAlign.start,
    this.autocorrect,
    this.enableSuggestions,
    this.identifierPrivacy = false,
    this.wrapHint = false,
    this.presentation = FieldInputPresentation.source,
    this.trailing,
    this.leading,
    this.multiline = false,
    this.validationIndicator,
    this.textCapitalization = TextCapitalization.none,
    this.onTap,
    this.onEditingComplete,
  });
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint, supportingText;
  final FieldFeedback feedback;
  final FieldRequirement requirement;
  final FieldRequirementLabels? requirementLabels;
  final bool showRequirement,
      showSupporting,
      showSupportingIcon,
      enabled,
      readOnly;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged, onSubmitted;
  final ValueChanged<FieldRuntimeSnapshot>? onSnapshot;
  final TextDirection? textDirection;
  final TextAlign textAlign;
  final bool? autocorrect, enableSuggestions;
  final bool identifierPrivacy;

  /// Grow a long localized placeholder; editing remains a single LTR line.
  final bool wrapHint;
  final FieldInputPresentation presentation;

  /// Optional status widget at the field end (for example an availability badge).
  final Widget? trailing;
  final AppIcon? leading;

  /// Master "Multiline" boolean (labeled presentation): a 104 input that
  /// grows with its text.
  final bool multiline;
  final FieldValidationIndicator? validationIndicator;
  final TextCapitalization textCapitalization;
  final VoidCallback? onTap, onEditingComplete;
}

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.label,
    this.options = const FieldInputOptions(),
  });
  final String elementId, label;
  final UiRuntimeLocator? runtimeLocator;
  final FieldInputOptions options;
  @override
  Widget build(BuildContext context) => _EditableField(
    elementId: elementId,
    locator: runtimeLocator,
    label: label,
    options: options,
  );
}

class AppPasswordField extends StatelessWidget {
  const AppPasswordField({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.label,
    required this.showPasswordLabel,
    required this.hidePasswordLabel,
    this.initiallyVisible = false,
    this.options = const FieldInputOptions(),
  });
  final String elementId, label, showPasswordLabel, hidePasswordLabel;
  final UiRuntimeLocator? runtimeLocator;
  final bool initiallyVisible;
  final FieldInputOptions options;
  @override
  Widget build(BuildContext context) => _EditableField(
    elementId: elementId,
    locator: runtimeLocator,
    label: label,
    options: options,
    password: true,
    initiallyVisible: initiallyVisible,
    showPasswordLabel: showPasswordLabel,
    hidePasswordLabel: hidePasswordLabel,
  );
}

class _EditableField extends StatefulWidget {
  const _EditableField({
    required this.elementId,
    this.locator,
    required this.label,
    required this.options,
    this.password = false,
    this.initiallyVisible = false,
    this.showPasswordLabel,
    this.hidePasswordLabel,
  });
  final String elementId, label;
  final UiRuntimeLocator? locator;
  final FieldInputOptions options;
  final bool password, initiallyVisible;
  final String? showPasswordLabel, hidePasswordLabel;
  @override
  State<_EditableField> createState() => _EditableFieldState();
}

class _EditableFieldState extends State<_EditableField> {
  late InputLease lease;
  late bool visible;
  bool eyeDown = false;
  Map<String, Object?>? published;
  @override
  void initState() {
    super.initState();
    visible = widget.initiallyVisible;
    lease = InputLease(
      widget.options.controller,
      widget.options.focusNode,
      changed,
    );
  }

  void changed() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(_EditableField old) {
    super.didUpdateWidget(old);
    lease.update(widget.options.controller, widget.options.focusNode);
  }

  @override
  void dispose() {
    lease.dispose();
    super.dispose();
  }

  void toggle() {
    final selection = lease.controller.selection;
    setState(() => visible = !visible);
    lease.controller.selection = selection;
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.options,
        focused = lease.focus.hasFocus,
        hasContent = lease.controller.text.isNotEmpty;
    assert(
      !widget.password || o.presentation != FieldInputPresentation.detached,
      'Detached Shop presentation exists only for AppTextField',
    );
    final family = widget.password
        ? FieldFamily.password
        : FieldFamily.textField;
    final state = FieldStateMapper.input(
      focused: focused,
      hasContent: hasContent,
      validation: o.feedback.validation,
    );
    final spec = FieldSpec.lookup(
      family,
      state,
      Theme.of(context).brightness,
      passwordVisible: visible,
    ).withSkin(SkinTheme.of(context));
    final textSpec = FieldSpec.lookup(
      family,
      hasContent ? FieldVisualState.written : FieldVisualState.focused,
      Theme.of(context).brightness,
      passwordVisible: visible,
    ).withSkin(SkinTheme.of(context));
    final persian = Directionality.of(context) == TextDirection.rtl;
    final caretSpec = FieldSpec.lookup(
      family,
      FieldVisualState.focused,
      Theme.of(context).brightness,
      passwordVisible: visible,
    );
    final caretWidth = caretSpec.number('caret', 'width');
    final caretHeight = caretSpec.number('caret', 'height');
    final message = o.feedback.supporting(
      o.supportingText,
      show: o.showSupporting,
    );
    final inputStyle = o.presentation == FieldInputPresentation.labeled
        ? _labeledText(
            context,
            persian: persian,
            body: true,
            weight: FontWeight.w600,
            role: LabelFieldTokens.emphasisRole,
          )
        : o.presentation == FieldInputPresentation.phoneNumber
        ? textSpec
              .textStyle('input', persian: persian)
              .copyWith(
                fontSize: PhoneFieldTokens.size,
                height: PhoneFieldTokens.line / PhoneFieldTokens.size,
                letterSpacing: PhoneFieldTokens.spacing,
              )
        : o.presentation == FieldInputPresentation.detached
        ? textSpec
              .textStyle('input', persian: persian)
              .copyWith(
                fontSize: BoxedFieldTokens.input.fontSize,
                height: BoxedFieldTokens.input.height,
                fontWeight: BoxedFieldTokens.input.fontWeight,
                letterSpacing: BoxedFieldTokens.input.letterSpacing,
                color: ControlRoles.emphasis.resolve(context),
              )
        : textSpec.textStyle('input', persian: persian);
    final snapshot = FieldRuntimeSnapshot(
      spec: spec,
      state: state,
      elementId: widget.elementId,
      locator: UiIdentityScope.resolve(context, override: widget.locator),
      validation: o.feedback.validation,
      requirement: o.requirement,
      supporting:
          o.presentation != FieldInputPresentation.detached &&
          (message?.trim().isNotEmpty ?? false),
      supportingIcon:
          o.presentation != FieldInputPresentation.detached &&
          o.showSupportingIcon &&
          (message?.trim().isNotEmpty ?? false),
      focused: focused,
      hasContent: hasContent,
      enabled: o.enabled,
      readOnly: o.readOnly,
      identifierPrivacy: o.identifierPrivacy,
      runtimeExtension: o.presentation == FieldInputPresentation.detached
          ? 'detached-shop-discount'
          : null,
      passwordVisible: widget.password ? visible : null,
      showRequirement:
          o.presentation != FieldInputPresentation.detached &&
          o.showRequirement,
      effectiveFontFamily: textSpec
          .textStyle('input', persian: persian)
          .fontFamily,
      textScale: MediaQuery.textScalerOf(context).scale(1),
      motionReduced: MediaQuery.disableAnimationsOf(context),
      masterSource: o.presentation == FieldInputPresentation.labeled
          ? FieldMasterSource.baseLabel(
              state: switch (o.validationIndicator?.tone) {
                FieldIndicatorTone.success => FieldBaseLabelState.success,
                FieldIndicatorTone.warning => FieldBaseLabelState.warning,
                FieldIndicatorTone.error => FieldBaseLabelState.error,
                null when o.feedback.validation == FieldValidation.error =>
                  FieldBaseLabelState.error,
                null when focused => FieldBaseLabelState.focused,
                null when hasContent => FieldBaseLabelState.written,
                null => FieldBaseLabelState.defaultState,
              },
              persian: persian,
            )
          : null,
      resolvedTypography: {
        if (o.presentation != FieldInputPresentation.detached) ...{
          'label': spec.typographyMetadata('label', persian: persian),
          'indicator': spec.typographyMetadata('indicator', persian: persian),
        },
        'input': {
          ...textSpec.typographyMetadata('input', persian: persian),
          'fontSize': inputStyle.fontSize,
          'lineHeight': inputStyle.fontSize! * inputStyle.height!,
          'letterSpacing': inputStyle.letterSpacing,
          'fontWeight': inputStyle.fontWeight?.value,
          'color': inputStyle.color?.toARGB32(),
          'presentation': o.presentation.name,
        },
        if (o.presentation == FieldInputPresentation.detached)
          'hint': {
            'fontFamily': inputStyle.fontFamily,
            'fontSize': inputStyle.fontSize,
            'fontWeight': inputStyle.fontWeight?.value,
            'lineHeight': inputStyle.fontSize! * inputStyle.height!,
            'letterSpacing': inputStyle.letterSpacing,
            'color': ControlRoles.onSurfaceMuted.resolve(context).toARGB32(),
          },
        if (o.presentation != FieldInputPresentation.detached &&
            (message?.trim().isNotEmpty ?? false))
          'supportText': spec.typographyMetadata(
            'supportText',
            persian: persian,
          ),
      },
      resolvedPresentation: o.presentation == FieldInputPresentation.detached
          ? {
              'kind': o.presentation.name,
              'minimumHeight': BoxedFieldTokens.height,
              'radius': BoxedFieldTokens.radius,
              'horizontalInset': BoxedFieldTokens.inset,
              'borderWidth': BoxedFieldTokens.stroke,
              'leadingSize': o.leading == null ? null : BoxedFieldTokens.mark,
              'leadingGap': o.leading == null ? null : BoxedFieldTokens.gap,
              'leadingArtworkId': o.leading?.iconId,
              'background': ControlRoles.surface.resolve(context).toARGB32(),
              'borderColor':
                  (focused
                          ? BoxedFieldTokens.focusAccent.resolve(context)
                          : ControlRoles.outlineVariant.resolve(context))
                      .toARGB32(),
              'hintColor': ControlRoles.onSurfaceMuted
                  .resolve(context)
                  .toARGB32(),
            }
          : const {},
    );
    final descriptor = snapshot.toJson();
    if (!identityValueEquals(published, descriptor)) {
      published = descriptor;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) o.onSnapshot?.call(snapshot);
      });
    }
    // One focused-state lookup serves the inline and the collapsed hint.
    final hintStyle = o.presentation == FieldInputPresentation.labeled
        ? _labeledText(
            context,
            persian: persian,
            body: true,
            weight: FontWeight.w400,
            role: LabelFieldTokens.mutedRole,
          )
        : o.presentation == FieldInputPresentation.detached
        ? inputStyle.copyWith(
            color: ControlRoles.onSurfaceMuted.resolve(context),
          )
        : FieldSpec.lookup(
                family,
                FieldVisualState.focused,
                Theme.of(context).brightness,
                passwordVisible: visible,
              )
              .withSkin(SkinTheme.of(context))
              .textStyle('input', persian: persian);
    final editor = Semantics(
      label: widget.label,
      child: TextField(
        key: ValueKey('${widget.elementId}.editor'),
        controller: lease.controller,
        focusNode: lease.focus,
        enabled: o.enabled,
        readOnly: o.readOnly,
        obscureText: widget.password && !visible,
        enableSuggestions: o.enableSuggestions ?? !widget.password,
        autocorrect: o.autocorrect ?? !widget.password,
        enableIMEPersonalizedLearning: !widget.password,
        textDirection: o.textDirection,
        textAlign: o.textAlign,
        textCapitalization: o.textCapitalization,
        maxLines: o.multiline ? null : 1,
        onTap: o.onTap,
        onEditingComplete: o.onEditingComplete,
        keyboardType:
            o.keyboardType ??
            (widget.password
                ? TextInputType.visiblePassword
                : o.multiline
                ? TextInputType.multiline
                : TextInputType.text),
        inputFormatters: o.inputFormatters,
        autofillHints: o.autofillHints,
        textInputAction: o.textInputAction,
        onChanged: (value) {
          ControlFeedback.emit(context, ControlFeedbackEvent.textEdit);
          o.onChanged?.call(value);
        },
        onSubmitted: o.onSubmitted,
        style: inputStyle,
        // Source vector may be rotated; its longer local axis is the caret.
        cursorHeight: caretWidth > caretHeight ? caretWidth : caretHeight,
        cursorWidth: caretSpec.number('caret', 'strokeWeight'),
        cursorColor:
            spec.paint(spec.part('caret'), 'strokes') ??
            textSpec.textStyle('input', persian: persian).color,
        decoration: InputDecoration.collapsed(
          hintText: o.wrapHint ? null : o.hint ?? '',
          hint: o.wrapHint
              ? Text(o.hint ?? '', softWrap: true, style: hintStyle)
              : null,
          hintStyle: hintStyle,
        ),
      ),
    );
    Widget? action;
    if (widget.password) {
      final icon = spec.icons.firstWhere(
        (i) => (i['width'] as num) >= spec.number('action', 'width') / 2,
      );
      action = Semantics(
        button: true,
        enabled: o.enabled,
        label: visible ? widget.hidePasswordLabel : widget.showPasswordLabel,
        onTap: o.enabled ? toggle : null,
        child: FocusableActionDetector(
          enabled: o.enabled,
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          },
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                toggle();
                return null;
              },
            ),
          },
          child: GestureDetector(
            excludeFromSemantics: true,
            behavior: HitTestBehavior.opaque,
            onTapDown: o.enabled ? (_) => setState(() => eyeDown = true) : null,
            onTapUp: (_) => setState(() => eyeDown = false),
            onTapCancel: () => setState(() => eyeDown = false),
            onTap: o.enabled ? toggle : null,
            child: SizedBox(
              width: FieldMotion.tapExtent,
              height: FieldMotion.tapExtent,
              child: Center(
                child: AnimatedScale(
                  scale:
                      eyeDown &&
                          o.enabled &&
                          !MediaQuery.disableAnimationsOf(context)
                      ? ButtonMotion.togglePressedScale
                      : ButtonMotion.restScale,
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : ButtonMotion.pressDuration,
                  curve: ButtonMotion.curve,
                  child: AssetAppIcon(
                    spec.icon(icon).id,
                    style: AppIconStyle.values.byName(icon['style'] as String),
                    size: (icon['width'] as num).toDouble(),
                    color: spec.iconPaint(icon),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    if (action != null) {
      action = snapshot.wrap(action, slotPath: 'visibilityAction');
    }
    if (o.presentation == FieldInputPresentation.labeled) {
      return snapshot.wrap(
        _LabeledField(
          elementId: widget.elementId,
          label: widget.label,
          options: o,
          editor: editor,
          focused: focused,
          hasContent: hasContent,
          message: message,
          onTap: o.enabled && !o.readOnly
              ? (o.onTap ?? lease.focus.requestFocus)
              : null,
        ),
      );
    }
    if (o.presentation == FieldInputPresentation.detached) {
      return snapshot.wrap(
        Semantics(
          label: widget.label,
          child: AnimatedContainer(
            duration: FieldMotion.effective(context, FieldMotion.color),
            constraints: BoxConstraints(minHeight: BoxedFieldTokens.height),
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: BoxedFieldTokens.inset,
            ),
            decoration: BoxDecoration(
              color: ControlRoles.surface.resolve(context),
              borderRadius: BorderRadiusDirectional.all(
                Radius.circular(BoxedFieldTokens.radius),
              ),
              border: Border.all(
                width: BoxedFieldTokens.stroke,
                color: focused
                    ? BoxedFieldTokens.focusAccent.resolve(context)
                    : ControlRoles.outlineVariant.resolve(context),
              ),
            ),
            child: Row(
              children: [
                if (o.leading != null) ...[
                  SizedBox.square(
                    dimension: BoxedFieldTokens.mark,
                    child: o.leading,
                  ),
                  SizedBox(width: BoxedFieldTokens.gap),
                ],
                Expanded(child: editor),
                ?o.trailing,
              ],
            ),
          ),
        ),
      );
    }
    return snapshot.wrap(
      Semantics(
        textField: state == FieldVisualState.defaultState,
        label: state == FieldVisualState.defaultState ? widget.label : null,
        enabled: o.enabled,
        onTap: state == FieldVisualState.defaultState && o.enabled
            ? lease.focus.requestFocus
            : null,
        child: AppFieldSurface(
          spec: spec,
          label: widget.label,
          input: editor,
          requirement: o.requirement,
          requirementLabels: o.requirementLabels,
          showRequirement: o.showRequirement,
          feedback: o.feedback,
          supportingText: o.supportingText,
          showSupporting: o.showSupporting,
          showSupportingIcon: o.showSupportingIcon,
          trailing: action ?? o.trailing,
          trailingSlot: action == null ? null : spec.number('action', 'width'),
          visualKey: ValueKey('${widget.elementId}.visual'),
          onTap: o.enabled ? lease.focus.requestFocus : null,
        ),
      ),
    );
  }
}

/// Single-line Input Container: 14 padding around the 24 leading slot.
const _labeledSingleLineHeight =
    LabelFieldTokens.leadingSize + 2 * LabelFieldTokens.padding;

/// Master Base Label Text Field type: Label-Small (14/18) or Body-Large
/// (16/20); English tracking −4%, Persian 0.
TextStyle _labeledText(
  BuildContext context, {
  required bool persian,
  required FontWeight weight,
  required String role,
  bool body = false,
}) {
  final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
  final size = body ? LabelFieldTokens.bodySize : LabelFieldTokens.smallSize;
  final line = body ? LabelFieldTokens.bodyLine : LabelFieldTokens.smallLine;
  return BundledTypography.resolve(
    TextStyle(
      fontFamily: BundledTypography.family(persian: persian),
      fontFamilyFallback: BundledTypography.fallbackFor(persian: persian),
      fontSize: size,
      fontWeight: weight,
      height: line / size,
      letterSpacing: persian
          ? 0
          : body
          ? LabelFieldTokens.bodyTrackingEn
          : LabelFieldTokens.smallTrackingEn,
      color: roles.color(role),
    ),
  );
}

/// Master Base Label Text Field `18994:23694` composition (D-417).
class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.elementId,
    required this.label,
    required this.options,
    required this.editor,
    required this.focused,
    required this.hasContent,
    required this.message,
    required this.onTap,
  });
  final String elementId, label;
  final FieldInputOptions options;
  final Widget editor;
  final bool focused, hasContent;
  final String? message;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final o = options;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final error = o.feedback.validation == FieldValidation.error;
    if (o.showRequirement && o.requirementLabels == null) {
      throw ArgumentError('Visible requirement needs localized labels');
    }
    // Focused 2 Outline/Base, Written 1.5 Outline/Base, Default and the
    // validation states 1.5 Outline/Variant.
    final validated = o.validationIndicator != null;
    final strokeRole = focused || (hasContent && !validated && !error)
        ? LabelFieldTokens.activeStrokeRole
        : LabelFieldTokens.strokeRole;
    final box = BoxDecoration(
      color: roles.color(LabelFieldTokens.surfaceRole),
      borderRadius: const BorderRadiusDirectional.all(
        Radius.circular(LabelFieldTokens.radius),
      ),
      border: Border.all(
        color: roles.color(strokeRole),
        width: focused
            ? LabelFieldTokens.focusedStroke
            : LabelFieldTokens.stroke,
        strokeAlign: BorderSide.strokeAlignCenter,
      ),
    );
    final idle = BoxDecoration(
      color: roles.color(LabelFieldTokens.surfaceRole),
      borderRadius: const BorderRadiusDirectional.all(
        Radius.circular(LabelFieldTokens.radius),
      ),
      border: Border.all(
        color: roles.color(LabelFieldTokens.strokeRole),
        width: LabelFieldTokens.stroke,
        strokeAlign: BorderSide.strokeAlignCenter,
      ),
    );
    final leading = o.leading;
    final input = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      // The border never adds to the 14 padding, so the box is 52 high (104
      // multiline) in every state. D-447: Master 18994:23705 draws the stroke
      // CENTER on the frame edge (its render bleeds half the width outside).
      child: TweenAnimationBuilder<Decoration?>(
        duration: FieldMotion.effective(context, FieldMotion.color),
        curve: FieldMotion.curve,
        tween: DecorationTween(end: box),
        builder: (context, value, child) =>
            DecoratedBox(decoration: value!, child: child),
        child: ConstrainedBox(
          key: ValueKey('$elementId.visual'),
          constraints: BoxConstraints(
            minHeight: o.multiline
                ? LabelFieldTokens.multilineHeight
                : _labeledSingleLineHeight,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(LabelFieldTokens.padding),
            child: Row(
              // Master 18994:23767: the Text Field starts at the leading
              // icon's top (y 14), single line or multiline.
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (leading != null) ...[
                  IconTheme.merge(
                    data: IconThemeData(
                      size: LabelFieldTokens.leadingSize,
                      color: roles.color(
                        hasContent
                            ? LabelFieldTokens.emphasisRole
                            : LabelFieldTokens.variantRole,
                      ),
                    ),
                    child: SizedBox.square(
                      dimension: LabelFieldTokens.leadingSize,
                      child: leading.forControl(AppIconStyle.outline),
                    ),
                  ),
                  const SizedBox(width: LabelFieldTokens.contentGap),
                ],
                Expanded(child: editor),
              ],
            ),
          ),
        ),
      ),
    );
    final indicator = o.validationIndicator;
    final Widget inputRow = indicator == null
        ? input
        : Row(
            children: [
              Expanded(child: input),
              const SizedBox(width: LabelFieldTokens.indicatorGap),
              _LabeledIndicator(indicator: indicator, decoration: idle),
            ],
          );
    final supportSpec = FieldSpec.lookup(
      FieldFamily.textField,
      error ? FieldVisualState.error : FieldVisualState.defaultState,
      Theme.of(context).brightness,
    ).withSkin(SkinTheme.of(context));
    final supportStyle = _labeledText(
      context,
      persian: persian,
      weight: FontWeight.w500,
      role: error ? LabelFieldTokens.errorRole : LabelFieldTokens.variantRole,
    );
    final text = message;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: LabelFieldTokens.labelInset,
            ),
            child: Wrap(
              spacing: LabelFieldTokens.labelGap,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  label,
                  style: _labeledText(
                    context,
                    persian: persian,
                    weight: FontWeight.w600,
                    role: LabelFieldTokens.emphasisRole,
                  ),
                ),
                if (o.showRequirement)
                  Text(
                    o.requirementLabels!.forRequirement(o.requirement),
                    style: _labeledText(
                      context,
                      persian: persian,
                      weight: FontWeight.w400,
                      role: LabelFieldTokens.mutedRole,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: LabelFieldTokens.sectionGap),
        inputRow,
        if (text != null && text.trim().isNotEmpty) ...[
          const SizedBox(height: LabelFieldTokens.sectionGap),
          Padding(
            key: const ValueKey('field-supporting'),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: LabelFieldTokens.labelInset,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (o.showSupportingIcon && supportSpec.icons.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      top:
                          (LabelFieldTokens.smallLine -
                              LabelFieldTokens.supportIcon) /
                          2,
                    ),
                    child: AssetAppIcon(
                      supportSpec.icon(supportSpec.icons.last).id,
                      style: AppIconStyle.fill,
                      size: LabelFieldTokens.supportIcon,
                      color: supportStyle.color,
                    ),
                  ),
                  const SizedBox(width: LabelFieldTokens.supportGap),
                ],
                Expanded(
                  child: Semantics(
                    liveRegion: error,
                    child: Text(text, style: supportStyle),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _LabeledIndicator extends StatelessWidget {
  const _LabeledIndicator({required this.indicator, required this.decoration});
  final FieldValidationIndicator indicator;
  final Decoration decoration;

  @override
  Widget build(BuildContext context) {
    final persian = Directionality.of(context) == TextDirection.rtl;
    final style = _labeledText(
      context,
      persian: persian,
      weight: FontWeight.w500,
      role: switch (indicator.tone) {
        FieldIndicatorTone.success => LabelFieldTokens.emphasisRole,
        FieldIndicatorTone.warning => LabelFieldTokens.variantRole,
        FieldIndicatorTone.error => LabelFieldTokens.errorRole,
      },
    );
    final icon = switch (indicator.tone) {
      FieldIndicatorTone.success => AppIconId.verified,
      FieldIndicatorTone.warning => null,
      FieldIndicatorTone.error => AppIconId.releaseAlert,
    };
    return Semantics(
      container: true,
      label: indicator.label,
      excludeSemantics: true,
      // Same height as the single-line Input Container beside it; the stroke
      // sits inside the frame, as there.
      child: DecoratedBox(
        decoration: decoration,
        child: ConstrainedBox(
          key: const ValueKey('field-validation-indicator'),
          constraints: const BoxConstraints(
            minWidth: LabelFieldTokens.indicatorMinWidth,
            minHeight: _labeledSingleLineHeight,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: LabelFieldTokens.padding,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  AssetAppIcon(
                    icon,
                    size: LabelFieldTokens.indicatorIcon,
                    color: style.color,
                  ),
                  const SizedBox(width: LabelFieldTokens.indicatorContentGap),
                ],
                Text(indicator.label, maxLines: 1, style: style),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
