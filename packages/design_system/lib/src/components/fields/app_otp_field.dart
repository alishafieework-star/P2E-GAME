import 'dart:async';
import 'dart:math' as math;

import '../../tokens/generated/components/interaction_tokens.g.dart';
import '../../tokens/generated/components/modal_field_tokens.g.dart';

import '../../theme/skin_theme.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../icons/app_icon.dart';
import '../../identity/element_identity.dart';
import '../../tokens/field_spec.dart';
import 'field_identity.dart';
import 'input_lease.dart';

Color? otpStatusAccent(FieldSpec spec, AppOtpFeedbackTone tone) {
  if (tone != AppOtpFeedbackTone.status || spec.skin == null) return null;
  final role = switch (spec.data['state']) {
    'Success' => 'Actions/Success/On Container',
    'Error' => 'Actions/Error/On Container',
    _ => null,
  };
  if (role == null) return null;
  return spec.skin!.valuesFor(spec.brightness).color(role);
}

// OVERRIDE(O-003): OTP okWave motion from HTML prototype (420ms, 45ms stagger, -6px lift, 1.04 scale).
const _otpWaveDuration = Duration(milliseconds: 420);
const _otpWaveStagger = Duration(milliseconds: 45);
const _otpWavePeakTime = 0.4;
const _otpWaveLift = -6.0;
const _otpWaveScale = 0.04;

class AppOtpCell extends StatefulWidget {
  const AppOtpCell({
    super.key,
    required this.spec,
    this.value = '',
    this.visualKey,
    this.feedbackTone = AppOtpFeedbackTone.source,
    this.index = 0,
  });

  final FieldSpec spec;
  final String value;
  final Key? visualKey;
  final AppOtpFeedbackTone feedbackTone;
  final int index;

  @override
  State<AppOtpCell> createState() => _AppOtpCellState();
}

