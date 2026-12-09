// GENERATED from design/engineering/shop_components.json
// by tool/tokens/generate_shop_components.cjs. Do not edit.
// Source: design/engineering/shop_components.json (Shop wireframe frames, not Figma variables).
// Snapshot: engineering file; values identical to Shop* tokens (ADR-DS-03).
// Layer: component (L1)
import 'package:flutter/painting.dart';

import '../../../theme/bundled_typography.dart';
import '../../../theme/themed_role.dart';

/// Semantic roles used by Design System sheets and fields.
abstract final class ControlRoles {
  static const surface = ThemedRole(
    dark: 'Surface Container/Base',
    light: 'Surface Container/Base',
  );
  static const outlineVariant = ThemedRole(
    dark: 'Outline/Variant',
    light: 'Outline/Variant',
  );
  static const onSurfaceMuted = ThemedRole(
    dark: 'On Surface/Muted',
    light: 'On Surface/Muted',
  );
  static const emphasis = ThemedRole(
    dark: 'On Surface/Emphasis',
    light: 'On Surface/Emphasis',
  );
}

abstract final class BoxedFieldTokens {
  static const height = 52.0;
  static const radius = 16.0;
  static const inset = 14.0;
  static const stroke = 1.5;
  static const mark = 24.0;
  static const gap = 12.0;
  static const focusAccent = ThemedPaint(
    dark: RawPaint(Color(0xFF00A6F4), fallbackRole: 'Primary/Teal'),
    light: RawPaint(Color(0xFF00A6F4), fallbackRole: 'Primary/Teal'),
  );
  static final input = BundledTypography.resolve(
    const TextStyle(
      fontFamily: 'Outfit',
      package: 'p2e_design_system',
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 20 / 16,
      letterSpacing: -0.64,
    ),
  );
}

abstract final class ModalSheetTokens {
  static const scrimAlpha = 0.8;
  static const transitionMs = 200.0;
  static Duration transition() =>
      Duration(microseconds: (transitionMs * 1000).round());
  static final title = BundledTypography.resolve(
    const TextStyle(
      fontFamily: 'Outfit',
      package: 'p2e_design_system',
      fontSize: 20,
      fontWeight: FontWeight.w600,
      height: 26 / 20,
      letterSpacing: -0.8,
    ),
  );
}
