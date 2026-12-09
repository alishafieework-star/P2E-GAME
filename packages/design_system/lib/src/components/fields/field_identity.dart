import 'package:flutter/widgets.dart';

import '../../identity/element_identity.dart';
import '../../identity/generated/design_source.g.dart';
import '../../tokens/field_spec.dart';

/// D-417: a Figma Master source that replaces the generated field spec's
/// historical source for one presentation.
class FieldMasterSource {
  const FieldMasterSource._(this.variantId, this.rawVariantName);

  static const fileKey = DesignSource.masterFileKey;
  static const setId = '18994:23694';
  static const rawSetName = 'Base Label Text Field';

  /// Master Base Label Text Field: State × Language.
  factory FieldMasterSource.baseLabel({
    required FieldBaseLabelState state,
    required bool persian,
  }) {
    final ids = persian ? _fa : _en;
    final name = switch (state) {
      FieldBaseLabelState.defaultState => 'Default',
      FieldBaseLabelState.focused => 'Focused',
      FieldBaseLabelState.written => 'Written',
      FieldBaseLabelState.success => 'Success',
      FieldBaseLabelState.warning => 'Warning',
      FieldBaseLabelState.error => 'Error',
    };
    return FieldMasterSource._(
      ids[state.index],
      'State=$name, Language=${persian ? 'FA' : 'EN'}',
    );
  }

  static const _en = [
    '18994:23695',
    '18994:23724',
    '18994:23753',
    '18994:23782',
    '18994:23811',
    '18994:23838',
  ];
  static const _fa = [
    '21056:1383',
    '21056:1411',
    '21056:1439',
    '21056:1467',
    '21056:1495',
    '21056:1521',
  ];

  final String variantId, rawVariantName;
}

/// Master Base Label Text Field `State` axis.
enum FieldBaseLabelState {
  defaultState,
  focused,
  written,
  success,
  warning,
  error,
}

/// Safe metadata: never includes entered text, passwords, OTP codes or messages.
class FieldRuntimeSnapshot {
  const FieldRuntimeSnapshot({
    required this.spec,
    required this.state,
    required this.elementId,
    this.locator,
    this.validation = FieldValidation.neutral,
    this.requirement = FieldRequirement.optional,
    this.supporting = false,
    this.supportingIcon = false,
    this.focused = false,
    this.hasContent = false,
    this.enabled = true,
    this.readOnly = false,
    this.passwordVisible,
    this.codeLength,
    this.complete,
    this.selected,
    this.runtimeExtension,
    this.showRequirement = false,
    this.effectiveFontFamily,
    this.textScale = 1,
    this.motionReduced = false,
    this.resolvedTypography = const {},
    this.resolvedPresentation = const {},
    this.identifierPrivacy = false,
    this.feedbackTone,
    this.masterSource,
  });
  final FieldSpec spec;
  final FieldVisualState state;
  final String elementId;
  final UiRuntimeLocator? locator;
  final FieldValidation validation;
  final FieldRequirement requirement;
  final bool supporting, supportingIcon, focused, hasContent, enabled, readOnly;
  final bool? passwordVisible, complete, selected;
  final int? codeLength;
  final String? runtimeExtension;
  final bool showRequirement, motionReduced;
  final String? effectiveFontFamily;
  final double textScale;
  final Map<String, Object?> resolvedTypography;
  final Map<String, Object?> resolvedPresentation;
  final bool identifierPrivacy;

  /// D-069: omitted for the source tone so existing snapshots stay stable.
  final AppOtpFeedbackTone? feedbackTone;

  /// D-417: when set, identity points at this Master node. Base Label has no
  /// read-only state, so read-only stays covered by the matching visual state.
  final FieldMasterSource? masterSource;
  String get componentId => switch (spec.family) {
    FieldFamily.textField => 'text-field.general',
    FieldFamily.password => 'text-field.password',
    FieldFamily.otp =>
      runtimeExtension?.startsWith('otp-group') == true
          ? 'text-field.otp-group'
          : 'text-field.otp',
    FieldFamily.radio => 'radio.base',
  };
  bool get sourceCovered => masterSource != null
      ? enabled
      : !spec.derived && enabled && !readOnly && runtimeExtension == null;
  String get _fileKey => masterSource != null
      ? FieldMasterSource.fileKey
      : spec.data['fileKey'] as String;
  String? get _variantId =>
      !sourceCovered ? null : masterSource?.variantId ?? spec.sourceId;
  String? get _setId => !sourceCovered
      ? null
      : (masterSource != null ? FieldMasterSource.setId : spec.setId);
  String? get _rawSetName => !sourceCovered
      ? null
      : masterSource != null
      ? FieldMasterSource.rawSetName
      : spec.data['setName'] as String;
  String? get _rawVariantName =>
      !sourceCovered ? null : masterSource?.rawVariantName ?? spec.rawName;
  Map<String, Object?> toJson() => {
    'component': componentId,
    'elementId': elementId,
    'runtimeLocator': locator?.toJson(),
    'fileKey': _fileKey,
    'variantId': _variantId,
    'setId': _setId,
    'rawSetName': _rawSetName,
    'rawVariantName': _rawVariantName,
    'basisVariantId': spec.basisId,
    'sourceCovered': sourceCovered,
    'runtimeExtension': runtimeExtension,
    'state': state.name,
    'validation': validation.name,
    'requirement': requirement.name,
    'requirementIndicatorVisible': showRequirement,
    'effectiveFontFamily': effectiveFontFamily,
    'textScale': textScale,
    'motionReduced': motionReduced,
    'resolvedTypography': resolvedTypography,
    if (resolvedPresentation.isNotEmpty)
      'resolvedPresentation': resolvedPresentation,
    'supporting': supporting,
    'supportingIcon': supportingIcon,
    'focused': focused,
    'hasContent': hasContent,
    'enabled': enabled,
    'readOnly': readOnly,
    'passwordVisible': passwordVisible,
    'codeLength': codeLength,
    'complete': complete,
    'selected': selected,
    if (feedbackTone == AppOtpFeedbackTone.status)
      'feedbackTone': feedbackTone!.name,
  };
  Widget wrap(Widget child, {String? slotPath}) => ElementIdentity(
    elementId: elementId,
    runtimeLocator: slotPath == null ? locator : locator?.slot(slotPath),
    componentId: componentId,
    structureRef: spec.family == FieldFamily.radio
        ? 'radio.base'
        : '$componentId.base',
    fileKey: _fileKey,
    variantId: _variantId,
    componentSetId: _setId,
    rawSetName: _rawSetName ?? 'engineering-derived',
    rawVariantName: _rawVariantName ?? 'engineering-derived',
    variants: {
      'state': state.name,
      'validation': validation.name,
      'type': enabled ? 'enabled' : 'disabled',
      if (feedbackTone == AppOtpFeedbackTone.status)
        'feedbackTone': feedbackTone!.name,
    },
    resolved: {
      'field': {
        'value': {
          ...toJson(),
          if (slotPath != null)
            'runtimeLocator': locator?.slot(slotPath).toJson(),
        },
        'origin': 'runtime-resolver',
      },
    },
    declared: {
      if (identifierPrivacy) 'privacy': 'identifier',
      if (identifierPrivacy) 'displayMask': '••••',
    },
    child: child,
  );
}