class _AppOtpCellState extends State<AppOtpCell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wave;
  Timer? _staggerTimer;
  bool _showSuccessVisual = false;
  FieldSpec? _previousSpec;

  @override
  void initState() {
    super.initState();
    _wave = AnimationController(vsync: this, duration: _otpWaveDuration);
    if (widget.spec.data['state'] == 'Success') {
      _showSuccessVisual = true;
    } else {
      _previousSpec = widget.spec;
    }
  }

  @override
  void didUpdateWidget(AppOtpCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    final wasSuccess = oldWidget.spec.data['state'] == 'Success';
    final isSuccess = widget.spec.data['state'] == 'Success';
    if (!wasSuccess) {
      _previousSpec = oldWidget.spec;
    }
    if (!wasSuccess && isSuccess) {
      _triggerSuccessWave();
    } else if (!isSuccess) {
      _staggerTimer?.cancel();
      _wave.reset();
      _showSuccessVisual = false;
      _previousSpec = widget.spec;
    }
  }

  void _triggerSuccessWave() {
    _staggerTimer?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) {
      _showSuccessVisual = true;
      return;
    }
    final delay = _otpWaveStagger * widget.index;
    if (delay == Duration.zero) {
      _showSuccessVisual = true;
      _wave.forward(from: 0);
    } else {
      _showSuccessVisual = false;
      _staggerTimer = Timer(delay, () {
        if (!mounted) return;
        setState(() {
          _showSuccessVisual = true;
        });
        _wave.forward(from: 0);
      });
    }
  }

  @override
  void dispose() {
    _staggerTimer?.cancel();
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveSpec =
        (_showSuccessVisual ? widget.spec : (_previousSpec ?? widget.spec))
            .withSkin(SkinTheme.of(context));
    final state = effectiveSpec.data['state'],
        active = state == 'Focused' || state == 'Edit';
    final accent = otpStatusAccent(effectiveSpec, widget.feedbackTone);

    final bool isSuccess = _showSuccessVisual && state == 'Success';

    final Widget innerContent = isSuccess
        ? KeyedSubtree(
            key: const ValueKey('otp.cell.icon'),
            child: AssetAppIcon(
              effectiveSpec.icon(effectiveSpec.icons.single).id,
              style: AppIconStyle.values.byName(
                effectiveSpec.icons.single['style'] as String,
              ),
              size: (effectiveSpec.icons.single['width'] as num).toDouble(),
              color:
                  accent ?? effectiveSpec.iconPaint(effectiveSpec.icons.single),
            ),
          )
        : KeyedSubtree(
            key: const ValueKey('otp.cell.text'),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.value.isNotEmpty)
                  Text(
                    widget.value,
                    style: effectiveSpec
                        .textStyle(
                          'otpText',
                          persian:
                              Directionality.of(context) == TextDirection.rtl,
                        )
                        .copyWith(color: accent),
                  ),
                if (active)
                  ColoredBox(
                    color: effectiveSpec.paint(
                      effectiveSpec.part('caret'),
                      'strokes',
                    )!,
                    child: SizedBox(
                      width: effectiveSpec.number('caret', 'strokeWeight'),
                      height: effectiveSpec.number('caret', 'width'),
                    ),
                  ),
              ],
            ),
          );

    final animatedChild = AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 200),
      transitionBuilder: (child, animation) {
        return ScaleTransition(
          scale: CurvedAnimation(
            parent: animation,
            curve: ControlCurves.spring,
          ),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: innerContent,
    );

    final boxDecoration = BoxDecoration(
      color: effectiveSpec.color('body'),
      border: Border.all(
        // D-447: Master OTP Error (18832:8109) binds Outline/Variant; the
        // legacy 2026-10-20 snapshot row still binds Outline/Base.
        color:
            accent ??
            (state == 'Error'
                ? ControlRoles.outlineVariant.resolve(context)
                : effectiveSpec.color('body', stroke: true)!),
        width: effectiveSpec.number('body', 'strokeWeight'),
      ),
      borderRadius: BorderRadiusDirectional.all(
        Radius.circular(effectiveSpec.number('body', 'cornerRadius')),
      ),
    );

    final decoratedCell = TweenAnimationBuilder<Decoration?>(
      tween: DecorationTween(end: boxDecoration),
      duration: FieldMotion.effective(
        context,
        widget.feedbackTone == AppOtpFeedbackTone.status
            ? FieldMotion.statusColor
            : FieldMotion.color,
      ),
      curve: FieldMotion.curve,
      builder: (context, value, child) =>
          DecoratedBox(decoration: value!, child: child),
      child: SizedBox(
        key: widget.visualKey,
        width: effectiveSpec.number('body', 'width'),
        height: effectiveSpec.number('body', 'height'),
        child: Center(child: animatedChild),
      ),
    );

    return AnimatedBuilder(
      animation: _wave,
      builder: (context, child) {
        final t = _wave.value;
        var progress = 0.0;
        if (_wave.isAnimating || t > 0) {
          if (t <= _otpWavePeakTime) {
            final seg = (t / _otpWavePeakTime).clamp(0.0, 1.0);
            progress = ControlCurves.spring.transform(seg);
          } else {
            final seg = ((t - _otpWavePeakTime) / (1.0 - _otpWavePeakTime))
                .clamp(0.0, 1.0);
            progress = 1.0 - ControlCurves.spring.transform(seg);
          }
        }
        final dy = _otpWaveLift * progress;
        final scale = 1.0 + _otpWaveScale * progress;

        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: decoratedCell,
    );
  }
}

class AppOtpField extends StatefulWidget {
  const AppOtpField({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.label,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.feedback = const FieldFeedback.neutral(),
    this.supportingText,
    this.inputFormatters = const [],
    this.keyboardType = TextInputType.text,
    this.autofillHints = const [AutofillHints.oneTimeCode],
    this.enabled = true,
    this.readOnly = false,
    this.sourceDivider = false,
    this.feedbackTone = AppOtpFeedbackTone.source,
    this.onChanged,
    this.onCompleted,
    this.rejectionEpoch = 0,
    this.onSnapshot,
    this.displayCharacter,
  }) : assert(length > 0);
  final String elementId, label;
  final UiRuntimeLocator? runtimeLocator;
  final int length;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final FieldFeedback feedback;
  final int rejectionEpoch;
  final String? supportingText;
  final List<TextInputFormatter> inputFormatters;
  final TextInputType keyboardType;
  final Iterable<String> autofillHints;
  final bool enabled, readOnly, sourceDivider;
  final AppOtpFeedbackTone feedbackTone;
  final ValueChanged<String>? onChanged, onCompleted;
  final ValueChanged<FieldRuntimeSnapshot>? onSnapshot;

