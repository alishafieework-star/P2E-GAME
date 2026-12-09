import '../../theme/skin_theme.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../identity/element_identity.dart';
import '../../identity/generated/design_source.g.dart';
import '../../tokens/field_spec.dart';
import 'field_identity.dart';

/// Radio mark presentation. [legacy] keeps the field-spec (7PGTHT5) look;
/// [master] follows Master Radio Button 16481:4815 (24px mark, 2px ring,
/// 5px inset) and is opt-in until OD-03 call-site migration (P4/FAM-05).
enum AppRadioStyle { legacy, master }

class AppRadioPresentation extends StatelessWidget {
  const AppRadioPresentation({
    super.key,
    required this.spec,
    required this.label,
    this.requirement = FieldRequirement.optional,
    this.requirementLabels,
    this.showRequirement = false,
    this.duration = Duration.zero,
    this.visualKey,
  });
  final FieldSpec spec;
  final String label;
  final FieldRequirement requirement;
  final FieldRequirementLabels? requirementLabels;
  final bool showRequirement;
  final Duration duration;
  final Key? visualKey;
  @override
  Widget build(BuildContext context) {
    final spec = this.spec.withSkin(SkinTheme.of(context));
    if (showRequirement && requirementLabels == null) {
      throw ArgumentError('Visible requirement needs localized labels');
    }
    final inner = spec.part('radioInner')!, effects = inner['effects'] as List;
    final selected = (spec.data['state'] as String).startsWith('Selected');
    final effect = effects.isEmpty ? null : effects.first as Map;
    final inset = (effect?['spread'] as num? ?? 0).toDouble(),
        radius = spec.number('radioInner', 'cornerRadius');
    final ring = selected && effect != null
        ? Color.from(
            alpha: (effect['color']['a'] as num).toDouble(),
            red: (effect['color']['r'] as num).toDouble(),
            green: (effect['color']['g'] as num).toDouble(),
            blue: (effect['color']['b'] as num).toDouble(),
          )
        : null;
    final ringColor = spec.derived
        ? spec.paint({
            'fills': [
              {
                'type': 'SOLID',
                'color': effect?['color'],
                'boundVariables': {
                  'color': (effect?['boundVariables']?['color'] as Map?),
                },
                'opacity': 1,
              },
            ],
          }, 'fills')
        : ring == null
        ? null
        : skinPaint(spec.skin, spec.brightness, ring);
    final icon = DecoratedBox(
      decoration: BoxDecoration(
        color: selected ? ringColor : spec.color('radioInner'),
        border: Border.all(
          color: spec.color('radioInner', stroke: true)!,
          width: spec.number('radioInner', 'strokeWeight'),
        ),
        borderRadius: BorderRadiusDirectional.all(Radius.circular(radius)),
      ),
      child: SizedBox(
        width: spec.number('radioInner', 'width'),
        height: spec.number('radioInner', 'height'),
        child: selected
            ? Padding(
                padding: EdgeInsetsDirectional.all(inset),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: spec.color('radioInner'),
                    borderRadius: BorderRadiusDirectional.all(
                      Radius.circular((radius - inset).clamp(0, radius)),
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
    return Row(
      key: visualKey,
      children: [
        TweenAnimationBuilder<Decoration?>(
          tween: DecorationTween(
            end: BoxDecoration(
              color: spec.color('radioOuter'),
              borderRadius: BorderRadiusDirectional.all(
                Radius.circular(spec.number('radioOuter', 'cornerRadius')),
              ),
            ),
          ),
          duration: FieldMotion.effective(context, duration),
          curve: FieldMotion.curve,
          builder: (context, value, child) =>
              DecoratedBox(decoration: value!, child: child),
          child: Padding(padding: spec.padding('radioOuter'), child: icon),
        ),
        Expanded(
          child: Padding(
            padding: spec.padding('labelFrame'),
            child: Wrap(
              spacing: spec.number('labelFrame', 'itemSpacing'),
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  label,
                  style: spec.textStyle(
                    'label',
                    persian: Directionality.of(context) == TextDirection.rtl,
                  ),
                ),
                if (showRequirement)
                  Text(
                    requirementLabels!.forRequirement(requirement),
                    style: spec.textStyle(
                      'indicator',
                      persian: Directionality.of(context) == TextDirection.rtl,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RadioPolicy extends InheritedWidget {
  const _RadioPolicy({required this.allowDeselect, required super.child});
  final bool allowDeselect;
  @override
  bool updateShouldNotify(_RadioPolicy old) =>
      old.allowDeselect != allowDeselect;
}

class AppRadioGroup<T> extends StatelessWidget {
  const AppRadioGroup({
    super.key,
    required this.value,
    required this.onChanged,
    required this.child,
    this.allowDeselect = false,
  });
  final T? value;
  final ValueChanged<T?> onChanged;
  final Widget child;
  final bool allowDeselect;
  @override
  Widget build(BuildContext context) => _RadioPolicy(
    allowDeselect: allowDeselect,
    child: RadioGroup<T>(groupValue: value, onChanged: onChanged, child: child),
  );
}

class AppRadio<T> extends StatefulWidget {
  const AppRadio({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.value,
    required this.label,
    this.groupValue,
    this.onChanged,
    this.focusNode,
    this.enabled = true,
    this.requirement = FieldRequirement.optional,
    this.requirementLabels,
    this.showRequirement = false,
    this.onSnapshot,
    this.style = AppRadioStyle.legacy,
  });
  final AppRadioStyle style;
  final String elementId, label;
  final UiRuntimeLocator? runtimeLocator;
  final T value;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;
  final FocusNode? focusNode;
  final bool enabled, showRequirement;
  final FieldRequirement requirement;
  final FieldRequirementLabels? requirementLabels;
  final ValueChanged<FieldRuntimeSnapshot>? onSnapshot;
  @override
  State<AppRadio<T>> createState() => _AppRadioState<T>();
}

class _AppRadioState<T> extends State<AppRadio<T>> with RadioClient<T> {
  late FocusNode node;
  bool hover = false, focused = false;
  Duration duration = Duration.zero;
  Map<String, Object?>? published;
  @override
  T get radioValue => widget.value;
  @override
  bool get enabled => widget.enabled;
  @override
  bool get tristate =>
      context
          .dependOnInheritedWidgetOfExactType<_RadioPolicy>()
          ?.allowDeselect ??
      false;
  @override
  FocusNode get focusNode => node;
  @override
  void initState() {
    super.initState();
    node = widget.focusNode ?? FocusNode();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    registry = RadioGroup.maybeOf<T>(context);
  }

  @override
  void didUpdateWidget(AppRadio<T> old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      if (old.focusNode == null) node.dispose();
      node = widget.focusNode ?? FocusNode();
    }
    if (old.groupValue != widget.groupValue) duration = Duration.zero;
  }

  @override
  void dispose() {
    registry = null;
    if (widget.focusNode == null) node.dispose();
    super.dispose();
  }

  bool get selected =>
      (registry?.groupValue ?? widget.groupValue) == widget.value;
  void selectOption() {
    if (!enabled) return;
    duration = Duration.zero;
    final next = selected && tristate ? null : widget.value;
    if (registry != null) {
      registry!.onChanged(next);
    } else {
      widget.onChanged?.call(next);
    }
  }

  Widget _masterIdentity(BuildContext context, Widget child) {
    final fa = Directionality.of(context) == TextDirection.rtl;
    final hv = hover || focused;
    const en = {
      (false, false): '16481:4816',
      (false, true): '16481:4984',
      (true, false): '16481:4995',
      (true, true): '16481:5006',
    };
    const faIds = {
      (false, false): '21056:1149',
      (false, true): '21056:1160',
      (true, false): '21056:1171',
      (true, true): '21056:1182',
    };
    final name =
        '${selected ? 'Selected' : 'Not Selected'}'
        '${hv ? ' Hover' : ''}';
    return ElementIdentity(
      elementId: widget.elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: widget.runtimeLocator,
      ),
      componentId: 'control.radio',
      structureRef: 'radio.base',
      fileKey: DesignSource.masterFileKey,
      variantId: (fa ? faIds : en)[(selected, hv)],
      componentSetId: '16481:4815',
      rawSetName: 'Radio Button',
      rawVariantName: 'State=$name, Language=${fa ? 'FA' : 'EN'}',
      variants: {'state': name, 'type': enabled ? 'enabled' : 'disabled'},
      status: 'final',
      resolved: const {'status': 'final'},
      declared: {'enabled': enabled, 'selected': selected},
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = selected
        ? (hover || focused
              ? FieldVisualState.selectedHover
              : FieldVisualState.selected)
        : (hover || focused
              ? FieldVisualState.notSelectedHover
              : FieldVisualState.notSelected);
    final spec = FieldSpec.lookup(
      FieldFamily.radio,
      state,
      Theme.of(context).brightness,
    ).withSkin(SkinTheme.of(context));
    final snapshot = FieldRuntimeSnapshot(
      spec: spec,
      state: state,
      elementId: widget.elementId,
      locator: UiIdentityScope.resolve(
        context,
        override: widget.runtimeLocator,
      ),
      enabled: enabled,
      requirement: widget.requirement,
      focused: focused,
      selected: selected,
      showRequirement: widget.showRequirement,
      effectiveFontFamily: spec
          .textStyle(
            'label',
            persian: Directionality.of(context) == TextDirection.rtl,
          )
          .fontFamily,
      textScale: MediaQuery.textScalerOf(context).scale(1),
      motionReduced: MediaQuery.disableAnimationsOf(context),
      resolvedTypography: {
        'label': spec.typographyMetadata(
          'label',
          persian: Directionality.of(context) == TextDirection.rtl,
        ),
        'indicator': spec.typographyMetadata(
          'indicator',
          persian: Directionality.of(context) == TextDirection.rtl,
        ),
      },
      runtimeExtension: focused && !hover
          ? 'focus uses source hover paint'
          : null,
    );
    final descriptor = snapshot.toJson();
    if (!identityValueEquals(published, descriptor)) {
      published = descriptor;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onSnapshot?.call(snapshot);
      });
    }
    final semantics = Semantics(
      checked: selected,
      inMutuallyExclusiveGroup: true,
      enabled: enabled,
      label: widget.label,
      onTap: enabled ? selectOption : null,
      child: FocusableActionDetector(
        focusNode: node,
        enabled: enabled,
        onFocusChange: (v) => setState(() => focused = v),
        onShowHoverHighlight: (v) => setState(() {
          hover = v;
          duration = FieldMotion.hover;
        }),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              selectOption();
              return null;
            },
          ),
        },
        child: GestureDetector(
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? selectOption : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: FieldMotion.tapExtent),
            child: ExcludeSemantics(
              child: widget.style == AppRadioStyle.master
                  ? Center(
                      child: _MasterRadioRow(
                        label: widget.label,
                        selected: selected,
                        hover: hover || focused,
                        enabled: enabled,
                        requirement: widget.requirement,
                        requirementLabels: widget.requirementLabels,
                        showRequirement: widget.showRequirement,
                        visualKey: ValueKey('${widget.elementId}.visual'),
                        textSpec: spec,
                      ),
                    )
                  : AppRadioPresentation(
                      spec: spec,
                      label: widget.label,
                      requirement: widget.requirement,
                      requirementLabels: widget.requirementLabels,
                      showRequirement: widget.showRequirement,
                      duration: duration,
                      visualKey: ValueKey('${widget.elementId}.visual'),
                    ),
            ),
          ),
        ),
      ),
    );
    if (widget.style == AppRadioStyle.master) {
      return _masterIdentity(context, semantics);
    }
    return snapshot.wrap(semantics);
  }
}

/// Master Radio Button row: 40px row = 8px padding + 24px mark; label Outfit
/// Regular 16 On Surface/Base; hover fill Surface Container/Base (radius 40).
class _MasterRadioRow extends StatelessWidget {
  const _MasterRadioRow({
    required this.label,
    required this.selected,
    required this.hover,
    required this.enabled,
    required this.requirement,
    required this.requirementLabels,
    required this.showRequirement,
    required this.visualKey,
    required this.textSpec,
  });
  final String label;
  final bool selected, hover, enabled, showRequirement;
  final FieldRequirement requirement;
  final FieldRequirementLabels? requirementLabels;
  final Key visualKey;
  final FieldSpec textSpec;
  @override
  Widget build(BuildContext context) {
    final colors = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final mark = _MasterMarkBox(
      selected: selected,
      enabled: enabled,
      duration: Duration.zero,
    );
    return Container(
      key: visualKey,
      decoration: BoxDecoration(
        color: hover ? colors.color('Surface Container/Base') : null,
        borderRadius: BorderRadiusDirectional.circular(40),
      ),
      child: Row(
        children: [
          Padding(padding: const EdgeInsetsDirectional.all(8), child: mark),
          Expanded(
            child: Wrap(
              spacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  label,
                  style: textSpec
                      .textStyle('label', persian: rtl)
                      .copyWith(color: colors.color('On Surface/Base')),
                ),
                if (showRequirement)
                  Text(
                    requirementLabels!.forRequirement(requirement),
                    style: textSpec
                        .textStyle('indicator', persian: rtl)
                        .copyWith(color: colors.color('On Surface/Muted')),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Master Radio Button mark (`16481:4815`) on its own, for a row that owns
/// selection and semantics itself (Payment Method FIG-104, D-405): 24px mark,
/// 2px Outline/Base ring with radius 10, and a 5px inset On Surface/Emphasis
/// square when selected. Presentational: no gesture, focus or semantics.
/// [duration] fades the inner square (caller-owned engineering motion; zero
/// jumps). Disabled renders at 40%, as on Master.
class AppRadioMark extends StatelessWidget {
  const AppRadioMark({
    super.key,
    required this.elementId,
    required this.selected,
    this.enabled = true,
    this.duration = Duration.zero,
    this.runtimeLocator,
  });

  final String elementId;
  final bool selected, enabled;
  final Duration duration;
  final UiRuntimeLocator? runtimeLocator;

  @override
  Widget build(BuildContext context) {
    final fa = Directionality.of(context) == TextDirection.rtl;
    final name = selected ? 'Selected' : 'Not Selected';
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(
        context,
        override: runtimeLocator,
      ),
      componentId: 'control.radio-mark',
      structureRef: 'radio.mark',
      fileKey: DesignSource.masterFileKey,
      variantId: fa
          ? (selected ? '21056:1171' : '21056:1149')
          : (selected ? '16481:4995' : '16481:4816'),
      componentSetId: '16481:4815',
      rawSetName: 'Radio Button',
      rawVariantName: 'State=$name, Language=${fa ? 'FA' : 'EN'}',
      variants: {'state': name, 'type': enabled ? 'enabled' : 'disabled'},
      status: 'final',
      resolved: const {'status': 'final'},
      declared: {'enabled': enabled, 'selected': selected},
      child: _MasterMarkBox(
        selected: selected,
        enabled: enabled,
        duration: duration,
      ),
    );
  }
}

class _MasterMarkBox extends StatelessWidget {
  const _MasterMarkBox({
    required this.selected,
    required this.enabled,
    required this.duration,
  });
  final bool selected, enabled;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final colors = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness);
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Container(
        key: const ValueKey('radio-master-mark'),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          borderRadius: BorderRadiusDirectional.circular(10),
          border: Border.all(color: colors.color('Outline/Base'), width: 2),
        ),
        // Master Radio `19875:20` Selected: the 5px Surface Container/High
        // inset shadow starts at the outer edge, under the 2px ring, so 3px of
        // it show inside the ring around a 14×14 On Surface/Emphasis square
        // (inset 5; radius 10 − 5 = 5), as the Master render draws it (D-445;
        // D-408 measured the shadow from inside the ring).
        child: AnimatedOpacity(
          opacity: selected ? 1 : 0,
          duration: duration,
          curve: FieldMotion.curve,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.color('Surface Container/High'),
              borderRadius: BorderRadiusDirectional.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(3),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.color('On Surface/Emphasis'),
                  borderRadius: BorderRadiusDirectional.circular(5),
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