  /// How a cell shows its character (D-498): the caller supplies the display
  /// digits of its locale. The controller value is never changed, so the
  /// code that is sent stays ASCII. Null shows the character as typed.
  final String Function(String character)? displayCharacter;
  @override
  State<AppOtpField> createState() => _AppOtpFieldState();
}

class _AppOtpFieldState extends State<AppOtpField>
    with SingleTickerProviderStateMixin {
  late InputLease lease;
  late final AnimationController shake;
  String? lastComplete;
  Map<String, Object?>? published;
  late String previousText;
  int? tapped;
  @override
  void initState() {
    super.initState();
    lease = InputLease(widget.controller, widget.focusNode, changed);
    previousText = lease.controller.text;
    shake = AnimationController(vsync: this, duration: FieldMotion.statusShake);
  }

  void _enterError(AppOtpField previous) {
    final entered =
        widget.feedbackTone == AppOtpFeedbackTone.status &&
        widget.feedback.validation == FieldValidation.error &&
        (previous.feedback.validation != FieldValidation.error ||
            previous.rejectionEpoch != widget.rejectionEpoch);
    if (!entered) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      shake.value = 0;
      return;
    }
    shake.forward(from: 0);
  }

  @override
  void didUpdateWidget(AppOtpField old) {
    super.didUpdateWidget(old);
    lease.update(widget.controller, widget.focusNode);
    if (old.length != widget.length) lastComplete = null;
    _enterError(old);
  }

  @override
  void dispose() {
    shake.dispose();
    lease.dispose();
    super.dispose();
  }

  void changed() {
    if (!mounted) return;
    setState(() {});
    final text = lease.controller.text;
    if (text == previousText) return;
    previousText = text;
    if (text.characters.length != widget.length) {
      lastComplete = null;
    } else if (lastComplete != text) {
      lastComplete = text;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && lastComplete == text) widget.onCompleted?.call(text);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.length <= 0) throw ArgumentError.value(widget.length, 'length');
    final brightness = Theme.of(context).brightness,
        chars = lease.controller.text.characters.toList();
    // D-484: the highlighted cell is the one Backspace deletes. A selected
    // character is its own cell; a cursor after a character belongs to that
    // character; at the end of the text the next empty cell is highlighted.
    final selection = lease.controller.selection;
    int cellsBefore(int offset) => lease.controller.text
        .substring(0, offset.clamp(0, lease.controller.text.length))
        .characters
        .length;
    final cursor = cellsBefore(selection.start);
    final active = lease.focus.hasFocus
        ? (!selection.isCollapsed || cursor == 0 || cursor >= chars.length
                  ? cursor
                  : cursor - 1)
              .clamp(0, widget.length - 1)
        : -1;
    final state = FieldStateMapper.otp(
      active: lease.focus.hasFocus,
      populated: chars.isNotEmpty,
      validation: widget.feedback.validation,
    );
    final spec = FieldSpec.lookup(
          FieldFamily.otp,
          state,
          brightness,
        ).withSkin(SkinTheme.of(context)),
        composition = FieldMotion.otpComposition;
    final message = widget.feedback.supporting(widget.supportingText);
    final snapshot = FieldRuntimeSnapshot(
      spec: spec,
      state: state,
      elementId: widget.elementId,
      locator: UiIdentityScope.resolve(
        context,
        override: widget.runtimeLocator,
      ),
      validation: widget.feedback.validation,
      focused: lease.focus.hasFocus,
      hasContent: chars.isNotEmpty,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      codeLength: widget.length,
      complete: chars.length == widget.length,
      supporting: message?.trim().isNotEmpty ?? false,
      effectiveFontFamily: spec
          .textStyle(
            'otpText',
            persian: Directionality.of(context) == TextDirection.rtl,
          )
          .fontFamily,
      textScale: MediaQuery.textScalerOf(context).scale(1),
      motionReduced: MediaQuery.disableAnimationsOf(context),
      feedbackTone: widget.feedbackTone,
      resolvedTypography: {
        'otpText': spec.typographyMetadata('otpText'),
        if (message?.trim().isNotEmpty ?? false)
          'groupHelper':
              FieldSpec.lookup(
                    FieldFamily.textField,
                    widget.feedback.validation == FieldValidation.error
                        ? FieldVisualState.error
                        : FieldVisualState.defaultState,
                    brightness,
                  )
                  .withSkin(SkinTheme.of(context))
                  .typographyMetadata(
                    'supportText',
                    persian: Directionality.of(context) == TextDirection.rtl,
                  ),
      },
      runtimeExtension: 'otp-group composition; cell basis only',
    );
    final descriptor = snapshot.toJson();
    if (!identityValueEquals(published, descriptor)) {
      published = descriptor;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onSnapshot?.call(snapshot);
      });
    }
    const gap = OtpMasterGeometry.gap;
    final dividerSpan = widget.sourceDivider
        ? OtpMasterGeometry.dividerWidth + gap
        : 0.0;
    final children = <Widget>[];
    for (var i = 0; i < widget.length; i++) {
      if (i > 0) children.add(const SizedBox(width: gap));
      if (widget.sourceDivider && i == OtpMasterGeometry.dividerAfter) {
        final line = composition['dividerLine'] as Map<String, dynamic>;
        children.add(
          DecoratedBox(
            decoration: BoxDecoration(
              color: spec.paint(line, 'strokes'),
              borderRadius: const BorderRadiusDirectional.all(
                Radius.circular(OtpMasterGeometry.dividerStroke / 2),
              ),
            ),
            child: const SizedBox(
              width: OtpMasterGeometry.dividerWidth,
              height: OtpMasterGeometry.dividerStroke,
            ),
          ),
        );
        children.add(const SizedBox(width: gap));
      }
      final cellState = FieldStateMapper.otp(
        active: active == i,
        populated: i < chars.length,
        validation: widget.feedback.validation,
      );
      final cellSpec = FieldSpec.lookup(
        FieldFamily.otp,
        cellState,
        brightness,
      ).withSkin(SkinTheme.of(context));
      children.add(
        Expanded(
          child:
              FieldRuntimeSnapshot(
                spec: cellSpec,
                state: cellState,
                elementId: widget.elementId,
                locator: snapshot.locator,
                validation: widget.feedback.validation,
                enabled: widget.enabled,
                readOnly: widget.readOnly,
                focused: active == i,
                hasContent: i < chars.length,
                feedbackTone: widget.feedbackTone,
              ).wrap(
                AppOtpCell(
                  spec: cellSpec,
                  value: i < chars.length
                      ? (widget.displayCharacter?.call(chars[i]) ?? chars[i])
                      : '',
                  visualKey: ValueKey('${widget.elementId}.cell.$i'),
                  feedbackTone: widget.feedbackTone,
                ),
                slotPath: 'cells.cell${i + 1}',
              ),
        ),
      );
    }
    // PHYSICAL: logical code order is LTR regardless of the surrounding UI.
    final cells = Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: OtpMasterGeometry.height,
        child: Row(children: children),
      ),
    );
    final editor = TextField(
      key: ValueKey('${widget.elementId}.editor'),
      controller: lease.controller,
      focusNode: lease.focus,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      keyboardType: widget.keyboardType,
      autofillHints: widget.autofillHints,
      // P9: a one-time code is never learned, suggested or auto-corrected.
      autocorrect: false,
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      textDirection: TextDirection.ltr,
      inputFormatters: [
        ...widget.inputFormatters,
        LengthLimitingTextInputFormatter(widget.length),
      ],
      onChanged: widget.onChanged,
      onTap: () {
        if (tapped != null) {
          // A filled cell is selected, so typing replaces it and Backspace
          // deletes it. An empty cell continues at the end.
          final index = tapped!.clamp(0, chars.length);
          final start = chars.take(index).join().length;
          lease.controller.selection = TextSelection(
            baseOffset: start,
            extentOffset: index < chars.length
                ? start + chars[index].length
                : start,
          );
        }
      },
      style: spec.textStyle(
        'otpText',
        persian: Directionality.of(context) == TextDirection.rtl,
      ),
      decoration: const InputDecoration.collapsed(hintText: ''),
    );
    return snapshot.wrap(
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            label: widget.label,
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Master cells share the available width; an unbounded
                // parent gets the Master frame width.
                final width = constraints.hasBoundedWidth
                    ? constraints.maxWidth
                    : OtpMasterGeometry.width;
                final cellWidth =
                    (width - (widget.length - 1) * gap - dividerSpan) /
                    widget.length;
                final group = Listener(
                  onPointerDown: (event) {
                    final pitch = cellWidth + gap;
                    var x = event.localPosition.dx;
                    if (widget.sourceDivider && x > pitch) x -= dividerSpan;
                    tapped = (x / pitch).floor().clamp(0, widget.length);
                  },
                  child: AnimatedBuilder(
                    animation: shake,
                    builder: (context, child) {
                      // PHYSICAL: the shake is a horizontal pixel offset, not a
                      // directional layout change (D-069).
                      final t = shake.value;
                      final dx =
                          widget.feedbackTone == AppOtpFeedbackTone.status
                          ? FieldMotion.statusShakeAmplitude *
                                math.sin(
                                  FieldMotion.statusShakeCycles *
                                      2 *
                                      math.pi *
                                      t,
                                ) *
                                (1 - t)
                          : 0.0;
                      return Transform.translate(
                        key: const ValueKey('otp.shake'),
                        offset: Offset(dx, 0),
                        child: child,
                      );
                    },
                    child: Stack(
                      key: ValueKey('${widget.elementId}.visual'),
                      children: [
                        ExcludeSemantics(child: cells),
                        Positioned.fill(
                          child: Opacity(
                            opacity: 0,
                            alwaysIncludeSemantics: true,
                            child: editor,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
                return SizedBox(width: width, child: group);
              },
            ),
          ),
          if (message != null && message.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                top: OtpMasterGeometry.gap,
              ),
              child: _OtpSupport(
                message: message,
                validation: widget.feedback.validation,
                // Master OTP Field "Supporting Text Container" (18832:8122)
                // is the Text Field support box; the status tone keeps its
                // plain message (Auth, Shop).
                boxed: widget.feedbackTone == AppOtpFeedbackTone.source,
              ),
            ),
        ],
      ),
    );
  }
}

class _OtpSupport extends StatelessWidget {
  const _OtpSupport({
    required this.message,
    required this.validation,
    required this.boxed,
  });
  final String message;
  final FieldValidation validation;
  final bool boxed;

  @override
  Widget build(BuildContext context) {
    final persian = Directionality.of(context) == TextDirection.rtl;
    final spec = FieldSpec.lookup(
      FieldFamily.textField,
      validation == FieldValidation.error
          ? FieldVisualState.error
          : FieldVisualState.defaultState,
      Theme.of(context).brightness,
    ).withSkin(SkinTheme.of(context));
    final style = spec.textStyle('supportText', persian: persian);
    final text = Semantics(
      liveRegion: validation == FieldValidation.error,
      child: Text(message, style: style),
    );
    if (!boxed) return text;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: spec.color('support'),
        borderRadius: BorderRadiusDirectional.all(
          Radius.circular(spec.number('support', 'cornerRadius')),
        ),
      ),
      child: Padding(
        key: const ValueKey('otp-supporting'),
        padding: spec.padding('support'),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (spec.icons.isNotEmpty) ...[
              AssetAppIcon(
                spec.icon(spec.icons.last).id,
                style: AppIconStyle.values.byName(
                  spec.icons.last['style'] as String,
                ),
                size: (spec.icons.last['width'] as num).toDouble(),
                color: style.color,
              ),
              SizedBox(width: spec.number('support', 'itemSpacing')),
            ],
            Expanded(child: text),
          ],
        ),
      ),
    );
  }
}
